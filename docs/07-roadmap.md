# 7 · Roadmap

The species catalogue comes first, as agreed. Each milestone ends with something you can install and use.

## Milestone 0 · Foundations

**Scope**
- Flutter project scaffold; pinned Flutter version; strict lints; formatting.
- Theme generated from the design tokens (light and dark), with the fonts bundled (Fira Sans and Fira Sans Condensed since the December 2026 redesign).
- Router with the tab shell and placeholder screens.
- drift database at schema v1, with the migration-test harness.
- HTTP client: User-Agent, per-host rate limiter, retry with back-off. iNaturalist client for `taxa/autocomplete` and `taxa/{ids}`, plus a fixture recorder.
- Golden-test harness with real fonts loaded.
- CI on GitHub Actions: analyse and test on Linux; build iOS on macOS.

**Done when:** the app builds for Android and iOS in CI and opens to the tab shell, with analysis and tests green.

**Status (December 2026):** built. The CI workflow (`.github/workflows/ci.yml`) checks formatting, analysis and tests on every push, and builds Android and unsigned iOS apps on the default branch. Its first run is also the first real Android and iOS build: there is no Mac on this project, and the cloud session has no Android SDK.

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

**Status (December 2026):** all eight steps are built.

| Acceptance criterion | Status |
|---|---|
| Logged in aeroplane mode, shown at once | Met. Saving never waits for the network; tests cover saving offline and the list updating as you add sightings |
| Local search under 100 ms with 10,000 names | Not measured yet: it needs a mid-range phone |
| Counts match the fixtures | Met, including subspecies roll-up, genus-level and captive sightings, heard-only and hybrids |
| Licensed and credited photos | Met. Photos with other licences are dropped before display |
| Swap and split logic from the wren fixtures | Met, in the repository tests and on the Taxonomy updates screen |
| At most 60 iNaturalist requests a minute | Met |
| Screenshots of every screen; labels | Partly. 22 screenshots cover 13 screens in light mode at text scale 1.0, three of them also in dark mode, and 19 screens are checked for labels, tap targets and contrast in both appearances. Screenshots at 2× text are still to add |
| Backup round trip | Met: a backup restores sightings, taxa, settings, checklists and the place of each tick into an empty database, and importing twice adds nothing |

**Left from milestone 1's designs**
- A split suggests the species recorded nearest each sighting ([data model](05-data-model.md)); for now you choose each one yourself.
- Full list: year and evidence filters, and taxonomic order.
- Your own photos on a sighting.
- A first-run screen to choose your region (it starts as the UK, and is changed in Profile).
- Moving screen text into ARB files, before a second language.
- Registering the `lifer://` deep-link scheme, and showing the photo cache size in Settings.

**Then:** internal testing on TestFlight and Google Play.

## Milestone 2 · Checklists and Nearby

Planned as "local packs": a downloaded list of an area's species, for offline search and ranking species near you first. It became checklists, after iGoTerra's: you choose a place and a group, Lifer downloads every species recorded there from research-grade iNaturalist records, and you tick them off as you see them. The same lists rank search results and make their species searchable offline.

**Status (December 2026):** checklists are built.
- The Lists tab, and New checklist: a place by name or around you, and one of 25 groups.
- The checklist: photos, records, origin and status; ticking that logs a sighting in the place, with undo and a choice of date; filters for to find, seen here, lifers and in season; search; sorting by records, name or family; hiding introduced species; updating from iNaturalist.
- The species page describes the species in the checklist's place or your region, with its records by month, and shows a world map of its records from GBIF.
- Search ranks species on your checklists first.
- Backups keep checklists, without their species, and the place of each tick.

**Still to do**
- The Nearby tab: species recorded around you that you have not seen.
- Wikimedia Commons photos for species with no openly licensed photo on iNaturalist.
- A panorama for the Lists tab, to match Tree and Profile.

## Later milestones

| Milestone | Scope |
|---|---|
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
