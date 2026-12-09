# 2 · Tech stack

## Recommendation

Use **Flutter 3.50 with Dart 3.14** (the current stable release, 5 December 2026), with one codebase for iOS and Android.

## What Lifer needs from its stack

| Need | Why it matters here |
|---|---|
| One codebase for two platforms | A small team ships each feature to both platforms at once |
| A strong offline relational database | The life list, tree counts and search all run on the device, over thousands of taxa |
| Custom drawing | The tree browser, progress bars and, later, a phylogenetic tree view |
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

- **iOS builds need macOS.** Use your Mac if you have one. Otherwise a macOS CI runner (GitHub Actions or Codemagic) builds the app and uploads it to TestFlight.
- **Store accounts are needed whatever the framework:** the Apple Developer Program (US$99 a year; local pricing varies) and Google Play (a one-off US$25).
- **No built-in over-the-air updates.** Fixes ship as store releases. Shorebird can add code push later if we need it.
- **Dart is less widely known than TypeScript**, though it is easy to pick up from Python, Java, C# or JavaScript.

> **If you already know React and TypeScript well**, React Native with Expo is a reasonable alternative. Everything in the other docs still applies; only the package names change. The choice is yours (see the [open questions](07-roadmap.md#open-questions)).

## Proposed packages (versions as of 9 Dec 2026)

| Purpose | Package | Version | Notes |
|---|---|---|---|
| State and dependency injection | flutter_riverpod (+ riverpod_generator, riverpod_lint) | 3.5.0 (4.0.10, 3.2.0) | Testable providers and async caching |
| Navigation | go_router | 18.2.0 | Tab shell, deep links such as `lifer://taxon/12716` |
| Local database | drift, drift_flutter, drift_dev | 2.35.4, 0.3.1, 2.35.3 | `sqlite3` 3.x now bundles SQLite itself; `sqlite3_flutter_libs` is end-of-life |
| HTTP | dio | 5.11.1 | Interceptors for User-Agent, rate limiting, retry and back-off |
| Models and JSON | freezed, json_serializable, build_runner | 4.0.3, 6.15.2, 2.17.1 | Immutable models for API responses |
| Image cache | cached_network_image, flutter_cache_manager | 4.1.1, 3.6.0 | Size-limited disk cache for taxon photos |
| IDs | uuid | 4.6.0 | UUIDv7 for sightings: time-sortable and sync-friendly |
| Location | geolocator | 14.2.0 | Read only while logging, never in the background |
| Your photos | image_picker | 1.2.4 | Camera or photo library |
| Export and import | share_plus, file_picker, csv | 13.3.1, 13.6.0, 8.0.2 | |
| Connectivity hint | connectivity_plus | 7.3.2 | A hint only; requests still handle failure themselves |
| Localisation | flutter_localizations, intl | SDK, 0.20.3 | ARB files, en-GB first |
| Maps (milestone 4) | flutter_map or maplibre_gl | 8.4.0, 0.28.1 | Needs a tile provider whose terms allow app use |
| Background jobs (later) | workmanager | 0.10.10 | Periodic taxonomy refresh |
| Testing | flutter_test, mocktail, alchemist | SDK, 1.0.5, 0.15.0 | Unit, widget and golden tests |
| Lints | very_good_analysis | 11.1.0 | Strict static analysis |
| Fonts | Inter and Inter Tight, bundled (SIL Open Font Licence) | n/a | Bundled rather than fetched at runtime, for offline use and privacy |

## Tooling

- Pin the Flutter version in the repo (for example `.fvmrc` with FVM) so CI and every machine match.
- **GitHub Actions:** a Linux job runs formatting, analysis and unit, widget and golden tests on every push. A macOS job builds iOS on `main`.
- Code generation runs with `dart run build_runner build`.
- **Cloud sessions:** to build and test here, the Flutter SDK has to be installable. That was blocked in this planning session, so it needs your permission or an environment setup script. There is no device emulator here, so on-device testing happens on your phone.
