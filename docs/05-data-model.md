# 5 · Data model

All data lives in one on-device SQLite database, managed with drift. Tables are written in SQL (`.drift` files), so the schema below is close to what we will commit. Times are Unix milliseconds in UTC unless stated otherwise.

## Identifiers

| Thing | ID format | Why |
|---|---|---|
| Taxa | `<source>:<id>`, e.g. `inat:12716` | Namespaced, so another source can be added without collisions |
| Your records (sightings, photos, places, changes) | UUIDv7 | Unique across devices and sortable by time, ready for sync |
| Times | UTC instant plus IANA zone (`Europe/London`) | A dawn sighting stays "06:10 local time" after you travel |
| Locations | WGS84 decimal degrees plus accuracy in metres | Standard, and what GPS gives us |

## Schema

```sql
-- Taxa from the reference taxonomy (cached on demand, never bulk-copied)
CREATE TABLE taxa (
  id                 TEXT PRIMARY KEY,        -- 'inat:12716'
  source             TEXT NOT NULL,           -- 'inat'
  source_id          TEXT NOT NULL,           -- '12716'
  scientific_name    TEXT NOT NULL,           -- 'Turdus merula'
  authority          TEXT,                    -- 'Linnaeus, 1758' (from COL when known)
  rank               TEXT NOT NULL,           -- 'species', 'complex', 'genus', 'subspecies', ...
  rank_level         REAL NOT NULL,           -- iNaturalist scale: species 10, genus 20, family 30,
                                              -- order 40, class 50, phylum 60, kingdom 70
  parent_id          TEXT REFERENCES taxa(id),
  iconic_group       TEXT,                    -- 'Aves', 'Insecta', 'Plantae', 'Fungi' ... (UI groups)
  is_active          INTEGER NOT NULL DEFAULT 1,
  extinct            INTEGER NOT NULL DEFAULT 0,
  observations_count INTEGER,                 -- popularity signal for search ranking
  species_total      INTEGER,                 -- active species beneath this taxon (cached count)
  wikipedia_url      TEXT,
  fetched_at         INTEGER NOT NULL,
  details_fetched_at INTEGER                  -- NULL until the full detail record has been fetched
);
CREATE UNIQUE INDEX taxa_source ON taxa (source, source_id);
CREATE INDEX taxa_parent ON taxa (parent_id);

-- Closure table: every ancestor of every cached taxon, for fast per-level counts
CREATE TABLE taxon_ancestors (
  ancestor_id   TEXT NOT NULL REFERENCES taxa(id),
  descendant_id TEXT NOT NULL REFERENCES taxa(id),
  depth         INTEGER NOT NULL,             -- 0 = the taxon itself
  PRIMARY KEY (ancestor_id, descendant_id)
) WITHOUT ROWID;
CREATE INDEX taxon_ancestors_descendant ON taxon_ancestors (descendant_id);

-- Names: common names by locale, scientific names and synonyms
CREATE TABLE taxon_names (
  taxon_id     TEXT NOT NULL REFERENCES taxa(id),
  name         TEXT NOT NULL,
  kind         TEXT NOT NULL,                 -- 'common' | 'scientific' | 'synonym'
  locale       TEXT NOT NULL DEFAULT '',      -- 'en-GB'; '' for scientific names (a NULL would slip past UNIQUE)
  is_preferred INTEGER NOT NULL DEFAULT 0,
  source       TEXT NOT NULL,                 -- 'inat' | 'col' | 'user'
  UNIQUE (taxon_id, name, kind, locale)
);
-- Offline search (kept in sync with taxon_names by triggers); prefix queries such as 'wre*'
CREATE VIRTUAL TABLE taxon_names_fts USING fts5(
  name, content='taxon_names', content_rowid='rowid',
  tokenize='unicode61 remove_diacritics 2', prefix='2 3'
);

-- Cross-references to other databases
CREATE TABLE external_ids (
  taxon_id      TEXT NOT NULL REFERENCES taxa(id),
  system        TEXT NOT NULL,                -- 'col' | 'gbif_legacy' | 'wikidata' | 'ott'
  value         TEXT NOT NULL,                -- '7CYVX' | '2490719' | 'Q25234' | '568572'
  accepted_name TEXT,                         -- that system's accepted name, when it differs
  match_type    TEXT,                         -- 'EXACT' | 'FUZZY' | 'SYNONYM' | 'MANUAL'
  checked_at    INTEGER NOT NULL,
  PRIMARY KEY (taxon_id, system)
);

-- Photos of taxa from public sources (your own photos live in sighting_photos)
CREATE TABLE taxon_photos (
  id          TEXT PRIMARY KEY,               -- 'inat-photo:356885346' | 'commons:File:...'
  taxon_id    TEXT NOT NULL REFERENCES taxa(id),
  position    INTEGER NOT NULL DEFAULT 0,     -- 0 = default photo
  url_square  TEXT,
  url_medium  TEXT,
  url_large   TEXT,
  license     TEXT NOT NULL,                  -- 'cc0' | 'cc-by' | ... (unlicensed photos are never stored)
  attribution TEXT NOT NULL,                  -- '(c) Luiz Lapa, some rights reserved (CC BY)'
  source      TEXT NOT NULL,                  -- 'inat' | 'commons'
  source_url  TEXT,
  fetched_at  INTEGER NOT NULL
);

-- Short descriptions (Wikipedia)
CREATE TABLE taxon_summaries (
  taxon_id   TEXT NOT NULL REFERENCES taxa(id),
  locale     TEXT NOT NULL,
  text       TEXT NOT NULL,
  source     TEXT NOT NULL,                   -- 'wikipedia'
  source_url TEXT NOT NULL,
  license    TEXT NOT NULL,                   -- 'CC BY-SA 4.0'
  fetched_at INTEGER NOT NULL,
  PRIMARY KEY (taxon_id, locale)
);

-- Your sightings
CREATE TABLE sightings (
  id                   TEXT PRIMARY KEY,      -- UUIDv7
  taxon_id             TEXT REFERENCES taxa(id), -- current interpretation; NULL = unidentified
  recorded_name        TEXT NOT NULL,         -- as recorded: 'Troglodytes troglodytes' or 'wren sp.'
  recorded_common_name TEXT,
  recorded_taxon_ref   TEXT,                  -- taxon ID at recording time, e.g. 'inat:145363'
  recorded_rank        TEXT,
  observed_at          INTEGER NOT NULL,      -- UTC
  observed_tz          TEXT NOT NULL,         -- 'Europe/London'
  date_precision       TEXT NOT NULL DEFAULT 'minute', -- 'minute' | 'day' | 'month' | 'year'
  latitude             REAL,
  longitude            REAL,
  accuracy_m           REAL,
  place_id             TEXT REFERENCES places(id),
  place_label          TEXT,                  -- 'Garden'
  count                INTEGER,               -- NULL = not counted
  evidence             TEXT NOT NULL DEFAULT 'seen', -- how you detected it: 'seen' | 'heard' | 'sign' | 'other'
  is_wild              INTEGER NOT NULL DEFAULT 1,   -- 0 = captive or cultivated
  notes                TEXT,
  created_at           INTEGER NOT NULL,
  updated_at           INTEGER NOT NULL,
  deleted_at           INTEGER                -- soft delete (sync-ready)
);
CREATE INDEX sightings_taxon ON sightings (taxon_id) WHERE deleted_at IS NULL;
CREATE INDEX sightings_observed ON sightings (observed_at);

CREATE TABLE sighting_photos (
  id          TEXT PRIMARY KEY,               -- UUIDv7
  sighting_id TEXT NOT NULL REFERENCES sightings(id),
  file_path   TEXT NOT NULL,                  -- relative to the app's documents directory
  width       INTEGER,
  height      INTEGER,
  taken_at    INTEGER,
  created_at  INTEGER NOT NULL,
  deleted_at  INTEGER
);

CREATE TABLE places (
  id         TEXT PRIMARY KEY,                -- UUIDv7
  name       TEXT NOT NULL,
  latitude   REAL,
  longitude  REAL,
  radius_m   REAL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER
);

-- Taxonomy changes that affected your records
CREATE TABLE taxonomy_changes (
  id                 TEXT PRIMARY KEY,        -- UUIDv7
  kind               TEXT NOT NULL,           -- 'swap' | 'split' | 'merge' | 'reclassified' | 'deactivated'
  old_taxon_id       TEXT NOT NULL,
  new_taxon_ids      TEXT NOT NULL,           -- JSON array
  sightings_affected INTEGER NOT NULL,
  status             TEXT NOT NULL,           -- 'applied' | 'needs_review' | 'resolved' | 'dismissed'
  detected_at        INTEGER NOT NULL,
  resolved_at        INTEGER
);

-- Local packs (milestone 2): species recorded in an area, for offline search and ranking
CREATE TABLE local_packs (
  id            TEXT PRIMARY KEY,
  name          TEXT NOT NULL,
  center_lat    REAL NOT NULL,
  center_lng    REAL NOT NULL,
  radius_km     REAL NOT NULL,
  species_count INTEGER NOT NULL,
  built_at      INTEGER NOT NULL
);
CREATE TABLE local_pack_members (
  pack_id      TEXT NOT NULL REFERENCES local_packs(id),
  taxon_id     TEXT NOT NULL REFERENCES taxa(id),
  record_count INTEGER NOT NULL,              -- research-grade iNaturalist records in the area
  PRIMARY KEY (pack_id, taxon_id)
) WITHOUT ROWID;
```

## The life list is a query, not a table

Nothing derived is stored, so the life list can never drift out of step with your sightings.

```sql
-- One row per species on your life list. Subspecies roll up through the closure table;
-- sightings identified only to genus, complex or hybrid have no species ancestor, so they don't count.
CREATE VIEW life_list AS
SELECT sp.id              AS species_id,
       MIN(s.observed_at) AS first_seen_at,
       MAX(s.observed_at) AS last_seen_at,
       COUNT(*)           AS sighting_count
FROM sightings s
JOIN taxon_ancestors a ON a.descendant_id = s.taxon_id
JOIN taxa sp           ON sp.id = a.ancestor_id AND sp.rank = 'species'
WHERE s.deleted_at IS NULL
  AND s.is_wild = 1
GROUP BY sp.id;

-- Species seen under every taxon, e.g. Aves → 112, Passeriformes → 71
SELECT a.ancestor_id, COUNT(*) AS species_seen
FROM life_list l
JOIN taxon_ancestors a ON a.descendant_id = l.species_id
GROUP BY a.ancestor_id;
```

- The "heard only" and captive settings become query parameters (e.g. `AND s.evidence <> 'heard'`).
- **Lifer detection:** before saving, check whether the sighting's species is already in `life_list`. If it is not, show "New lifer — this will be species #N".
- **Totals** ("of 11,387") come from `taxa.species_total`, which caches iNaturalist's count of active species under that taxon.

## Taxonomy changes

Refreshing taxa (weekly, and on demand) compares the new data with the cache:

| What the refreshed data shows | What Lifer does |
|---|---|
| Active, unchanged | Updates `fetched_at` only |
| Active, but moved (new parent or ancestors) | Rebuilds closure rows and logs `reclassified`. Per-level counts may shift. |
| Inactive, with **one** successor in `current_synonymous_taxon_ids` | **Swap.** Fetches the successor, repoints sightings, logs `applied` and tells you: "Eurasian Wren is now *Nannus troglodytes*". |
| Inactive, with **several** successors | **Split.** Logs `needs_review` and shows the candidates with photos, suggesting the one recorded nearest the sighting. You choose per sighting or for all. A split can give you an "armchair lifer". |
| Inactive, with **no** successor | Logs `deactivated` as `needs_review`. Sightings stay linked to the old taxon (and keep counting) until you resolve them. |
| Several old taxa now share one successor | **Merge.** Repoints all of them; your list may shrink by one ("lumped"), and you are told why. |

The `recorded_*` fields are never changed, so what you originally wrote is always preserved.

**Real test fixtures**, taken from today's data, for the Eurasian Wren:
- iNaturalist taxon `145363` → `[1720028]`: a swap.
- iNaturalist taxon `7547` → `[1720021, 1720022, 1720028]`: a three-way split.

## Export and backup

- **CSV**, one row per sighting, using Darwin Core column names where they exist (`scientificName`, `vernacularName`, `eventDate`, `decimalLatitude`, `decimalLongitude`, `coordinateUncertaintyInMeters`, `individualCount`, `occurrenceRemarks`). Extra columns hold the recorded name, evidence, wild flag and taxon IDs. That makes the export readable by spreadsheets and by GBIF-style tools.
- **JSON backup**: a zip with full fidelity, including your photos. Importing it restores everything.

## Migrations and size

- Every schema change bumps drift's `schemaVersion`. drift's migration tooling stores schema snapshots and generates migration tests, so no release can lose data on upgrade.
- **Expected size for a heavy user** (5,000 species, 50,000 sightings, 20,000 cached taxa): roughly 40–60 MB, excluding photos.
