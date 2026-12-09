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

## Open questions

Each has my recommendation; the call is yours.

1. **Framework:** Flutter (recommended) or React Native with Expo? Tell me which languages you already know.
2. **Do you have a Mac?** If not, iOS builds and TestFlight uploads run on a macOS CI runner.
3. **Free, paid or donations?** A commercial app may only show CC0, CC BY and CC BY-SA photos, and should ask iNaturalist first, because its terms do not clearly allow commercial use of the API. *Recommendation: free and non-commercial for now.*
4. **Default region and language for names:** UK and en-GB? (Changeable in Settings.)
5. **Counting rules:** heard-only (*recommend: counts, but marked*), captive or cultivated (*recommend: excluded*), hybrids (*recommend: not counted*).
6. **Accounts:** local-only with export in v1, and sync later? *(Recommended.)*
7. **API contact:** API providers want a contact in the app's User-Agent; Wikimedia applies strict limits without one. A public project URL or an email: your choice.
8. **App identifiers:** a bundle / application ID on a reverse domain you control (e.g. `com.yourname.lifer`). Also check that the name "Lifer" is available in both stores before launch.
9. **Building in cloud sessions:** allow installing the Flutter SDK in these sessions, or add it to the environment's setup script, so I can build and run tests here. It was blocked during planning.
