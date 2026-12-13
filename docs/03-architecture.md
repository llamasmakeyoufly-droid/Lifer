# 3 · Architecture

## Principles

1. **Local-first.** The on-device database is the single source of truth for the UI. Network responses are written into the database, and screens watch the database. The app is fully usable offline.
2. **Provider-agnostic taxonomy.** API clients sit behind repository interfaces, so the rest of the app never sees raw iNaturalist JSON. Swapping or adding a data source is a data-layer change only.
3. **Sightings are immutable facts.** A sighting stores what you recorded: the name "as recorded", the date and the place. Which current taxon that maps to is a separate link that can be updated.
4. **A good API citizen.** One HTTP client, identified, rate-limited per host, cached and batched.
5. **Testable by design.** Domain logic is pure. Clocks, IDs and HTTP are injectable, and API responses are recorded as test fixtures.

## Layers

```mermaid
flowchart TD
  UI["Screens and widgets (features/*)"] --> P["Riverpod providers and controllers"]
  P --> R["Repositories: taxa, sightings, search, checklists, backup"]
  R --> DB[("drift / SQLite: source of truth")]
  R --> S["Source clients: iNaturalist, COL, GBIF, Wikipedia, Wikidata, Commons, Open Tree"]
  S --> H["HTTP client: User-Agent, rate limits, retry, batching"]
  DB -. "streams" .-> P
```

## Project structure

```
lib/
  main.dart
  app/               app widget, router (go_router), theme (design tokens → ThemeData), l10n
  core/              HTTP client and interceptors, rate limiter, result/error types, clock, ids, logging
  data/
    db/              drift database, tables (.drift SQL files), DAOs, views, migrations
    sources/         inaturalist/ col/ gbif/ wikipedia/ wikidata/ commons/ opentree/   (clients + DTOs)
    repositories/    TaxonRepository, SightingRepository, SearchRepository, ChecklistRepository,
                     LifeListRepository, BackupService
  domain/            entities (Taxon, Rank, Sighting, LifeListEntry) and services
                     (TaxonomyRefresher, SearchRanker, LifeListQuery)
  features/
    home/ life_list/ tree/ lists/ species/ sighting/ add_sighting/ settings/ taxonomy_updates/
test/                unit, database, widget and golden tests; fixtures/ holds recorded API responses
integration_test/    on-device flows
tool/                developer scripts (fixture recorder)
```

## Key flows

### Search, online and offline

1. Debounce input by 250 ms, require at least 2 characters, and cancel stale requests.
2. **Local first:** query SQLite FTS5 over the names of every taxon already in the database (your species, your checklists' species, anything viewed before). These results appear instantly.
3. **Remote:** call iNaturalist `taxa/autocomplete` with `locale` and `preferred_place_id`, and upsert the results into the database.
4. **Rank the merged results:** exact name match, then on your checklists (by records in their places), then already seen by you, then species rank, then iNaturalist popularity. This fixes a problem found in testing: searching "wren" from the UK does not return the Eurasian Wren in iNaturalist's top six.
5. **Offline:** show local results only, plus "Save as unidentified", so logging never blocks.

### Logging a sighting

The sighting is written to the database immediately: a UUIDv7 ID, the name as recorded, the taxon link if known, a timestamp with time zone and an optional location. Photos are copied into app storage. No network is needed. If the taxon was not cached yet, a background job fetches its details and ancestry later.

### Taxon details and caching

On first view, or when a sighting references a new taxon, fetch `/v1/taxa/{id}`, which includes ancestors, photos, the Wikipedia summary and statuses. Store the taxon, its ancestors, closure rows, photos and summary. Re-fetch when the record is older than 30 days and the screen is opened online. Photos are cached on disk by the image cache (default 200 MB, least-recently-used eviction).

### Taxonomy refresh

Weekly, and on demand, batch-fetch every taxon your sightings reference: 30 IDs per request, at most 1 request per second. 1,000 species take about 34 requests. Inactive taxa are resolved through `current_synonymous_taxon_ids`; the [data model](05-data-model.md#taxonomy-changes) has the rules.

### Checklists

1. **Choose a place.** By name, through iNaturalist's place search, or around you: the `Locator` reads one position, rounds it to two decimal places (about a kilometre) and asks iNaturalist which places the nearest observation lies in. Then choose a group. The bar counts the species with one `species_counts` request of `per_page=0`.
2. **Download.** `species_counts` for the place and group, research grade, 500 species a page, with v2 `fields=` for each taxon's names, ancestry, default photo, establishment means and conservation status. Taxa are cached as each page arrives. The species replace the checklist's old ones in one transaction once every page is in, so a failed download leaves the list as it was. The place's boundary is stored too. Downloads run in a provider, so they carry on when you leave the screen.
3. **Afterwards**, as the list is opened: the current month's records for "in season", and openly licensed photos for species whose default photo is not.
4. **Seen here.** A species is seen here when you ticked it off on a checklist of the place, or of a place within it, or when a counting sighting of it has a GPS fix inside the boundary. A tick is an ordinary sighting, dated today unless you choose otherwise, plus a `sighting_places` row naming the iNaturalist place and its ancestry.

### A species in a place

A checklist opens a species at `/taxon/<id>?place=<iNaturalist place ID>`, and the page describes the species there; without `place` it uses your region. Records in each month come from iNaturalist's histogram (`month_of_year`, research grade) and are cached in `place_months` for 30 days. The world map stacks two 1024 px images of the whole world: GBIF's base map and GBIF's map of the species' records, both requested by the Catalogue of Life ID already stored for the species.

### Cross-references (fetched lazily)

When a taxon joins your life list, resolve its Catalogue of Life ID with GBIF `v2/species/match` against the COL XR checklist. Pass the kingdom and rank: without them, homonyms such as *Morus* (mulberries, a plant genus) and *Morus* (gannets, a bird genus) can be confused. Wikidata and Open Tree IDs are fetched only when a feature needs them.

## Networking

- **User-Agent** on every request: `Lifer/<version> (<platform>; com.foundry.lifer; <contact email>)`. The contact is passed in at build time from a git-ignored file (`--dart-define-from-file=config/contact.json`) or a CI secret, so it is never committed to the public repository. Wikimedia allows 10 requests/min for unidentified clients and 200/min for identified ones. Testing hit HTTP 429 without one.
- **Per-host limits** (token buckets):
  - iNaturalist: at most 1 request/s sustained (they ask for 60/min or lower and under 10,000/day), plus a daily safety cap per device;
  - Wikimedia: at most 3 concurrent and 2 requests/s;
  - GBIF and ChecklistBank: at most 2 requests/s.
- **Retries:** exponential back-off with jitter for network errors and 5xx responses. A 429 waits for its `Retry-After`.
- **Batching and coalescing:** iNaturalist taxon fetches are batched (the limit is 30 IDs; 31 returns HTTP 422), and identical in-flight requests are merged.
- **Payload size:** request only the fields needed where an API allows it (iNaturalist v2 `fields=`). Checklists use this.

## State management

Riverpod exposes database streams as providers. Controllers (Notifiers) handle user intents, and async providers wrap remote fetches with loading and error states. Widgets hold no business logic.

## Errors and offline UX

Repositories return typed results (`Ok` / `Err`). When offline, the UI shows cached data with a calm "Offline — showing saved data" note, and failed background jobs retry with back-off. Nothing you have typed is ever lost.

## Privacy and security

- No account in v1. All data stays in the app sandbox.
- Location is read only while logging, or when you ask for the places around you, and stored locally. It is sent only to services you explicitly use: asking for the places around you sends iNaturalist a position rounded to two decimal places (about a kilometre). Checklists are otherwise downloaded by place ID.
- No analytics or crash reporting by default. If added later (for example Sentry), it will be opt-in and stripped of location.

## Testing strategy

| Level | What | Where |
|---|---|---|
| Unit | Search ranking, life-list rules, taxonomy-change resolution, parsers against recorded API fixtures | Linux CI |
| Database | In-memory drift database and its queries. Migration tests from the stored schema snapshots, v1 to v2 so far | Linux CI |
| Widget and golden | Every screen, with real fonts loaded: in light mode at text scale 1.0, Home, Tree and a sighting also in dark mode, with 2.0 to come | Linux CI |
| Accessibility | Flutter's tap-target, label and text-contrast guidelines, on every screen | Linux CI |
| Integration | Log → list → species flows | Your device; macOS CI later |
| Contract (live API) | Small smoke suite against the real APIs to catch schema changes, kept within rate limits | Manual or nightly |

## CI/CD

GitHub Actions (`.github/workflows/ci.yml`):
- **On every push and pull request:** `dart format --set-exit-if-changed`, `dart analyze --fatal-infos`, a check that generated code (drift and `gen-l10n`) is up to date, then `flutter test` for the unit, widget, accessibility and screenshot tests. When a screenshot differs, the run keeps the expected, actual and difference images as an artifact named `screenshot-differences`.
- **On the default branch, or when run by hand:** a release APK built on Linux (kept as an artifact) and an unsigned iOS build on macOS.
- **The API contact** comes from a repository secret named `LIFER_CONTACT`. Without it the builds still work, and the app identifies itself without a contact.
- Screenshots are compared allowing a few shades of difference per pixel, because anti-aliasing can round differently on another CPU. Any visible change still fails.

Store releases (TestFlight and Play internal testing) come after milestone 1, via fastlane or Codemagic.

## Designing now for sync later

Every user row gets:
- a UUIDv7 ID;
- `created_at` and `updated_at`;
- soft deletes (`deleted_at`);
- no derived data stored with it.

That makes backup and restore, and later multi-device sync, possible without a painful migration.
