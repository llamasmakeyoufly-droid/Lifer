# 2 · Tech stack

## Decision

**Flutter 3.50 with Dart 3.14** (the stable release of 5 December 2026), with one codebase for iOS and Android. Agreed on 9 December 2026.

## What Lifer needs from its stack

| Need | Why it matters here |
|---|---|
| One codebase for two platforms | A small team ships each feature to both platforms at once |
| A strong offline relational database | The life list, tree counts and search all run on the device, over thousands of taxa |
| Custom drawing | The map marks: waymarked routes, the scale bar, the tab rail and your tree |
| Smooth image-heavy lists | Nearly every row shows a photo |
| UI tests that run without a device | Screens get checked automatically in CI and in cloud sessions, which have no emulator |
| A mature, stable ecosystem | A long-lived personal-data app should avoid churn |

## Options considered

| | **Flutter** | React Native + Expo | Kotlin / Compose Multiplatform | Native (Swift + Kotlin) |
|---|---|---|---|---|
| Current version (Dec 2026) | 3.50.2, Dart 3.14.2 | Expo SDK 58, React Native 0.88 | Compose MP 1.11; iOS stable since 1.8 (May 2025) | Xcode / Android Studio |
| Codebases | 1 | 1 | 1 (shared UI) | 2 |
| Language | Dart | TypeScript | Kotlin | Swift + Kotlin |
| Offline database | **drift**: typed SQL, reactive queries, migrations with generated tests, FTS5 | expo-sqlite + Drizzle: good, less mature migration tooling | SQLDelight / Room KMP: good | SwiftData + Room: excellent, built twice |
| Custom graphics | CustomPainter, identical on both platforms | react-native-skia: good | Compose Canvas: good | Excellent, built twice |
| UI tests without a device | **Widget and screenshot ("golden") tests run headless on Linux** | Jest / Testing Library run without rendering; screenshots need a simulator | Compose tests; iOS needs a Mac | Need a simulator or emulator |
| iOS builds without a Mac | Cloud CI (GitHub Actions macOS, Codemagic) | **EAS Build (simplest)** | Cloud CI | Cloud CI |
| Over-the-air updates | Third party (Shorebird) | **EAS Update (built in)** | No | No |
| Look and feel | Draws its own widgets (Material 3 / Cupertino) | Uses native components | Draws its own widgets | Native |

## Why Flutter for Lifer

1. **The database is the app.** drift gives compile-time-checked SQL, streams that update the UI when data changes, schema migrations with generated tests, and SQLite FTS5 for offline search. That fits a local-first life list better than the alternatives do.
2. **Drawing the tree of life.** Flutter renders every pixel itself, so the tree browser and the future phylogeny view look identical on iOS and Android without platform-specific code.
3. **We can test the UI without a phone.** Widget and golden tests render screens headlessly on Linux. Every change can be checked in CI and in cloud sessions like this planning one.
4. **A stable, well-supported toolchain**, with packages for every device feature we need (location, camera, sharing, files).

## Trade-offs we accept

- **iOS builds need macOS.** There is no Mac on this project, so a GitHub Actions macOS runner builds the iOS app. Uploading to TestFlight will also need an Apple Developer account and code signing set up in CI.
- **Store accounts are needed whatever the framework:** the Apple Developer Program (US$99 a year; local pricing varies) and Google Play (a one-off US$25).
- **No built-in over-the-air updates.** Fixes ship as store releases. Shorebird can add code push later if we need it.
- **Dart is less widely known than TypeScript**, though it is easy to pick up from Python, Java, C# or JavaScript.

> React Native with Expo was the runner-up. See the [decisions](07-roadmap.md#decisions).

## Packages

In use at the end of milestone 1 (versions as of 9 Dec 2026; `pubspec.lock` has the exact ones):

| Purpose | Package | Version | Notes |
|---|---|---|---|
| Material widgets | material_ui | 1.1.0 | Flutter's Material library, now a package of its own |
| State and dependency injection | flutter_riverpod | 3.5.0 | Testable providers and async caching. Providers are written by hand, so riverpod_generator isn't needed |
| Navigation | go_router | 18.2.0 | Tab shell and pushed screens |
| Local database | drift, drift_flutter, drift_dev | 2.35.4, 0.3.1, 2.35.3 | Schema written in SQL. `sqlite3` 3.x bundles SQLite itself, so `sqlite3_flutter_libs` (end-of-life) isn't needed |
| HTTP | dio | 5.11.1 | Interceptors for User-Agent, rate limiting, retry and back-off |
| Code generation | build_runner | 2.17.1 | For drift only. API responses are parsed by hand, so freezed and json_serializable aren't needed |
| Image cache | cached_network_image | 4.1.1 | Disk cache for taxon photos |
| IDs | uuid | 4.6.0 | UUIDv7 for sightings: time-sortable and sync-friendly |
| Location | geolocator | 14.2.0 | Read only when you tap "Use my location", never in the background |
| Export and import | share_plus, file_picker, csv | 13.3.1, 13.6.0, 8.0.2 | Share a CSV or a backup; pick a backup to restore |
| Links | url_launcher | 6.3.3 | Sources, licences and "Show on map" |
| Files | path_provider, path | 2.1.6, 1.9.1 | |
| Localisation | flutter_localizations, intl | SDK, 0.20.3 | ARB files, en-GB first |
| Testing | flutter_test | SDK | Unit, widget, accessibility and screenshot (golden) tests, with real fonts loaded |
| Lints | very_good_analysis | 11.1.0 | Strict static analysis |
| Fonts | Fira Sans and Fira Sans Condensed, bundled (SIL Open Font Licence) | n/a | Bundled rather than fetched at runtime, for offline use and privacy |

Planned, for when their features arrive:

| Purpose | Package | Notes |
|---|---|---|
| Your photos | image_picker | Camera or photo library |
| Maps (milestone 4) | flutter_map or maplibre_gl | Needs a tile provider whose terms allow app use |
| Background refresh | workmanager | For now the weekly taxonomy check runs when the app opens or comes back to the front |

Left out: connectivity_plus, because a failed request is the only reliable sign of being offline, and alchemist and mocktail, because flutter_test's golden files and hand-written fakes cover the tests.

## Tooling

- The Flutter version (3.50.2) is pinned in the CI workflow and the README, so CI and every machine match.
- **GitHub Actions** (`.github/workflows/ci.yml`): every push and pull request gets a formatting check, analysis, a check that generated code is up to date, and the unit, widget and screenshot tests on Linux. On the default branch, or when run by hand, it also builds Android on Linux and an unsigned iOS app on macOS.
- Code generation runs with `dart run build_runner build`, then `dart format`, as the repository is formatted at 100 columns.
- **Cloud sessions:** the Flutter SDK is installed in the session for building and testing. There is no device emulator, so on-device testing happens on your phone.
