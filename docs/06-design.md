# 6 · Design

**Mockups:** [Lifer — app design](https://claude.ai/artifact/S78eYoUqbmeGBzEdpozxn4). The canvas holds the five core screens as a clickable prototype (press Play) and a design-system board. It predates the December 2026 redesign below, so its colours, type and cards are the old ones; the screen layouts and flows still hold. The screenshots in `test/goldens/screens/` show the app as it is now.

## Direction: a field register

Lifer should look like a naturalist's notebook set in type: paper, ink and one green, with lists ruled like a register. It should not look like a generic app template.

- **Paper and ink.** A near-white paper with green-black ink; secondary text is a muted green-grey, never a pale grey.
- **One green, used sparingly.** The leaf green marks the main action, the selected state, focus, and lifers, and nothing else.
- **Rules, not cards.** Lists are rows between hairline rules that span the text column. The only filled panels are wells, for a note or a notice, such as your latest note on a species. Nothing sits in a card inside a card.
- **Square-ish.** Every box has a 4 px radius: fields, chips, buttons, thumbnails. Sheets and dialogs have 12 px. No button or chip is a pill.
- **Type does the work.** A serif for names and headings, a grotesque for everything else, and no all-caps labels.
- **Plain words.** Sentence case everywhere. Meta lines are joined with commas ("Garden, heard, 2nd sighting"), not middle dots. Status words are just words: "Lifer" in green, "To identify" in grey.
- **Motion only for state.** Changes of state ease out quickly, nothing bounces, and reduced motion turns it off.

### How it was made

The direction was set with six design skills. Hallmark's *Garden* theme was the starting point: paper, a serif display face and a botanical green. Audits against avoid-ai-design, impeccable, taste and ui-ux-pro-max then changed four things: a whiter paper than Garden's oat, the green kept for state and action, rules in place of cards, and 4 px boxes in place of pills. Their rules were applied by hand, because none of their checkers reads Flutter code:

- impeccable's detector
- avoid-ai-design's `detect.mjs`
- hallmark's sloplint
- taste's browser checks

Emil Kowalski's motion skill guided the motion: short durations and a strong ease-out. Every pair of colours was checked for WCAG contrast with a script before it went in.

avoid-ai-design's checker now runs after every file Claude Code edits in this repository, and reports serious tells straight back to it. It reads web files only, so it covers mockups and pages rather than the Flutter code (see `.claude/hooks/avoid-ai-design/README.md`).

## Principles

1. **Credit every photo.** Show only openly licensed images, always with author and licence.
2. **Science-correct.** Label the rank at every level, and show renames and synonyms instead of hiding them.
3. **Colour is a hint.** Every coloured mark also has a label or icon, and all text meets WCAG AA.
4. **Offline is normal.** Saving never waits for a signal, and sync state is stated calmly.
5. **Thumb-sized.** Touch targets are 48 dp or larger (Android's minimum, and above iOS's 44 pt), with one primary action per screen.

## Navigation

- **Tab bar:** Home · Tree · **＋ Add** · Profile, in equal columns. The app opens on Home; the full life list is a pushed screen from it. Nearby joins as a fifth with the local packs of milestone 2, which puts Add in the centre.
- **Pushed screens:** species page, tree levels, sighting detail and edit, taxonomy updates, settings pages.
- **Modal flow:** Add sighting = find the species → log the details.
- **Deep links:** `lifer://taxon/{id}` and `lifer://sighting/{id}`. Inside the app these are already the routes `/taxon/{id}` and `/sighting/{id}`; the `lifer://` scheme is not registered with iOS or Android yet.

## Screens in v1

| Screen | Purpose | In mockups | Built in milestone 1 |
|---|---|---|---|
| Home | A greeting with the date; notices (taxonomy changes, sightings waiting for a name); the latest sighting as a large photo with its story and, for a lifer, its number on the list; your list's total, new this year, kingdom bar and the next milestone; a strip of earlier sightings | Yes, as the earlier life list home | Yes. Redesigned after the first test build, which opened on a denser life list |
| Tree: Your tree | The default view. A cladogram of only the species you have seen: Life, then kingdom, class, order and family, with your species at the tips. A run of groups where nothing else branches off shares one line ("Animals › Birds › Perching Birds › Thrushes"). Branches take the kingdom's colour. Tapping a group opens it in All life; its chevron folds it | No, designed in the app | Yes |
| Tree: All life | Behind a "Your tree / All life" switch. Walk the whole hierarchy with "seen / total" and a progress bar at every level; sort by most seen, A–Z or largest; show or hide unseen groups | Yes | Yes |
| Species page | Full-width photo with its credit as a caption, names and authority, whether you have seen it, a short table of facts (IUCN status, origin, other names, subspecies), your sightings, classification with your count at each level, Wikipedia summary, cross-reference IDs | Yes | Yes |
| Add 1 · find the species | Search with group filters; "Near you" first; former names searchable; "Save as unidentified" | Yes | Yes, except "Near you", which needs the local packs of milestone 2 |
| Add 2 · log the sighting | Lifer line; when, where, how many; how you detected it (seen / heard only / signs / other); notes; your photos; save works offline | Yes (the mockup still shows an older "photo" option) | Yes, except your own photos |
| Full life list | Filter by group, year and evidence; sort by recent, A–Z or taxonomic; list or photo-grid view | Grid tile on design board | Partly: filter by group or name; sort by newest or oldest lifer, A–Z or most seen; list or grid. Year and evidence filters and taxonomic order are still to come |
| Sighting detail and edit | The photo across the top with a "Lifer No. N" label; the names; the sighting told as a sentence ("Two birds heard at Garden this morning."); the first group it brought to your list ("A new family on your list: Thrushes (Turdidae).") or which sighting of the species it was; your note set as a quote; then the exact time, the place to the metre and the name as recorded. Edit everything; delete with undo | No, designed in the app | Yes |
| Taxonomy updates | Swap notices; split chooser with candidate photos | No, designed in the app | Yes. A split doesn't yet suggest the species recorded nearest each sighting |
| Settings | Region and names, what counts, export and import, cache size, sources and credits, about | No, designed in the app | Yes, as the Profile tab, without cache size |
| First run | Choose region (for names and ranking); explain location use (only when logging) | To design | Not yet. The region starts as the UK and is changed in Profile, and location is asked for only when you tap "Use my location" |

## Interaction details

- **The lifer moment:** a green line under the species on the save screen ("New lifer: species #249 on your list"), a "Lifer!" message once it is saved, and a green "Lifer" beside the name in lists. On the sighting page and Home, a lifer's photo carries a paper label, "Lifer No. 249", like a specimen tag. It is pleased but calm.
- **Sightings read as sentences:** the sighting page and Home tell a sighting the way a notebook would: how many (left out when it is one, the form's starting count), of what, how you knew, where and when. Recent times read as "this morning" or "last night", older ones as "on Monday afternoon, 7 December", and a date recorded only to the month or year says no more than that.
- **Names:** the common name comes first, in the serif, with the scientific name always visible beneath it in the serif italic. A setting puts scientific names first. **Italicise genus and below only**; family and higher ranks stay upright. Above species, the rank comes first: "Genus *Turdus*".
- **Seen species** carry a tick, as on a checklist.
- **Unidentified sightings** are marked "To identify", with a shortcut to identify them.
- **Offline:** search says it can't reach iNaturalist, shows the species saved on the phone, and still offers save-as-unidentified. Nothing else changes.
- **Totals** show "seen of total" against the reference taxonomy. Percentages appear only where they are meaningful.
- **Ranks:** the species page lists the main ranks from kingdom to species, with intermediate ranks (subphylum, superfamily…) behind "Show all levels".
- **Links** are underlined ink text set flush with the column, not coloured buttons. Rows that open a deeper level (a group in the tree, a settings page) end in a chevron; rows of records (sightings, species) do not.

## Design tokens

The tokens live in `lib/app/theme/` (`colors.dart` and `theme.dart`); this is a summary.

### Colour roles

| Role | Light | Dark | Use | Contrast (light / dark) |
|---|---|---|---|---|
| Paper | `#FAFAF7` | `#0F1410` | App background, fields | n/a |
| Paper 2 | `#F1F2EC` | `#171E18` | Wells, tab bar, photo placeholders | n/a |
| Paper 3 | `#E6E7DF` | `#1F2821` | Disabled buttons, switch tracks | n/a |
| Ink | `#072311` | `#ECEADE` | Primary text | 16.0 / 15.4 on paper |
| Ink 2 | `#223C28` | `#C9CDBE` | Secondary text | 11.5 / 11.5 |
| Muted | `#4D5D4C` | `#A1AB9C` | Labels, metadata, scientific names | 6.7 / 7.8 (6.3 / 7.1 on paper 2) |
| Rule | `#D7D9CE` | `#303830` | Hairlines between rows | decorative |
| Rule 2 | `#7D8B78` | `#637060` | Field and chip outlines | 3.4 / 3.6 (non-text, needs 3:1) |
| Leaf green | `#1F6A19` | `#99D079` | The main action, selection, focus, lifers | 6.4 / 10.3 |
| On green | `#FAFAF7` | `#0F1410` | Text on green buttons | 6.4 / 10.3 |
| Green soft | `#DBEFD1` | `#1C3517` | Selected chips | ink 13.7 / 11.1, green 5.5 / 7.4 |
| Error | `#BE2323` | `#F6857A` | Errors | 5.8 / 7.6 |

There is no second accent: the old amber for lifers is gone, and lifers share the one green.

### Kingdom colours (always paired with a label or icon)

Field-guide pigments, used for the kingdom bar and group glyphs.

| Kingdom | Light | Dark |
|---|---|---|
| Animals | `#386695` | `#84AFDC` |
| Plants | `#3F7932` | `#8BC27F` |
| Fungi | `#855831` | `#CEA07B` |
| Chromista | `#756A24` | `#BDB372` |
| Protozoa | `#9D486C` | `#DD90AE` |
| Bacteria | `#457179` | `#8AB3BB` |
| Archaea | `#936D24` | `#D7B16F` |
| Other | `#72726C` | `#ABABA4` |

Every one is at least 4.5:1 on paper and 4.2:1 on paper 2 in light mode, and 7.0:1 in dark mode, well above the 3:1 that marks and icons need.

### Type: Vollkorn and Hanken Grotesk

Vollkorn, a book serif, sets names and headings; its italic sets scientific names. Hanken Grotesk sets everything else. Both are bundled under the SIL Open Font License, and both use lining figures: Vollkorn's own old-style figures make 0 read as o and 1 as I. Hanken's figures are all one width, so counts line up.

| Style | Font | Size / line height | Example |
|---|---|---|---|
| Display large | Vollkorn 600, −2% tracking | 104/100 | The life-list figure |
| Display medium | Vollkorn 600 | 56/56 | The count at the top of the tree |
| Headline large | Vollkorn 600 | 33/38 | Your life list, a species name |
| Headline small | Vollkorn 600 | 23/28 | Screen headers |
| Title large | Vollkorn 600 | 19/24 | Section headings |
| Title medium | Vollkorn 600 | 17/22 | Eurasian Blackbird, in rows |
| Scientific | Vollkorn 400 italic (genus and below) | 15/20 | *Turdus merula* |
| Body | Hanken Grotesk 400 | 16/24, 14/20, 13/18 | Running text, notes, metadata |
| Label | Hanken Grotesk 500 | 16/20, 14/18, 12/16 | Buttons, field labels, tab labels |

Headings are tracked in slightly, from −0.4% at 19 px to −2% at 104 px. All sizes scale with the system text size, up to 200%.

### Spacing, shape and depth

- **Spacing:** 4, 8, 12, 16, 20, 24 and 40. Screen margins are 20, and minimum touch targets 48.
- **Radii:** 4 for every box (fields, chips, buttons, thumbnails, wells); 12 for sheets and dialogs.
- **Depth:** flat. Hairline rules separate rows, and wells are a step darker than the paper. The only shadow is a faint one under pop-up menus.
- **Fields:** a 1 px outline in rule 2 that turns into a 2 px green line on focus, with the label set above the box, not inside it.
- **Buttons:** one filled green button per screen, for the main action; outlined buttons for the rest; links as underlined ink text.
- **Press feedback:** a flat ink highlight, with no ripple.
- **Icons:** Material's outlined icons for the interface, filled for the selected tab. Birds, fish, reptiles, amphibians, spiders and fungi have line glyphs drawn in `group_icon.dart`, because the icon font has no bird but Flutter's mascot, and its fish is a meal on a plate. The other groups use the icon font.
- **Photos:** square thumbnails with a 4 px radius and a hairline border, cropped and never stretched. The species photo runs full width, about 300 px tall, with its credit as a caption beneath it ("© Luiz Lapa, CC BY, iNaturalist") and its back and share buttons on paper discs. Until a photo loads its slot is paper 2, and when there is no open photo the slot shows the group glyph.

### Motion

| Token | Duration | Use |
|---|---|---|
| Micro | 120 ms | Small changes, such as a thumbnail's photo arriving |
| Short | 220 ms | Selection, such as the tab marker |
| Long | 420 ms | Larger changes, such as the species photo arriving |

Easing is a quick ease-out, `Cubic(0.16, 1, 0.3, 1)`, for things arriving, and `Cubic(0.65, 0, 0.35, 1)` for things moving across. A photo and its placeholder cross-fade over the same time, so the photo shows when the fade ends. `Motion.of` returns zero when the system asks for reduced motion, so things change at once.

## Accessibility checklist

- AA contrast for all text (ratios above).
- Text scales up to 200%: rows grow to fit, and a name too long for its line ends in an ellipsis instead of overlapping.
- Screen readers read each row as one item, in the order it is drawn: name, "Lifer", scientific name, place and date. The species photo reads "Photo 1 of 3 of Eurasian Blackbird", and its caption "Photo credit: © Luiz Lapa, CC BY, iNaturalist". Thumbnails are silent, because their row carries the name.
- Touch targets are 48 dp or larger, and every icon-only button has a label.
- Every screen is checked in CI against Flutter's tap-target, label and text-contrast guidelines.
- Reduced motion is respected, and dark mode is supported.

## Localisation

British English first. UI strings belong in ARB files (Flutter `gen-l10n`), and dates use `intl`. So far only the app shell's strings are there: milestone 1's screen text is still written inline in Dart, and moves to ARB files before a second language is added. Species names come from iNaturalist by locale and region. Units (km or miles) follow the system setting, overridable in Settings.
