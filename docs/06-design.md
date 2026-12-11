# 6 · Design

**The spec:** [`DESIGN.md`](../DESIGN.md) at the root of the repository sets out the design system in full: its tokens, components and rules, written from the built app. [`PRODUCT.md`](../PRODUCT.md) says who Lifer is for and what it must never look like. This chapter is the overview: the direction, the navigation, the screens and how they behave.

**Mockups:** [Lifer — app design](https://claude.ai/artifact/S78eYoUqbmeGBzEdpozxn4) holds the five core screens as a clickable prototype (press Play) and a design-system board. It shows the earlier field-register look: its flows still hold, but not its colours or type. The screenshots in `test/goldens/screens/` show the app as it is now.

## Direction: your own map of the tree of life

Lifer looks like an Ordnance Survey Explorer map of the tree of life, made for one naturalist. A white map sheet sits under an Explorer-orange cover band. Each species' lineage is walked as a waymarked footpath, and the groups you have seen stand as tabs down the sheet's edge. It avoids the usual look of nature apps, with green photo cards, progress rings and badges. It also replaces the cream-and-serif "field register" that came before it, which read as a template.

- **Cover and sheet.** The main screens (Home, Tree, Profile) open under a band in Explorer orange (`#F28A1E`), with a white sheet beneath. A group's page in the tree takes its group's colour for its band: Birds in lake blue, Plants in woodland green.
- **The route.** A species' place in the tree is drawn as a footpath from its kingdom through class, order, family and genus to the species, with names set alternately above and below. The ground a sighting broke for you (a first bird, a new family) is washed in access-land yellow with an orange edge, and a line names the highest of it: "New kingdom for you: Plants." Tap a waymark to open that group in the tree. "Your tree" is drawn the same way: one footpath per branch, a waymark at every rank.
- **The tab rail.** On Home, each group on your list stands as a tab down the right edge, its height in proportion to how many species you have seen in it. The latest sighting's group stands proud. Tap a tab, or slide a finger along the rail and let go, to open that group in the tree. Tabs sit on the 4 dp unit: 32 dp deep (40 when proud), 4 dp apart, at least 16 dp tall, with 4 dp corners.
- **Type does the work.** Fira Sans sets everything: bold for names, italic for scientific names. Fira Sans Condensed sets the map's own labels: the route, the tabs and the scale bar. Hierarchy comes from size and weight, never from cards.
- **Marks mean numbers.** The scale bar measures your list against the next milestone, with its sentence printed beneath it as a map prints a scale's caption, and a tab's height is a species count. There are no decorative badges, rings, progress bars or confetti.
- **Every record states its status where it sits:** "No. 3 on your list", "Lifer", "To identify", "Captive".
- **Standard controls.** The navigation, buttons, fields, lists and dialogs are Material 3's, so the app works the way an Android or iPhone user expects. The map lends its look to the content, not to the controls.

### How it was made

The redesign followed [impeccable](https://github.com/pbakaus/impeccable)'s process:

1. `PRODUCT.md` recorded who Lifer is for (all-round naturalists), when it is used (logging outdoors, and looking back at home), what should stand out (your sightings as a tree) and what to avoid (gamified, cutesy).
2. A critique of the field-register look.
3. A search for real-world visual languages that belong to naturalists.
4. A seeded roll dealt the Ordnance Survey map against six challengers. You chose it, together with the fore-edge tabs of one challenger, an acetate tab board.
5. A direction contract fixed the thesis, palette, type and first screen (`.impeccable/surfaces/`).
6. The build.
7. A finish review by a separate reviewer, against impeccable's craft floor and its Android and iOS references.
8. `DESIGN.md` and `.impeccable/design.json`, written from the built app.

The screenshots for the review are Flutter test renders, not emulator captures, because the cloud session has no emulator.

avoid-ai-design's checker still runs after every file Claude Code edits in this repository, and reports serious tells straight back to it. It reads web files only, so it covers mockups and pages rather than the Flutter code (see `.claude/hooks/avoid-ai-design/README.md`).

## Principles

1. **Credit every photo.** Show only openly licensed images, always with author and licence.
2. **Science-correct.** Label the rank at every level, and show renames and synonyms instead of hiding them.
3. **Colour is a hint.** Every coloured mark also has a label or icon, and all text meets WCAG AA.
4. **Offline is normal.** Saving never waits for a signal, and sync state is stated calmly.
5. **Thumb-sized.** Touch targets are 48 dp or larger (Android's minimum, and above iOS's 44 pt), with one primary action per screen.

## Navigation

- **Tabs:** Home, Tree and Profile, in a Material 3 navigation bar. On a screen 600 dp or wider (a tablet, or a phone on its side) the same tabs stand in a navigation rail at the side instead. Nearby joins them with the local packs of milestone 2.
- **Log sighting:** one extended button, bottom right, on Home and Tree. From 600 dp it moves to the head of the navigation rail, as a flat button that stays on every tab. Known issue: on a phone where Home's scale bar comes to rest at the button's height (an iPhone 15 or 16, with its status bar and home indicator), the button covers the bar's right half until the page is scrolled.
- **Pushed screens:** species page, tree levels, the full life list, sighting detail and edit, taxonomy updates, settings pages.
- **Modal flow:** log a sighting = find the species → log the details.
- **Wide screens:** every screen keeps its content to one centred column 600 dp wide. Cover bands and photos still run to the edges.
- **Deep links:** `lifer://taxon/{id}` and `lifer://sighting/{id}`. Inside the app these are already the routes `/taxon/{id}` and `/sighting/{id}`; the `lifer://` scheme is not registered with iOS or Android yet.

## Screens in v1

| Screen | Purpose | In mockups | Built in milestone 1 |
|---|---|---|---|
| Home | The cover band with the wordmark, search and the date. A notice when a taxonomy change needs your choice. The latest sighting: its photo, with "No. N on your list" on a lifer and the photo's credit as a caption; its names; the sighting told as a sentence; its route through the tree. Your life list: the count and new this year, with any sightings still to name as a "1 to identify" link at the end of that line; then the scale bar to the next milestone, its sentence beneath it. A strip of earlier sightings that runs off the screen's edge. The tab rail down the right edge | Yes, as the earlier life list home | Yes |
| Tree: Your tree | The default view, under a "Tree of life" band. A cladogram of only the species you have seen, drawn as waymarked footpaths: Life, then a row for every rank on the way (kingdom, class, order, family), with your species at the tips. Each rank is a hollow path-green waymark with its name, rank and other name in the condensed map face; a group's root (Birds, Plants) is filled with its group colour, the only colour on the tree. The ground your latest lifer broke takes orange waymarks and the access-land wash. The last group before a branch splits carries your count there and a chevron that folds what lies beneath it. Tapping a waymark's row opens that group in All life | No, designed in the app | Yes |
| Tree: All life | Behind a "Your tree / All life" switch. Each group's page opens under a band in the group's colour, with its rank, other name and "N of T species seen", and its route from the kingdom. Then its members, each with "seen of total" as a figure; no progress bars. Sort by most seen, A–Z or largest; show or hide unseen groups | Yes | Yes |
| Species page | Full-width photo with its credit, names and authority, whether you have seen it ("2 sightings, 1 heard only"; "First seen 14 Mar, last heard 20 May, always at Garden."), your latest note, your sightings, its route through the tree and your count at each level (never fewer at a rank than at the rank beneath it), Wikipedia summary, cross-reference IDs | Yes | Yes |
| Add 1 · find the species | Search with group filters; "Near you" first; former names searchable; "Save as unidentified" | Yes | Yes, except "Near you", which needs the local packs of milestone 2 |
| Add 2 · log the sighting | Lifer line; when, where, how many; how you detected it (seen / heard only / signs / other); wild or not; notes; your photos; save works offline | Yes (the mockup still shows an older "photo" option) | Yes, except your own photos |
| Full life list | Filter by group, year and evidence; sort by recent, A–Z or taxonomic; list or photo-grid view | Grid tile on design board | Partly: filter by group or name; sort by newest or oldest lifer, A–Z or most seen; list or grid. Year and evidence filters and taxonomic order are still to come |
| Sighting detail and edit | The photo across the top, with "No. N on your list" on a lifer; the names; the sighting told as a sentence ("Two birds heard at Garden this morning."); its route through the tree, with the ground it broke washed yellow, or which sighting of the species it was; your note as a quotation; then the exact time, the place to the metre and the name as recorded. Edit everything; delete with undo | No, designed in the app | Yes |
| Taxonomy updates | Swap notices; split chooser with candidate photos | No, designed in the app | Yes. A split doesn't yet suggest the species recorded nearest each sighting |
| Settings | Region and names, what counts, export and import, cache size, sources and credits, about | No, designed in the app | Yes, as the Profile tab under its own band, without cache size |
| First run | Choose region (for names and ranking); explain location use (only when logging) | To design | Not yet. The region starts as the UK and is changed in Profile, and location is asked for only when you tap "Use my location" |

## Interaction details

- **The lifer moment:**
  - The save screen says the sighting is new ("New lifer: species #249 on your list"), and a "Lifer!" message follows once it is saved.
  - On the sighting page and Home, a lifer's photo carries "No. 249 on your list" in access-land yellow.
  - In lists a lifer carries a small yellow "Lifer" tag.
  - Its route washes the ground it broke in yellow. It is pleased but calm.
- **Sightings read as sentences:** the sighting page and Home tell a sighting the way a notebook would: how many (left out when it is one, the form's starting count), of what, how you knew, where and when. Recent times read as "this morning" or "last night", older ones as "on Monday afternoon, 7 December". A date recorded only to the month or year says no more than that.
- **Names:**
  - The common name comes first, in bold, with the scientific name always visible beneath it in italic. A setting puts scientific names first.
  - **Italicise genus and below only**; family and higher ranks stay upright.
  - Above species, the rank comes first: "Genus *Turdus*".
- **Seen species** carry a tick, as on a checklist.
- **Unidentified sightings** are marked "To identify", with a shortcut to identify them.
- **Offline:** search says it can't reach iNaturalist, shows the species saved on the phone, and still offers save-as-unidentified. Nothing else changes.
- **Totals** show "seen of total" against the reference taxonomy. Percentages appear only where they are meaningful.
- **Ranks:** the species page lists the main ranks from kingdom to species, with intermediate ranks (subphylum, superfamily…) behind "Show all levels".
- **Links** are grid-blue text set flush with the column, not buttons. Rows that open a deeper level (a group in the tree, a settings page) end in a chevron; rows of records (sightings, species) do not.

## Design tokens, in brief

The tokens live in `lib/app/theme/` (`colors.dart` and `theme.dart`). `DESIGN.md` has them in full.

### Colour roles

| Role | Light | Dark | Use | Contrast (light / dark) |
|---|---|---|---|---|
| Sheet | `#FFFFFF` | `#141312` | The map sheet: every screen's ground | n/a |
| Sheet 2 | `#F3F2EF` | `#1E1D1B` | Photo wells, the navigation bar and rail | n/a |
| Ink | `#1C1B19` | `#F2F0EB` | Primary text | 17.2 / 16.3 on the sheet |
| Ink 2 | `#45423C` | `#D2CEC6` | Secondary text, the sighting's story | 10.0 / 11.8 |
| Muted | `#5E5A52` | `#A9A49A` | Labels, metadata, scientific names | 6.9 / 7.5 (6.1 / 6.8 on sheet 2) |
| Rule 2 | `#8A867D` | `#77736B` | Field and chip outlines | 3.6 / 3.9 (non-text, needs 3:1) |
| Cover | `#F28A1E` | `#3D2408` | The cover band, under ink (light) or pale orange (dark) | 6.9 / 12.1 |
| Action | `#F28A1E` | `#FF9E3D` | The Log sighting button and the main button on a screen, under ink | 6.9 / 8.4 |
| Link | `#1F64B4` | `#8DB8F2` | Links, selection, focus | 5.9 / 9.1 |
| Path | `#2F8F3A` | `#6CC77A` | Route lines, ticks and waymark rings (marks only) | 4.1 / 8.9 (marks need 3:1) |
| Access | `#FFF0A6`, edge `#CC6E00` | `#4A4012`, edge `#E0A040` | New ground and the lifer label | ink on it 15.0 / 9.1 |
| Error | `#C8281A` | `#FF8A7A` | Errors | 5.6 / 8.1 |

### Group colours (always paired with a label or icon)

Fourteen groups take colours from a map's own inks: birds in lake blue, mammals in road oxide, reptiles in heath olive, amphibians in boundary violet, fish in river blue, insects in minor-road yellow, arachnids in tourist magenta, molluscs in tide teal, plants in woodland green, fungi in contour brown, and so on. They colour the tabs, the branches of your tree and a group page's band. In dark mode the bands use a deep mix of each colour under a pale tint of it. Every pairing of text on a group colour meets AA.

### Type: Fira Sans and Fira Sans Condensed

Fira Sans, a humanist sans cut for small screens, sets everything; its italic sets scientific names. Fira Sans Condensed sets the map's own labels. Both are bundled under the SIL Open Font License, and counts use tabular figures so they line up.

| Style | Font | Size / line height | Example |
|---|---|---|---|
| Wordmark | Fira Sans 800 | 28/32 | Lifer, on the Home band |
| Headline large | Fira Sans 700 | 30/36 | A band's title: Tree of life, Aves |
| Headline medium | Fira Sans 700 | 26/32 | A species name on Home and the sighting page |
| Headline small | Fira Sans 600 | 22/28 | Screen headers |
| Title large | Fira Sans 600 | 19/24 | Section headings |
| Title medium | Fira Sans 600 | 16/22 | Eurasian Blackbird, in rows |
| Scientific | Fira Sans 400 italic (genus and below) | 16/22 | *Turdus merula* |
| Body | Fira Sans 400 | 16/24, 14/20, 13/18 | Running text, notes, metadata |
| Label | Fira Sans 500 | 15/20, 14/18, 12/16 | Buttons, field labels, tab labels |
| Map label | Fira Sans Condensed 500 | 13/16 | Route names, the tabs |
| Map figure | Fira Sans Condensed 500, tabular | 12/14 | The scale bar's figures |

All sizes scale with the system text size.

### Spacing, shape and depth

- **Spacing:** one 4 dp unit in whole multiples: 4, 8, 12, 16, 20, 24 and 40. Screen margins are 16, touch targets at least 48, and a column of content at most 600 wide.
- **Radii:** 4 for everything on the sheet (photos, fields, chips, buttons, labels); 8 for sheets and dialogs that rise over it.
- **Depth:** flat. Rules separate rows. Only what floats over the sheet casts a shadow: the Log sighting button (flat in the navigation rail), menus, dialogs, sheets and messages.
- **Icons:** Material's outlined icons for the interface, filled for the selected tab. Birds, fish, reptiles, amphibians, spiders and fungi have line glyphs drawn in `group_icon.dart`, because the icon font has no bird but Flutter's mascot, and its fish is a meal on a plate. The other groups use the icon font.
- **Photos:** cropped and never stretched, always with a credit set in full: it wraps rather than being cut short. Where the photo itself opens something (Home), the credit is a plain caption; elsewhere it links to the photo's page. Until a photo loads, its slot is sheet 2; with no open photo, the slot shows the group's glyph in its colour.

### Motion

| Token | Duration | Use |
|---|---|---|
| Micro | 100 ms | Small changes, such as a thumbnail's photo arriving |
| Short | 200 ms | Selection, a tab sliding out, a value changing |
| Long | 300 ms | Larger changes: the species photo arriving, a page |

Things arriving ease out with Material's standard curve, `Cubic(0.2, 0, 0, 1)`. Things moving across the screen use `Cubic(0.65, 0, 0.35, 1)`. Pages move with Android's predictive-back transition, and on the iPhone with its own slide and edge-swipe back. `Motion.of` returns zero when the system asks for reduced motion, so things change at once.

## Accessibility checklist

- AA contrast for all text (ratios above), in light and dark mode.
- Text scales with the system setting: rows grow to fit, and the route sets every name in full (wrapping across up to three lines along the path, otherwise stacking its stops down the page). A tab's label grows until its line fills the tab (150%); past that, the callout on a held tab shows it at full size, as a tab bar's large-content viewer does. Screens are checked at 130% and 200%, and with phone safe-area bars (iPhone status bar and home indicator; Android status bar, camera cutout and gesture bar).
- Screen readers read each row as one item, in the order it is drawn. A route's waymark reads as its rank, name and whether it is new ground ("Species Song Thrush, new ground"). A row of your tree reads as its name, rank and count ("Thrushes, family Turdidae, 2 species of yours"). A tab reads "Birds, 2 species", and opens its group. Thumbnails are silent, because their row carries the name.
- Touch targets are 48 dp or larger, the route's waymarks included, and every icon-only button has a label. An inline link at the end of a count line such as "1 to identify" keeps its line height while its touch target extends below the line for a full 48 dp from line top into non-tappable space (`ScaleBar`); a screen reader reads it in full, "1 sighting to identify".
- Every screen is checked in CI against Flutter's tap-target, label and text-contrast guidelines.
- Reduced motion is respected, and dark mode is supported.

## Localisation

British English first. UI strings belong in ARB files (Flutter `gen-l10n`), and dates use `intl`. So far only the app shell's strings are there: milestone 1's screen text is still written inline in Dart, and moves to ARB files before a second language is added. Species names come from iNaturalist by locale and region. Units (km or miles) follow the system setting, overridable in Settings.
