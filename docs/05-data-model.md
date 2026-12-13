# 5 · Data model

All data lives in one on-device SQLite database, managed with drift. Tables are written in SQL, in a `.drift` file. Times are Unix milliseconds in UTC unless stated otherwise.

## Identifiers

| Thing | ID format | Why |
|---|---|---|
| Taxa | `<source>:<id>`, e.g. `inat:12716` | Namespaced, so another source can be added without collisions |
| Your records (sightings, photos, places, changes) | UUIDv7 | Unique across devices and sortable by time, ready for sync |
| Times | UTC instant plus the UTC offset where it happened, in minutes | A dawn sighting stays "06:10 local time" after you travel |
| Locations | WGS84 decimal degrees plus accuracy in metres | Standard, and what GPS gives us |

## Schema

Copied from [`lib/data/db/schema.drift`](../lib/data/db/schema.drift), which is the definitive version (it also names the Dart class for each row).

```sql
-- Taxa from the reference taxonomy, cached on demand (never bulk-copied).
CREATE TABLE taxa (
  id TEXT NOT NULL PRIMARY KEY,               -- 'inat:12716'
  source TEXT NOT NULL,                       -- 'inat'
  source_id TEXT NOT NULL,                    -- '12716'
  scientific_name TEXT NOT NULL,              -- 'Turdus merula'
  common_name TEXT,                           -- preferred name for your language and region
  authority TEXT,                             -- 'Linnaeus, 1758' (from Catalogue of Life when known)
  rank TEXT NOT NULL,                         -- 'species', 'complex', 'genus', 'subspecies', ...
  rank_level REAL NOT NULL,                   -- species 10, genus 20, family 30, ... kingdom 70
  parent_id TEXT,                             -- may point at a taxon not cached yet
  iconic_group TEXT,                          -- 'Aves', 'Insecta', 'Plantae', ... (UI groups)
  is_active BOOLEAN NOT NULL DEFAULT 1,
  successor_ids TEXT,                         -- JSON array of replacement taxon IDs when inactive
  extinct BOOLEAN NOT NULL DEFAULT 0,
  iucn_status TEXT,                           -- global IUCN Red List category: 'LC', 'VU', ...
  establishment_means TEXT,                   -- in your region: 'native', 'introduced', 'endemic', ...
  observations_count INTEGER,                 -- popularity signal for search ranking
  species_total INTEGER,                      -- active species beneath this taxon
  species_total_fetched_at INTEGER,
  wikipedia_url TEXT,
  fetched_at INTEGER NOT NULL,
  details_fetched_at INTEGER,                 -- NULL until the full record has been fetched
  children_fetched_at INTEGER                 -- NULL until the children have been listed
);

CREATE UNIQUE INDEX taxa_source ON taxa (source, source_id);
CREATE INDEX taxa_parent ON taxa (parent_id);

-- Closure table: every ancestor of every cached taxon (depth 0 = itself).
-- Built from the ancestor list the API returns, so it works before the
-- ancestors themselves are cached.
CREATE TABLE taxon_ancestors (
  ancestor_id TEXT NOT NULL,
  descendant_id TEXT NOT NULL,
  depth INTEGER NOT NULL,
  PRIMARY KEY (ancestor_id, descendant_id)
) WITHOUT ROWID;

CREATE INDEX taxon_ancestors_descendant ON taxon_ancestors (descendant_id, depth);

-- Names for search: common names, scientific names and former names.
CREATE TABLE taxon_names (
  taxon_id TEXT NOT NULL,
  name TEXT NOT NULL,
  kind TEXT NOT NULL,                         -- 'common' | 'scientific' | 'synonym'
  locale TEXT NOT NULL DEFAULT '',            -- 'en'; '' for scientific names
  is_preferred BOOLEAN NOT NULL DEFAULT 0,
  source TEXT NOT NULL,                       -- 'inat' | 'col' | 'user'
  UNIQUE (taxon_id, name, kind, locale)
);

CREATE INDEX taxon_names_taxon ON taxon_names (taxon_id);

-- Offline search over taxon_names, kept in step by the triggers below.
CREATE VIRTUAL TABLE taxon_names_fts USING fts5(
  name,
  content = 'taxon_names',
  content_rowid = 'rowid',
  tokenize = 'unicode61 remove_diacritics 2',
  prefix = '2 3'
);

CREATE TRIGGER taxon_names_after_insert AFTER INSERT ON taxon_names BEGIN
  INSERT INTO taxon_names_fts (rowid, name) VALUES (new.rowid, new.name);
END;

CREATE TRIGGER taxon_names_after_delete AFTER DELETE ON taxon_names BEGIN
  INSERT INTO taxon_names_fts (taxon_names_fts, rowid, name) VALUES ('delete', old.rowid, old.name);
END;

CREATE TRIGGER taxon_names_after_update AFTER UPDATE ON taxon_names BEGIN
  INSERT INTO taxon_names_fts (taxon_names_fts, rowid, name) VALUES ('delete', old.rowid, old.name);
  INSERT INTO taxon_names_fts (rowid, name) VALUES (new.rowid, new.name);
END;

-- The same taxon's ID in other databases.
CREATE TABLE external_ids (
  taxon_id TEXT NOT NULL,
  system TEXT NOT NULL,                       -- 'col' | 'gbif_legacy' | 'wikidata' | 'ott'
  value TEXT NOT NULL,                        -- '7CYVX' | '2490719' | 'Q25234' | '568572'
  accepted_name TEXT,                         -- that system's accepted name, when it differs
  match_type TEXT,                            -- 'EXACT' | 'FUZZY' | 'SYNONYM' | 'MANUAL' | 'NONE'
  checked_at INTEGER NOT NULL,
  PRIMARY KEY (taxon_id, system)
);

-- Openly licensed photos of taxa. Unlicensed photos are never stored.
CREATE TABLE taxon_photos (
  taxon_id TEXT NOT NULL,
  photo_id TEXT NOT NULL,                     -- 'inat-photo:356885346' | 'commons:File:...'
  position INTEGER NOT NULL DEFAULT 0,        -- 0 = default photo
  url_square TEXT,
  url_medium TEXT,
  url_large TEXT,
  license TEXT NOT NULL,                      -- 'cc0' | 'cc-by' | 'cc-by-sa' | 'cc-by-nc' | 'cc-by-nc-sa'
  attribution TEXT NOT NULL,                  -- '(c) Luiz Lapa, some rights reserved (CC BY)'
  source TEXT NOT NULL,                       -- 'inat' | 'commons'
  source_url TEXT,
  fetched_at INTEGER NOT NULL,
  PRIMARY KEY (taxon_id, photo_id)
);

-- Short descriptions (Wikipedia, via iNaturalist).
CREATE TABLE taxon_summaries (
  taxon_id TEXT NOT NULL,
  locale TEXT NOT NULL,
  body TEXT NOT NULL,
  source TEXT NOT NULL,                       -- 'wikipedia'
  source_url TEXT,
  license TEXT NOT NULL,                      -- 'CC BY-SA 4.0'
  fetched_at INTEGER NOT NULL,
  PRIMARY KEY (taxon_id, locale)
);

-- Remembered places ("Garden").
CREATE TABLE places (
  id TEXT NOT NULL PRIMARY KEY,               -- UUIDv7
  name TEXT NOT NULL,
  latitude REAL,
  longitude REAL,
  radius_m REAL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER
);

-- Your sightings. The recorded_* fields are never changed by taxonomy updates.
CREATE TABLE sightings (
  id TEXT NOT NULL PRIMARY KEY,               -- UUIDv7
  taxon_id TEXT REFERENCES taxa (id),         -- current interpretation; NULL = unidentified
  recorded_name TEXT NOT NULL,                -- as recorded: 'Troglodytes troglodytes' or 'wren sp.'
  recorded_common_name TEXT,
  recorded_taxon_ref TEXT,                    -- taxon ID at recording time, e.g. 'inat:145363'
  recorded_rank TEXT,
  observed_at INTEGER NOT NULL,               -- UTC
  observed_offset_min INTEGER NOT NULL,       -- UTC offset where it was seen, in minutes
  date_precision TEXT NOT NULL DEFAULT 'minute', -- 'minute' | 'day' | 'month' | 'year'
  latitude REAL,
  longitude REAL,
  accuracy_m REAL,
  place_id TEXT REFERENCES places (id),
  place_label TEXT,                           -- 'Garden'
  individual_count INTEGER,                   -- NULL = not counted
  evidence TEXT NOT NULL DEFAULT 'seen',      -- how you detected it: 'seen' | 'heard' | 'sign' | 'other'
  is_wild BOOLEAN NOT NULL DEFAULT 1,         -- 0 = captive or cultivated
  notes TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER                          -- soft delete (undo, and sync later)
);

CREATE INDEX sightings_taxon ON sightings (taxon_id) WHERE deleted_at IS NULL;
CREATE INDEX sightings_observed ON sightings (observed_at);

CREATE TABLE sighting_photos (
  id TEXT NOT NULL PRIMARY KEY,               -- UUIDv7
  sighting_id TEXT NOT NULL REFERENCES sightings (id),
  file_path TEXT NOT NULL,                    -- relative to the app's documents directory
  width INTEGER,
  height INTEGER,
  taken_at INTEGER,
  created_at INTEGER NOT NULL,
  deleted_at INTEGER
);

-- Taxonomy changes that affected your records.
CREATE TABLE taxonomy_changes (
  id TEXT NOT NULL PRIMARY KEY,               -- UUIDv7
  kind TEXT NOT NULL,                         -- 'swap' | 'split' | 'merge' | 'reclassified' | 'deactivated'
  old_taxon_id TEXT NOT NULL,
  new_taxon_ids TEXT NOT NULL,                -- JSON array
  sightings_affected INTEGER NOT NULL,
  status TEXT NOT NULL,                       -- 'applied' | 'needs_review' | 'resolved' | 'dismissed'
  detected_at INTEGER NOT NULL,
  resolved_at INTEGER
);

-- Checklists (milestone 2): the species recorded in a place for one group,
-- such as the birds of Norfolk, built from iNaturalist research-grade records.
CREATE TABLE checklists (
  id TEXT NOT NULL PRIMARY KEY,               -- UUIDv7
  name TEXT NOT NULL,                         -- 'Birds of Norfolk'
  place_id INTEGER NOT NULL,                  -- iNaturalist place ID, e.g. 30379
  place_name TEXT NOT NULL,                   -- 'Norfolk'
  place_label TEXT NOT NULL,                  -- 'Norfolk, England, GB'
  place_ancestry TEXT NOT NULL,               -- ',97391,6857,6858,30379,': the places it lies in, and itself
  area TEXT,                                  -- the place's boundary as a GeoJSON geometry
  min_lat REAL,                               -- the boundary's bounding box
  min_lng REAL,
  max_lat REAL,
  max_lng REAL,
  group_taxon_id TEXT NOT NULL,               -- 'inat:3' (birds)
  without_taxon_id TEXT,                      -- a group left out, e.g. 'inat:47224' (butterflies, for moths)
  group_label TEXT NOT NULL,                  -- 'Birds'
  species_count INTEGER NOT NULL DEFAULT 0,
  record_count INTEGER NOT NULL DEFAULT 0,    -- research-grade records behind the list
  season_month INTEGER,                       -- the month season_records counts, 1–12
  season_records INTEGER,                     -- records in that month, every species
  built_at INTEGER,                           -- NULL until the species have been downloaded
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

CREATE TABLE checklist_species (
  checklist_id TEXT NOT NULL REFERENCES checklists (id) ON DELETE CASCADE,
  taxon_id TEXT NOT NULL REFERENCES taxa (id),
  record_count INTEGER NOT NULL,              -- research-grade records in the place
  season_records INTEGER NOT NULL DEFAULT 0,  -- of those, in the checklist's season month
  establishment TEXT,                         -- 'native' | 'introduced' | 'endemic' in the place
  status_iucn INTEGER,                        -- conservation status there on the IUCN scale: 20 NT, 30 VU … 70 EX
  status_authority TEXT,                      -- 'IUCN Red List', '2014 A Vascular Plant Red List for England'
  status_place TEXT,                          -- where the status applies, such as 'Europe'; NULL worldwide
  photo_checked_at INTEGER,                   -- when other photos were last searched for an open licence
  PRIMARY KEY (checklist_id, taxon_id)
) WITHOUT ROWID;

CREATE INDEX checklist_species_taxon ON checklist_species (taxon_id);

-- Where a sighting was, as an iNaturalist place, when it was ticked off a
-- checklist rather than placed by GPS. It counts for checklists of that place
-- and of every place containing it.
CREATE TABLE sighting_places (
  sighting_id TEXT NOT NULL PRIMARY KEY REFERENCES sightings (id) ON DELETE CASCADE,
  place_id INTEGER NOT NULL,
  place_ancestry TEXT NOT NULL                -- as checklists.place_ancestry
) WITHOUT ROWID;

-- Records of a species in each month of the year, in a place (species page).
CREATE TABLE place_months (
  place_id INTEGER NOT NULL,
  taxon_id TEXT NOT NULL,
  counts TEXT NOT NULL,                       -- JSON array of 12 record counts, January first
  fetched_at INTEGER NOT NULL,
  PRIMARY KEY (place_id, taxon_id)
) WITHOUT ROWID;

-- App settings as key/value pairs.
CREATE TABLE settings (
  name TEXT NOT NULL PRIMARY KEY,
  value TEXT NOT NULL
);
```

## The life list is a query, not a table

Nothing derived is stored, so the life list can never drift out of step with your sightings. These are named queries in the same file; the three settings for what counts are parameters.

```sql
-- One row per species on your life list. Subspecies roll up through the closure table;
-- sightings identified only to genus or complex have no species ancestor, so they don't count.
WITH life AS (
  SELECT sp.id AS species_id,
         MIN(s.observed_at) AS first_seen_at,
         MAX(s.observed_at) AS last_seen_at,
         COUNT(*) AS sighting_count
  FROM sightings s
  INNER JOIN taxon_ancestors a ON a.descendant_id = s.taxon_id
  INNER JOIN taxa sp ON sp.id = a.ancestor_id
  WHERE s.deleted_at IS NULL
    AND (sp.rank = 'species' OR (:count_hybrids AND sp.rank = 'hybrid'))
    AND (s.is_wild OR :count_captive)
    AND (s.evidence <> 'heard' OR :count_heard)
  GROUP BY sp.id
)
SELECT t.*, p.*, life.first_seen_at, life.last_seen_at, life.sighting_count
FROM life
INNER JOIN taxa t ON t.id = life.species_id
LEFT OUTER JOIN taxon_photos p ON p.taxon_id = t.id AND p.position = 0
ORDER BY life.first_seen_at DESC;

-- Species seen beneath every taxon, e.g. Aves → 112, Passeriformes → 71
SELECT a.ancestor_id AS taxon_id, COUNT(DISTINCT sp.id) AS seen
FROM sightings s
INNER JOIN taxon_ancestors sa ON sa.descendant_id = s.taxon_id
INNER JOIN taxa sp ON sp.id = sa.ancestor_id
INNER JOIN taxon_ancestors a ON a.descendant_id = sp.id
WHERE s.deleted_at IS NULL
  AND (sp.rank = 'species' OR (:count_hybrids AND sp.rank = 'hybrid'))
  AND (s.is_wild OR :count_captive)
  AND (s.evidence <> 'heard' OR :count_heard)
GROUP BY a.ancestor_id;
```

- **Lifer detection:** before saving, check whether the sighting's species is already in `life_list`. If it is not, show "New lifer — this will be species #N".
- **Totals** ("of 11,387") come from `taxa.species_total`, which caches iNaturalist's count of active species under that taxon.

## Taxonomy changes

Refreshing taxa (weekly, and on demand) compares the new data with the cache:

| What the refreshed data shows | What Lifer does |
|---|---|
| Active, unchanged | Updates `fetched_at` only |
| Active, but moved (new parent or ancestors) | Rebuilds closure rows and logs `reclassified`. Per-level counts may shift. |
| Inactive, with **one** successor in `current_synonymous_taxon_ids` | **Swap.** Fetches the successor, repoints sightings, logs `applied` and tells you: "Eurasian Wren is now *Nannus troglodytes*". |
| Inactive, with **several** successors | **Split.** Logs `needs_review` and shows the candidates with photos. You choose per sighting or for all. (Suggesting the candidate recorded nearest each sighting is planned, not built.) A split can give you an "armchair lifer". |
| Inactive, with **no** successor | Logs `deactivated` as `needs_review`. Sightings stay linked to the old taxon (and keep counting) until you resolve them. |
| Several old taxa now share one successor | **Merge.** Repoints all of them; your list may shrink by one ("lumped"), and you are told why. |

The `recorded_*` fields are never changed, so what you originally wrote is always preserved.

**Real test fixtures**, taken from today's data, for the Eurasian Wren:
- iNaturalist taxon `145363` → `[1720028]`: a swap.
- iNaturalist taxon `7547` → `[1720021, 1720022, 1720028]`: a three-way split.

## Export and backup

- **CSV**, one row per sighting, using Darwin Core column names where they exist (`scientificName`, `vernacularName`, `eventDate`, `decimalLatitude`, `decimalLongitude`, `coordinateUncertaintyInMeters`, `individualCount`, `occurrenceRemarks`). Extra columns hold the recorded name, evidence, wild flag and taxon IDs. That makes the export readable by spreadsheets and by GBIF-style tools.
- **JSON backup**: one file holding your sightings, places and settings, the cached taxa they point at, your checklists and the place each tick was made in (`sighting_places`). Restoring merges it in and skips anything already there, so restoring twice adds nothing. Checklists come back without their species, which are downloaded again when you open them: species lists are public data, and leaving them out keeps backups small. Your own photos will join the backup (as a zip) once sightings can have them.

## Migrations and size

- Every schema change bumps drift's `schemaVersion`. drift's migration tooling stores schema snapshots and generates migration tests, so no release can lose data on upgrade.
- **Version 2** (checklists) drops the never-used `local_packs` and `local_pack_members` tables and adds `checklists`, `checklist_species`, `sighting_places` and `place_months`. Nothing already stored changes.
- **Expected size for a heavy user** (5,000 species, 50,000 sightings, 20,000 cached taxa): roughly 40–60 MB, excluding photos.
