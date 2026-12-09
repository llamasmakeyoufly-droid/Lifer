# Lifer

Track every species you have seen, across the whole tree of life: birds, plants, fungi, insects and everything in between. Lifer files each sighting in its place in the taxonomy (kingdom → … → species) and uses public scientific APIs for up-to-date names, classification and photos.

- **Platforms:** iOS and Android, from one codebase
- **Status:** milestone 1, the species catalogue, is built: search, species pages, logging sightings, your life list, the tree browser, sighting pages, Profile settings with export and backup, and taxonomy updates. It hasn't run on a real phone yet. CI builds it for both platforms, and the next step is internal testing on TestFlight and Google Play.

## The plan

| Doc | What it covers |
|---|---|
| [1 · Product brief](docs/01-product.md) | Vision, core concepts, what counts as "seen", what v1 includes and what waits |
| [2 · Tech stack](docs/02-tech-stack.md) | Language and framework (Flutter), the alternatives, packages |
| [3 · Architecture](docs/03-architecture.md) | App layers, offline-first data flow, search, networking etiquette, testing, CI |
| [4 · Data sources](docs/04-data-sources.md) | iNaturalist, Catalogue of Life, GBIF, Wikipedia/Wikidata/Commons, Open Tree of Life: purpose, endpoints, limits, licences, findings from live testing |
| [5 · Data model](docs/05-data-model.md) | Local database schema, identifiers, life-list queries, handling taxonomy changes |
| [6 · Design](docs/06-design.md) | Navigation, screens, design tokens, accessibility |
| [7 · Roadmap](docs/07-roadmap.md) | Milestones (species catalogue first), acceptance criteria, decisions |

**Design mockups:** [Lifer — app design](https://claude.ai/artifact/S78eYoUqbmeGBzEdpozxn4). This is a clickable prototype of the five core screens plus the design system; it is private to you until you share it.

## Decisions

| # | Decision | Status |
|---|---|---|
| D1 | **Flutter (Dart)** for iOS and Android | Agreed |
| D2 | **Local-first:** the on-device SQLite database (drift) is the source of truth; no account in v1, accounts and sync later | Agreed |
| D3 | **iNaturalist is the reference taxonomy** (tree, names, photos); Catalogue of Life, GBIF, Wikidata and Open Tree IDs are stored as cross-references | Agreed |
| D4 | **Sightings keep the name "as recorded"**; taxonomy changes go through a reviewable log (renames automatic, splits reviewed by you) | Agreed |
| D5 | **Free and non-commercial.** Only openly licensed photos are shown, always credited; non-commercial (NC) licences are allowed | Agreed |
| D6 | **Milestone 1 is the species catalogue**: search, log, life list, tree browser, species page | Agreed |
| D7 | **UK and British English by default** for names and ranking, changeable in Settings | Agreed |
| D8 | **You choose how you detected each sighting** (seen, heard only, signs, other); all count by default | Agreed |
| D9 | **App ID `com.foundry.lifer`**; iOS builds run on a cloud macOS runner, so no Mac is needed | Agreed |

The full decision list, and what is still open, is at the end of the [roadmap](docs/07-roadmap.md#decisions).

## Build and run

You need Flutter 3.50.2, the version CI uses.

1. `flutter pub get`
2. Copy `config/contact.example.json` to `config/contact.json` and put your email in it. Lifer sends it to the APIs it uses, so their operators can contact you about problems. The file is git-ignored: never commit it.
3. With a phone connected (or an emulator running): `flutter run --dart-define-from-file=config/contact.json`

Building for iOS needs a Mac with Xcode. Without one, use the CI build below.

### Checks

- `dart format lib test tool` and `dart analyze`
- `flutter test` runs the unit, widget, accessibility and screenshot tests. Screenshots are rendered on Linux, so on macOS or Windows add `--exclude-tags golden`.
- After changing a screen on purpose, run `flutter test --update-goldens --tags golden` and look at the new images in `test/goldens/screens/` before committing them.
- After changing `lib/data/db/schema.drift`, run `dart run build_runner build --delete-conflicting-outputs`, then `dart format lib`.

### CI

GitHub Actions runs the checks on every push and pull request. On the default branch it also builds an Android APK and an unsigned iOS app; to build from another branch, open **Actions → CI → Run workflow**. To put the API contact in those builds, add a repository secret named `LIFER_CONTACT` (**Settings → Secrets and variables → Actions**).
