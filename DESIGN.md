# Design System — Lifer

This document specifies the visual design system, tokens, typography, layout, and component rules implemented in Lifer. It is derived directly from `lib/app/theme/`, `lib/app/widgets/`, `lib/app/shell.dart`, `PRODUCT.md`, and `docs/06-design.md`.

---

## 1. Direction

Lifer is designed as a naturalist's personal Ordnance Survey Explorer map of the tree of life:

- **Cover and map sheet:** Main screens (`Home`, `Tree`, `Profile`) open beneath an Explorer-orange cover band (`#F28A1E` light, `#3D2408` dark) with a white (`#FFFFFF` / `#141312`) map sheet below. Group pages in `All life` adopt that group's map ink for their cover band.
- **Waymarked footpaths:** Every species' taxonomic lineage (`RouteLine`) and the user's personal cladogram (`Your tree`) are drawn as 3 dp dashed footpaths (`8 dp` dash, `4 dp` gap) in footpath green with hollow circular waymarks (`6 dp` radius). Ground opened for the first time (such as a lifer) is washed in access-land yellow with an orange edge and orange waymarks.
- **Fore-edge tab rail:** On `Home`, each taxonomic group seen stands as a proportional colour-coded tab down the sheet's right edge (`TabRail`). Tapping or sliding along the rail opens that group in the tree.
- **Typography-driven hierarchy:** Hierarchy comes from weight, scale, and hairlines (`rule`) rather than cards, shadows, or decorative badges. Records sit directly on the sheet.
- **Standard controls:** Navigation, buttons, form fields, pickers, dialogs, sheets, and snackbars follow Material 3 (`material_ui`) with adaptive platform transitions (`PredictiveBackPageTransitionsBuilder` on Android, `CupertinoPageTransitionsBuilder` on iOS).

---

## 2. Colour Tokens (`LiferColors`)

All colours live in `lib/app/theme/colors.dart` as `LiferColors` (`ThemeExtension<LiferColors>`), accessed via `context.colors`. Raw hex literals are avoided in feature code.

### Core Surface, Ink, and Semantic Roles

| Token | Light | Dark | Role |
|---|---|---|---|
| `sheet` | `#FFFFFF` | `#141312` | Primary page background (the map sheet) |
| `sheet2` | `#F3F2EF` | `#1E1D1B` | Navigation bar/rail, `Well` panels, empty photo slots |
| `sheet3` | `#E7E5E0` | `#2A2926` | Pressed states and elements on `sheet2` |
| `ink` | `#1C1B19` | `#F2F0EB` | Headings, names, primary text |
| `ink2` | `#45423C` | `#D2CEC6` | Running text, sighting stories, values |
| `muted` | `#5E5A52` | `#A9A49A` | Metadata, dates, ranks, photo credits |
| `rule` | `#E2E0DA` | `#34322E` | Hairlines between rows and sections |
| `rule2` | `#8A867D` | `#77736B` | Field, chip, and outlined button borders |
| `cover` | `#F28A1E` | `#3D2408` | Main screen cover band |
| `onCover` | `#1C1B19` | `#FFE7CC` | Text and icons on `cover` |
| `coverMark` | `#1C1B19` | `#FF9E3D` | `Lifer` wordmark on the Home cover |
| `coverSoft` | `#FFDDB4` | `#5A3510` | Active destination indicator in navigation bar/rail |
| `action` | `#F28A1E` | `#FF9E3D` | Primary actions (`LogSightingButton`, filled buttons) |
| `onAction` | `#1C1B19` | `#1C1B19` | Text and icons on `action` |
| `link` | `#1F64B4` | `#8DB8F2` | Grid blue for links, selection, and focus |
| `linkSoft` | `#DCE8F7` | `#1E3350` | Selected chip, segment, or row fill |
| `path` | `#2F8F3A` | `#6CC77A` | Footpath green for routes, waymark rings, and ticks |
| `access` | `#FFF0A6` | `#4A4012` | Access-land yellow wash for lifers and new ground |
| `accessEdge` | `#CC6E00` | `#E0A040` | Border of `access` washes and lifer tags |
| `error` | `#C8281A` | `#FF8A7A` | Validation and error states only |

### Group Colours (`LifeGroup`)

Every `LifeGroup` maps to a tab/cover fill (`groupFill` / `groupCover`), foreground ink (`onGroupFill` / `onGroupCover`), and sheet line/glyph ink (`groupLine`). Colour is always paired with a text label or `GroupIcon`.

| Group | `groupFill` (Light) | `onGroupFill` (Light) | `groupLine` (Light) | `groupCover` (Dark) | `groupFill` / `groupLine` / `onGroupCover` (Dark) |
|---|---|---|---|---|---|
| `birds` (Birds) | `#2B4CC4` | `#FFFFFF` | `#2B4CC4` | `#1C2750` | `#9DB0FF` |
| `mammals` (Mammals) | `#B8460F` | `#FFFFFF` | `#B8460F` | `#4D2511` | `#FFA477` |
| `reptiles` (Reptiles) | `#66751B` | `#FFFFFF` | `#66751B` | `#313515` | `#C3D36A` |
| `amphibians` (Amphibians) | `#6A3FA6` | `#FFFFFF` | `#6A3FA6` | `#322246` | `#C9A8F5` |
| `fish` (Fish) | `#0A6FA8` | `#FFFFFF` | `#0A6FA8` | `#103346` | `#7FC6F0` |
| `insects` (Insects) | `#E8A800` | `#1C1B19` | `#8F6700` | `#5E470C` | `#F2C341` |
| `arachnids` (Arachnids) | `#B32D5E` | `#FFFFFF` | `#B32D5E` | `#4C1C2D` | `#F59ABB` |
| `molluscs` (Molluscs) | `#0E7C7E` | `#FFFFFF` | `#0E7C7E` | `#123838` | `#6FD0CF` |
| `otherAnimals` (Other animals) | `#55606E` | `#FFFFFF` | `#55606E` | `#2B2E32` | `#B4BECB` |
| `plants` (Plants) | `#3A7D1E` | `#FFFFFF` | `#3A7D1E` | `#213816` | `#9BD27A` |
| `fungi` (Fungi) | `#8A4420` | `#FFFFFF` | `#8A4420` | `#3D2417` | `#E0A784` |
| `chromista` (Kelp and diatoms) | `#7A5C12` | `#FFFFFF` | `#7A5C12` | `#382D12` | `#D9BD72` |
| `protozoa` (Protozoa) | `#A3478F` | `#FFFFFF` | `#A3478F` | `#46253E` | `#EBA3DA` |
| `other` (Other life) | `#6B6862` | `#FFFFFF` | `#6B6862` | `#32312E` | `#C4C0B8` |

On dark `groupFill` tabs, `onGroupFill` is `#1C1B19`.

---

## 3. Typography (`lib/app/theme/theme.dart`)

Two bundled SIL OFL font families live in `assets/fonts/`:
- **`FiraSans`:** Used for wordmark, headings, body text, buttons, credits, and scientific italics.
- **`FiraSansCondensed`:** Used for map-specific labels (route waypoints, fore-edge tabs, scale bar figures).

All sizes are in `sp` and scale with `MediaQuery.textScalerOf(context)`.

| Role | Family & Weight | Size / Line Height | Tracking | Notes / Usage |
|---|---|---|---|---|
| `wordmark` | `FiraSans` 800 | `28 / 32` | `-0.01 em` | `Lifer` on Home cover band |
| `displayLarge` | `FiraSans` 700 | `48 / 52` | `-0.02 em` | Display scale |
| `displayMedium` | `FiraSans` 700 | `40 / 44` | `-0.015 em` | Display scale |
| `displaySmall` | `FiraSans` 700 | `34 / 40` | `-0.01 em` | Display scale |
| `headlineLarge` | `FiraSans` 700 | `30 / 36` | `-0.01 em` | Cover band screen title (`Tree of life`, group names) |
| `headlineMedium` | `FiraSans` 700 | `26 / 32` | `-0.005 em` | Species name on Home and Sighting page |
| `headlineSmall` | `FiraSans` 600 | `22 / 28` | `0` | AppBar screen headers |
| `titleLarge` | `FiraSans` 600 | `19 / 24` | `0` | Section headers (`SectionHeader`) |
| `titleMedium` | `FiraSans` 600 | `16 / 22` | `0` | Species/taxon names in list rows |
| `titleSmall` | `FiraSans` 600 | `14 / 20` | `0` | Small emphasis in running text |
| `scientific` | `FiraSans` 400 italic | `16 / 22` | `0` | Scientific names (`TaxonNameText`) |
| `number` | `FiraSans` 500 | `16 / 20` | `0` | Tabular figures (`FontFeature.tabularFigures()`) |
| `bodyLarge` | `FiraSans` 400 | `16 / 24` | `0` | Primary running text, sighting stories |
| `bodyMedium` | `FiraSans` 400 | `14 / 20` | `0` | Secondary running text, milestone captions |
| `bodySmall` | `FiraSans` 400 | `13 / 18` | `0` | Photo credits, subtle metadata |
| `labelLarge` | `FiraSans` 500 | `15 / 20` | `+0.005 em` | Buttons, inline action links |
| `labelMedium` | `FiraSans` 500 | `14 / 18` | `0` | Field labels, chips, status tags, dates |
| `labelSmall` | `FiraSans` 500 | `12 / 16` | `+0.01 em` | Captions, route rank prefixes, navigation labels |
| `mapLabel` | `FiraSansCondensed` 500 | `13 / 16` | `0` | Waypoint names, tab rail labels |
| `mapFigure` | `FiraSansCondensed` 500 | `12 / 14` | `0` | Tabular figures under `ScaleBar` |

**Scientific italics rule:** Italic styling applies only to genus and below (`TaxonRow.isItalic`); family and higher taxonomic ranks remain upright.

---

## 4. Spacing, Radii, Layout, and Motion Tokens

### Spacing (`Insets`)
All spacing uses whole multiples of the `4 dp` unit:
- `xxs`: `4 dp`
- `xs`: `8 dp`
- `sm`: `12 dp`
- `md`: `16 dp`
- `lg`: `20 dp`
- `xl`: `24 dp`
- `xxl`: `40 dp`
- `screen`: `16 dp` horizontal page margin
- `touch`: `48 dp` minimum interactive target dimension
- `measure`: `600 dp` maximum content column width
- `railFrom`: `600 dp` adaptive breakpoint (switches from bottom `NavigationBar` + floating `LogSightingButton` to side `NavigationRail` with flat `LogSightingButton` in its `leading` slot)

### Radii (`Radii`)
- `box`: `4 dp` for all on-sheet controls, thumbnails, wells, tags, buttons, fields, and tabs.
- `sheet`: `8 dp` for dialogs, bottom sheets, and pickers rising over the sheet.

### Elevation & Depth
- Flat hierarchy separated by `1 px` `rule` hairlines (`RuledList`, `Divider`).
- Elevation (`3`) is reserved for floating overlays: the floating `LogSightingButton` (when `< 600 dp`), dialogs, bottom sheets, popup menus, snackbars, and the `TabRail` hold callout.

### Motion (`Motion`)
- `micro`: `100 ms` (thumbnail image arrival, tab pull-out)
- `short`: `200 ms` (selections, value changes)
- `long`: `300 ms` (large photo arrival, page transitions)
- Curves: `easeOut` = `Cubic(0.2, 0, 0, 1)`, `easeInOut` = `Cubic(0.65, 0, 0.35, 1)`
- `Motion.of(context, duration)` returns `Duration.zero` when `MediaQuery.disableAnimationsOf(context)` is `true`.

---

## 5. Core Components

- **`AppShell` & `LogSightingButton` (`lib/app/shell.dart`):** Three destinations (`Home`, `Tree`, `Profile`). Below `600 dp`: bottom `NavigationBar` (`80 dp` tall on `sheet2` with top `rule` hairline) and an extended `LogSightingButton` floating bottom-right on `Home` and `Tree`. From `600 dp` up: side `NavigationRail` on `sheet2` with a trailing `rule` hairline and a flat `elevation: 0` `LogSightingButton` in `leading`.
- **`CoverPage` & `CoverBand` (`lib/app/widgets/map.dart`):** Full-bleed coloured cover band across the top (extending behind the status bar) paired with `Measured` (`Insets.extra`) to keep sheet content within `600 dp` while allowing horizontal media (`SheetBleed`) to bleed to screen edges.
- **`RouteLine` & `Footpath` (`lib/app/widgets/map.dart`):** Draws a species' lineage in `3 dp` `path`-green dashes (`8 dp` dash / `4 dp` gap) with `6 dp` radius waymarks. Names alternate above and below the path and wrap up to `3` lines (`_AlongLayout._lines`); if any waypoint name needs more than `3` lines or neighbours collide at larger text scales or narrow widths, `RouteLine` automatically switches to the vertical stacked `_down` layout so names are never truncated with `…`. New ground is highlighted with `access` fill and `accessEdge` border.
- **`ScaleBar` (`lib/app/widgets/map.dart`):** Five alternating `ink`/`sheet` divisions (`10 dp` tall) with `1.5 dp` `ink` border, tabular `mapFigure` milestone ticks below, and an `action`-orange marker at the user's species count. Wrapped in `IgnorePointer` and `ExcludeSemantics` because the milestone sentence beside it carries the accessible reading and taps near its top margin may belong to the inline link above.
- **`TabRail` (`lib/app/widgets/map.dart`):** Proportional vertical tabs (`32 dp` wide at rest, `40 dp` when pulled out, `4 dp` gap, `16 dp` minimum height, `160 dp` maximum height, `4 dp` leading corners) in a `48 dp` hit strip. Holding or dragging vertically displays a floating `_Callout` at full text scale.
- **`PressableSurface`, `Well`, `RuledList`, `SectionHeader`, `InlineLink` (`lib/app/widgets/common.dart`):** Shared structural primitives keeping semantic trees clean (`MergeSemantics`), tap targets at least `48 dp`, and flush link alignment.
- **`TaxonThumb`, `TaxonNameText`, `Tag` (`lib/app/widgets/taxon_widgets.dart`):** Square `52 dp` (default) thumbnails with `1 px` `rule` border and `GroupIcon` fallback; common/scientific name pairing; `Tag` for `"Lifer"` (`access`/`accessEdge`) or `"To identify"` (`rule2`).
- **`LargePhoto`, `PhotoCredit`, `LiferLabel` (`lib/app/widgets/photos.dart`):** Full-width media slots, wrapping photo attributions (`48 dp` tap target when `linked: true`), and `access`-yellow `"No. N on your list"` badges.
- **`GroupIcon` (`lib/app/widgets/group_icon.dart`):** Custom `24×24` stroked line glyphs (`1.8` stroke) for birds, fish, reptiles, amphibians, arachnids, and fungi; outlined Material icons for the remaining groups.

---

## 6. Accessibility & Platform Notes

- **Text scaling:** Tested at `1.0x`, `1.3x`, and `2.0x`. `RouteLine` wraps up to 3 lines or stacks vertically without ellipsis (`test/app/route_line_test.dart`). `TabRail` clamps label scaling to fit tab width while showing full-scale labels in the drag/hold callout.
- **Touch targets:** All interactive controls meet `48 dp` (`Insets.touch`) minimum height/width. On `Home`, the inline `"1 to identify"` link (`_ListSummary`) preserves single-line prose typography while `_ReachBelow` extends its hit area downward into the empty space above the non-interactive `ScaleBar` up to `48 dp` from line top (`test/features/home_screen_test.dart`).
- **Known layout issue (iPhone safe areas):** With status bar and home indicator insets on a `393×852` iPhone 15/16, Home's floating `LogSightingButton` overlaps the right half of `ScaleBar` at rest until scrolled (`docs/06-design.md`). Android phones (`412×915`) and compact iPhones (`375×667`) clear cleanly.
- **Colour & contrast:** Light and dark palettes are verified for WCAG AA text contrast across surfaces and group bands. Every group colour and status badge is paired with text or an icon.
