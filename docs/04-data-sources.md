# 4 · Data sources and API strategy

Everything here was checked against the live APIs on 9 December 2026.

## Summary

| Source | What Lifer uses it for | Auth | Limits and etiquette | Licence of what we show |
|---|---|---|---|---|
| **iNaturalist API v1 and v2** | Reference taxonomy: search, names by language and region, classification, photos, Wikipedia summary, conservation and native status; checklists: places, the species recorded in a place, and records by month | None for reading | Max 100 req/min; asks for 60/min or lower and under 10,000/day. Media under 5 GB/hour and 24 GB/day. "Intended to support application development, not data scraping." | Per photo: CC0, CC BY, CC BY-SA, CC BY-NC… or all rights reserved |
| **Catalogue of Life** (ChecklistBank API) | Authoritative cross-check: COL ID, accepted name and synonyms, alternative classification | None | Fair use | CC BY 4.0 |
| **GBIF API** | Matching a name to its Catalogue of Life ID; a world map of each species' records | None for reading | Fair use | Names via COL XR (CC BY 4.0). Maps: cite GBIF.org; the base map is © OpenMapTiles © OpenStreetMap contributors (ODbL) |
| **Wikipedia** | Short species description | None | Identified clients 200 req/min, at most 3 concurrent | Text CC BY-SA 4.0 |
| **Wikidata** | Cross-reference IDs (iNaturalist ↔ COL ↔ GBIF ↔ Open Tree), IUCN status | None | As Wikipedia | CC0 |
| **Wikimedia Commons** | Fallback photos when iNaturalist has no openly licensed one | None | As Wikipedia | Per file, from its metadata |
| **Open Tree of Life v3** | Phylogeny of your seen species, for the later "your tree of life" view | None | Fair use | See their terms before release |

Possible later additions: IUCN Red List API (token required), eBird API 2.0 (key required; bird checklists and hotspots), WoRMS (marine species), POWO (plants), Index Fungorum.

## The reference taxonomy: iNaturalist (agreed)

The tree has to come from **one** classification, because mixing sources gives an inconsistent hierarchy. iNaturalist is the best fit for v1:

- **Best search for people:** common names in many languages, with regional preferences (`preferred_place_id`), and a popularity signal for ranking.
- **Photos with per-photo licences**, so we can show only open ones and credit them correctly.
- **The full ancestry in one call**, plus a Wikipedia summary, conservation status and native/introduced status.
- **Curated continuously** by a large community, following group authorities.

Catalogue of Life is the authoritative global checklist, and GBIF.org now uses its eXtended Release (COL XR) as its default taxonomy (GBIF's occurrence API still defaults to the old backbone). COL works less well as the user-facing tree: weaker common names, no photos and no popularity ranking. So Lifer stores a **COL ID for every species on your list** and shows COL's view where it differs.

**The sources really do disagree.** Today iNaturalist files the Eurasian Wren as *Nannus troglodytes*, under a new taxon ID (1720028). Catalogue of Life XR still accepts *Troglodytes troglodytes* and lists *Nannus troglodytes* as a synonym. Lifer shows the reference name and the alternative on the species page.

**Risk:** if iNaturalist's API or terms change, the data model is provider-agnostic, so Catalogue of Life could become the reference through a migration. Your sightings always keep the name you recorded.

## Endpoints Lifer will call

### iNaturalist (`https://api.inaturalist.org`)

| Purpose | Request | Notes |
|---|---|---|
| Search | `GET /v1/taxa/autocomplete?q=…&locale=en-GB&preferred_place_id=<region>&per_page=20` | Regional names need the place ID (see findings) |
| Taxon detail | `GET /v1/taxa/{id}?locale=…&preferred_place_id=…` | `ancestors`, `taxon_photos`, `wikipedia_summary`, `conservation_statuses`, `establishment_means` |
| Batch refresh | `GET /v1/taxa/{id1},{id2},…` | **Maximum 30 IDs**; 31 returns HTTP 422 "Too many IDs" |
| Children (tree) | `GET /v1/taxa?parent_id={id}&is_active=true&per_page=200` | |
| Species total under a taxon | `GET /v1/taxa?taxon_id={id}&rank=species&is_active=true&per_page=0` → `total_results` | e.g. Aves 11,387 and Passeriformes 6,773 |
| Places by name | `GET /v2/search?q=…&sources=places&per_page=10&fields=(place:…)` | Countries, counties, parks and reserves. Lifer shows each with its type and full name, such as "County · Norfolk, England, GB" |
| Places around you | `GET /v2/observations?lat=…&lng=…&radius=1&per_page=1&fields=(place_ids:!t)`, then `GET /v2/places/{id1},{id2},…` | The position is rounded to two decimal places. The places of the nearest observation stand for the places you are in. |
| A place's boundary | `GET /v2/places/{id}?fields=(id:!t,geometry_geojson:!t)` | Stored with the checklist, so sightings with a GPS fix inside tick themselves |
| Checklist species | `GET /v2/observations/species_counts?place_id=…&taxon_id=…&verifiable=true&quality_grade=research&per_page=500&page=…&locale=…&preferred_place_id=…&fields=(count,taxon:(…))` | Commonest first. `without_taxon_id` leaves out a group, such as butterflies from moths. The 35 dragonflies and damselflies of Norfolk take one page. |
| Checklist size | The same with `per_page=0` → `total_results` | Shown before you make the checklist |
| In season, introduced | The same with `month=…` or `introduced=true`, IDs and counts only | `introduced=true` means introduced where the record was made |
| Families | `GET /v2/taxa?taxon_id=…&rank=family&is_active=true&per_page=200` | For sorting a checklist by family |
| Open photos | `GET /v2/taxa/{id1},…?fields=(taxon_photos:(photo:(…)))` | When a species' default photo has no open licence |
| Records by month | `GET /v1/observations/histogram?taxon_id=…&place_id=…&verifiable=true&quality_grade=research&interval=month_of_year&date_field=observed` | Twelve counts. Cached for 30 days. Without `place_id`, worldwide. |
| Replaced taxa | `is_active: false` plus `current_synonymous_taxon_ids` on the taxon | The API has no taxon-changes endpoint (`/v1/taxon_changes` returns 404) |

### Catalogue of Life (`https://api.checklistbank.org`)

| Purpose | Request | Notes |
|---|---|---|
| Latest releases | `GET /dataset/3LR` (base: COL26, 4 Dec 2026), `GET /dataset/3LXR` (extended: COL26.11, 20 Nov 2026) | Aliases always point to the latest release |
| Taxon | `GET /dataset/3LXR/taxon/{id}` | e.g. `7CYVX` = *Turdus merula* |
| Synonyms | `GET /dataset/3LXR/taxon/{id}/synonyms` | `homotypic` and `heterotypic` lists |
| Vernacular names | `GET /dataset/3LXR/taxon/{id}/vernacular` | Noisy (it includes codes like "Blk"), so iNaturalist names stay primary |

### GBIF (`https://api.gbif.org`)

| Purpose | Request | Notes |
|---|---|---|
| COL ID for a name | `GET /v2/species/match?checklistKey=7ddf754f-d193-4cc9-b351-99906754a03b&scientificName=…&kingdom=…&taxonRank=…` | The kingdom hint separates *Morus* the plant (`5VCQ`) from *Morus* the bird (`5VCR`) |
| COL ID from an old GBIF key | `…&scientificNameID=gbif:2490719` → `7CYVX` | The legacy backbone (`d7dddbf4-2cf0-4f39-9b2a-bb099caae36c`) is frozen; its keys are numeric, COL XR IDs are alphanumeric |
| Records on a map | `GET /v2/map/occurrence/density/0/0/0@2x.png?srs=EPSG:3857&checklistKey=7ddf754f-…&taxonKey=<COL ID>&bin=hex&hexPerTile=70&style=green2.poly` | The whole world in one 1024 px Web Mercator image, darker green where there are more records. The maps API accepts COL XR IDs with `checklistKey`, so the stored COL ID is enough. |
| Records with a location | `GET /v2/map/occurrence/density/capabilities.json?checklistKey=…&taxonKey=<COL ID>` → `total` | The map is left out when it is 0. *Turdus merula* (`7CYVX`): 14,616,233. |
| Base map | `GET https://tile.gbif.org/3857/omt/0/0/0@2x.png?style=gbif-geyser` (light) or `gbif-tuatara` (dark) | GBIF's OpenMapTiles base map, credited "© OpenMapTiles © OpenStreetMap contributors" |
| Occurrences (later) | `GET /v1/occurrence/search?…` | Occurrence search still defaults to the legacy backbone unless `checklistKey` is given |

### Wikimedia

| Purpose | Request | Notes |
|---|---|---|
| Summary | `GET https://en.wikipedia.org/api/rest_v1/page/summary/{title}` | Works today, but Wikimedia is winding down the RESTBase (`rest_v1`) service, so keep it behind an interface. Prefer iNaturalist's `wikipedia_summary` when present, which saves a call (it is still Wikipedia text, so it still needs attribution). |
| Summary fallback | Action API `action=query&prop=extracts&exintro=1&explaintext=1&titles=…` | Untested here: requests without contact details in the User-Agent were rate-limited |
| Wikidata entity | `GET https://www.wikidata.org/wiki/Special:EntityData/{QID}.json` | Properties: P3151 iNaturalist, P10585 COL, P846 GBIF, P9157 Open Tree, P141 IUCN status, P18 image |
| Commons photo | `GET https://commons.wikimedia.org/w/api.php?action=query&prop=imageinfo&iiprop=url\|extmetadata&iiurlwidth=800&titles=File:…` | Author and licence come from `extmetadata` (`Artist`, `LicenseShortName`) |

### Open Tree of Life (`https://api.opentreeoflife.org/v3`), later

| Purpose | Request | Notes |
|---|---|---|
| Name → OTT ID | `POST /tnrs/match_names` | Or Wikidata P9157 |
| Tree for your species | `POST /tree_of_life/induced_subtree` with `{"ott_ids": […]}` | Returns Newick; current synthesis is `opentree16.1`. Unnamed internal nodes (`mrcaott…`) get collapsed for display. |

## Findings from live testing that shape the design

1. **Taxonomies disagree.** For the Eurasian Wren, iNaturalist accepts *Nannus troglodytes* and COL accepts *Troglodytes troglodytes*. Hence one reference taxonomy, with alternatives shown.
2. **Splits show up in the API.** iNaturalist taxon 145363 (*Troglodytes troglodytes*, inactive) points to one successor, so it is a rename that can be applied automatically. Taxon 7547 (the older, broader *Troglodytes troglodytes*) points to three successors, so it is a split that needs your review.
3. **Search needs local ranking.** Searching "wren" from the UK returned: the wren family, Wrentit, Wren-like Rushbird, Longspine Squirrelfish, *Herpsilochmus* antwrens and wren-warblers. The Eurasian Wren was not in the top six. Hence ranking by the records on your checklists.
4. **Regional names need a region.** *Coccinella septempunctata* is "Seven-spotted Lady Beetle" by default and "7-spot ladybird" with the UK place set.
5. **Not every taxon has an open photo.** Among the iNaturalist taxon photos, the red fox and the bluebell had none under CC0 or CC BY. Allowing the non-commercial licences widens the choice, but the Commons fallback is still needed.
6. **Non-Linnaean ranks are common.** Searching *Quercus robur* first returns "Pedunculate Oak Complex" (rank: complex). Every rank must be supported, ordered by `rank_level`.
7. **Homonyms exist across kingdoms**, e.g. *Morus*. Hence matching with kingdom and rank hints.
8. **Wikimedia rate-limits unidentified clients.** Several requests whose User-Agent had no contact details got HTTP 429.
9. **GBIF changed backbone.** Its old numeric keys (2490719) and the new COL XR IDs (7CYVX) differ. We store the COL XR ID.
10. **Checklists need research grade.** iNaturalist's `verifiable=true` alone includes records still awaiting identification, which adds species nobody has confirmed. Lifer asks for `quality_grade=research` too.
11. **A place's conservation status is not the world's.** Brown Hawker is Vulnerable on the IUCN list for Europe. A checklist keeps the status iNaturalist gives for the checklist's place, with the name of the place it applies to. When that name cannot be fetched, a regional status is left out rather than shown as if it were global.

## Licensing and attribution rules in the app

- **Photos:** Lifer is free and non-commercial, so it shows photos licensed CC0, CC BY, CC BY-SA, CC BY-NC and CC BY-NC-SA. It never shows "no derivatives" (ND) licences, because thumbnails are cropped, and **never shows photos with no licence** (all rights reserved). If Lifer ever earns money, the NC licences must go. Every full-size photo shows "© Author · Licence · Source", and all credits are also listed in Settings → Sources & credits.
- **Wikipedia text:** show "From Wikipedia, CC BY-SA 4.0" with a link to the article. Text is not changed beyond truncation.
- **Catalogue of Life:** credited (CC BY) in the species page's sources section and in About.
- **Maps:** each map is captioned "Records from GBIF.org. Map © OpenMapTiles © OpenStreetMap contributors.", and Sources and credits links to GBIF, OpenMapTiles and OpenStreetMap's copyright page.
- **Commercial use:** iNaturalist's terms do not clearly allow commercial use of the API. If Lifer is ever paid or ad-supported, ask iNaturalist first, and drop the non-commercial photo licences.

## Sources

- iNaturalist API v1 docs and usage limits: <https://api.inaturalist.org/v1/docs/>
- iNaturalist Terms of Use: <https://www.inaturalist.org/terms>
- GBIF data blog, migrating from the legacy backbone to COL XR: <https://data-blog.gbif.org/post/catalogue-of-life-taxonomic-backbone/>
- GBIF taxonomy interpretation: <https://techdocs.gbif.org/en/data-processing/taxonomy-interpretation>
- GBIF maps API: <https://techdocs.gbif.org/en/openapi/v2/maps>
- OpenStreetMap copyright and licence: <https://www.openstreetmap.org/copyright>
- Catalogue of Life downloads and releases: <https://www.catalogueoflife.org/data/download>
- Wikimedia API rate limits: <https://www.mediawiki.org/wiki/Wikimedia_APIs/Rate_limits>
- Wikimedia API changelog (rate-limit phases, RESTBase docs redirect): <https://www.mediawiki.org/wiki/Wikimedia_APIs/Changelog>
- Open Tree of Life APIs: <https://github.com/OpenTreeOfLife/germinator/wiki/Open-Tree-of-Life-Web-APIs>
