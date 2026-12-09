# 7 · Roadmap

The species catalogue comes first, as agreed. Each milestone ends with something you can install and use.

## Milestone 0 · Foundations

**Scope**
- Flutter project scaffold; pinned Flutter version; strict lints; formatting.
- Theme generated from the design tokens (light and dark), with Inter and Inter Tight bundled.
- Router with the tab shell and placeholder screens.
- drift database at schema v1, with the migration-test harness.
- HTTP client: User-Agent, per-host rate limiter, retry with back-off. iNaturalist client for `taxa/autocomplete` and `taxa/{ids}`, plus a fixture recorder.
- Golden-test harness with real fonts loaded.
- CI on GitHub Actions: analyse and test on Linux; build iOS on macOS.

**Done when:** the app builds for Android and iOS in CI and opens to the tab shell, with analysis and tests green.

## Milestone 1 · Species catalogue (the core)

Build in this order, so each step is usable on its own:

1. **Taxon cache and search:** online autocomplete, offline FTS, and ranking v1 (exact match, then seen by you, then species rank, then popularity).
2. **Species page:** details, ancestry into the closure table, photos filtered by licence, Wikipedia summary, IDs, and the COL cross-reference fetched lazily.
3. **Add sighting:** search → details → save, with unidentified sightings and lifer detection.
4. **Life list:** the home screen, plus the full list with filters and list/grid views.
5. **Tree browser** with seen / total at every level.
6. **Sighting detail, edit and delete** (with undo).
7. **Settings:** region and names, what counts, CSV export (Darwin Core columns) and JSON backup/restore, sources and credits.
8. **Taxonomy refresh:** automatic swaps and a review screen for splits.

**Acceptance criteria**
- A sighting logged in aeroplane mode appears immediately in the life list and in the tree counts.
- Local search returns in under 100 ms on a mid-range phone with 10,000 cached names, and remote results merge in without jank.
- Life-list and per-level counts match the test fixtures, including subspecies roll-up and the exclusion of genus-level and captive sightings.
- Every photo shown has an allowed licence and a visible credit.
- The swap and split logic passes tests built from the real wren fixtures (145363 → 1720028; 7547 → three species).
- Rate-limiter tests prove the app stays at or under 60 iNaturalist requests per minute.
- Golden tests cover every screen in light and dark at text scale 1.0 and 2.0, and every interactive element has a screen-reader label.
- Exporting and re-importing a backup preserves all data.

**Then:** internal testing on TestFlight and Google Play.

## Later milestones

| Milestone | Scope |
|---|---|
| **2 · Local packs and Nearby** | Download a region's species list (iNaturalist species counts, using v2 `fields=`); offline search over the pack; "near you" ranking; the Nearby tab (species recorded near you that you have not seen); Wikimedia Commons photo fallback |
| **3 · Stats and lists** | Year, month and place lists; group progress; milestones (e.g. 250 species); a lifer timeline; charts |
| **4 · Maps and places** | Map of your sightings; place management; a tile provider whose terms allow app use |
| **5 · Your tree of life** | A phylogeny of everything you have seen, from Open Tree of Life (`induced_subtree`), drawn as a zoomable radial tree |
| **6 · Backup and sync** | Automatic backups to iCloud Drive or Google Drive first; optional account-based sync later (backend to be decided) |
| **7 · Integrations** | Import your iNaturalist observations; import eBird CSV exports; upload to iNaturalist (OAuth); research photo identification options and their licensing |

**Public 1.0** comes after milestone 2, because offline search is central to using the app in the field.

## Decisions

Answered on 9 December 2026:

| # | Question | Decision |
|---|---|---|
| 1 | Framework | **Flutter** |
| 2 | A Mac for iOS builds | **No Mac.** iOS builds run on a GitHub Actions macOS runner. TestFlight uploads will also need an Apple Developer account (US$99 a year) and code signing set up in CI. |
| 3 | Free, paid or donations | **Free and non-commercial.** Photos licensed CC0, CC BY, CC BY-SA, CC BY-NC and CC BY-NC-SA can be shown; "no derivatives" licences cannot, because thumbnails are cropped. If Lifer ever earns money, the NC photos must go and iNaturalist should be asked first. |
| 4 | Default region and language | **UK and British English**, changeable in Settings |
| 5 | Counting rules | **You choose how you detected each sighting:** seen, heard only, signs (tracks, feathers, droppings…) or other. All count by default, and Settings can leave out heard-only sightings. Captive or cultivated sightings are excluded and hybrids are not counted by default; both are settings. |
| 6 | Accounts | **Local-only with export in v1.** Accounts and sync come later (milestone 6). |
| 7 | API contact | **The contact email you gave.** The repository is public, so the email is not committed: it is passed in at build time from a git-ignored file (`config/contact.json`) or a GitHub Actions secret. |
| 8 | App ID | **`com.foundry.lifer`** on both platforms. It cannot change once the app is published. |
| 9 | Building in cloud sessions | **The Flutter SDK is installed in the session** for building and testing. |

Still open:

- Check that the name "Lifer" is available in both stores before the first release.
- The account system and sync backend (milestone 6).
