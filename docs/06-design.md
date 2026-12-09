# 6 · Design

**Mockups:** [Lifer — app design](https://claude.ai/artifact/S78eYoUqbmeGBzEdpozxn4). The canvas holds the five core screens as a clickable prototype (press Play) and a design-system board. Counts and sightings in it are sample data. Species totals, names and search results are live iNaturalist data from 9 Dec 2026, and photos are CC BY / CC0 with credits on the board.

## Principles

1. **Credit every photo.** Show only openly licensed images, always with author and licence.
2. **Science-correct.** Label the rank at every level, and show renames and synonyms instead of hiding them.
3. **Colour is a hint.** Every coloured mark also has a label or icon, and all text meets WCAG AA.
4. **Offline is normal.** Saving never waits for a signal, and sync state is stated calmly.
5. **Thumb-sized.** Touch targets are 44 pt or larger, with one primary action per screen.

## Navigation

- **Tab bar:** Life list · Tree · **＋ Add** (centre button) · Nearby · Profile. Nearby arrives with local packs in milestone 2 and stays hidden until then.
- **Pushed screens:** species page, tree levels, sighting detail and edit, taxonomy updates, settings pages.
- **Modal flow:** Add sighting = find the species → log the details.
- **Deep links:** `lifer://taxon/{id}` and `lifer://sighting/{id}`.

## Screens in v1

| Screen | Purpose | In mockups |
|---|---|---|
| Life list (home) | Total, lifers this year, kingdom bar, top groups, recent sightings | Yes |
| Tree browser | Walk the hierarchy with "seen / total" and a progress bar at every level; sort by most seen, A–Z or largest; show or hide unseen groups | Yes |
| Species page | Credited hero photo, names and authority, status chips, your sightings, classification with your count at each level, Wikipedia summary, cross-reference IDs | Yes |
| Add 1 · find the species | Search with group filters; "Near you" first; former names searchable; "Save as unidentified" | Yes |
| Add 2 · log the sighting | Lifer banner; when, where, how many; how you detected it (seen / heard only / signs / other); notes; your photos; save works offline | Yes (the mockup still shows an older "photo" option) |
| Full life list | Filter by group, year and evidence; sort by recent, A–Z or taxonomic; list or photo-grid view | Grid tile on design board |
| Sighting detail and edit | Edit everything; delete with undo | To design |
| Taxonomy updates | Swap notices; split chooser with candidate photos | To design |
| Settings | Region and names, what counts, export and import, cache size, sources and credits, about | To design |
| First run | Choose region (for names and ranking); explain location use (only when logging) | To design |

## Interaction details

- **The lifer moment:** an amber banner on the save screen ("New lifer — this will be species #249"), a light haptic, and a LIFER badge in lists. It is celebratory but calm, and respects reduced motion.
- **Names:** the common name comes first, with the scientific name always visible beneath it. A setting puts scientific names first. **Italicise genus and below only**; family and higher ranks stay upright.
- **Unidentified sightings** appear with a "Needs ID" marker and a shortcut to identify them.
- **Offline:** search shows "Showing saved species only" and offers save-as-unidentified. Nothing else changes.
- **Totals** show "seen of total" against the reference taxonomy. Percentages appear only where they are meaningful.
- **Ranks:** the species page lists the main ranks from kingdom to species, with intermediate ranks (subphylum, superfamily…) behind "Show all levels".

## Design tokens

### Colour roles

| Role | Light | Dark | Use | Contrast (light / dark) |
|---|---|---|---|---|
| Ground | `#F2F5F1` | `#0E1814` | App background | n/a |
| Surface | `#FFFFFF` | `#16231E` | Cards, sheets, tab bar | n/a |
| Ink | `#13241D` | `#E6EEE9` | Primary text | 16.2 / 13.7 on surface |
| Ink 2 | `#4A5C54` | `#B4C3BB` | Secondary text, scientific names | 7.1 / 8.9 |
| Ink 3 | `#5F6F68` | `#93A39B` | Captions, metadata | 4.8 on ground / 6.2 |
| Line | `#D9E2DC` | `#2A3832` | Dividers, borders | decorative |
| Lifer green | `#17643F` | `#7FD1A3` | Actions, selection | 7.2 / 8.9 |
| On green | `#FFFFFF` | `#0E1814` | Text on green buttons | 7.2 / 10.0 |
| Green soft | `#E2F0E6` | `#1D3A2B` | Selected chips, "you are here" | green text 6.1 / 6.8 |
| Amber | `#8A4300` | `#F2B36B` | Lifer moments only | 6.1 / 7.5 on amber soft |
| Amber soft | `#FBE9D4` | `#3A2A17` | Lifer badges and banners | n/a |

### Kingdom colours (always paired with a label or icon)

| Kingdom | Light | Dark |
|---|---|---|
| Animals | `#2D5F99` | `#7FA9DD` |
| Plants | `#2F7A43` | `#7CC48E` |
| Fungi | `#9A5418` | `#D9A06A` |
| Chromista | `#7A4FA8` | `#B597DB` |
| Protozoa | `#A8396A` | `#E58BB3` |
| Bacteria | `#56636B` | `#A3B0B8` |
| Archaea | `#7A6A12` | `#CDBB5E` |

Every one is at least 5.3:1 on its surface in light mode and 6.5:1 in dark mode.

### Type (Inter Tight for headings and numbers, Inter for everything else)

| Style | Font | Size / line height | Example |
|---|---|---|---|
| Display | Inter Tight 800, −3% tracking | 52/52 | 248 |
| Title | Inter Tight 700, −2% | 28/32 | Your life list |
| Section | Inter Tight 700 | 18/24 | Recent sightings |
| Body | Inter 400 | 16/24 | Everything you've seen… |
| Label | Inter 600 | 15/20 | Eurasian Blackbird |
| Scientific | Inter 400 italic (genus and below) | 13/18 | *Turdus merula* |
| Caption | Inter 400 | 12/16 | Today · Garden |
| Overline | Inter 700, +5% | 11/16 | KINGDOM |

All sizes scale with the system text size, up to 200%.

### Spacing, shape and depth

- **Spacing:** a 4-point scale of 4, 8, 12, 16, 20, 24, 32 and 56. Screen margins are 20, and minimum touch targets 44.
- **Radii:** 10 for small chips, 12 for thumbnails and inputs, 14 for tiles, 18 for cards, 24 for sheets, and fully rounded pills and buttons.
- **Depth:** flat. Surfaces are separated by tone (ground against surface), not shadows.
- **Icons:** rounded strokes, about 2 px at 24 px. UI icons come from Material Symbols. A custom set of taxon-group icons is drafted on the board and will be refined into SVG assets.
- **Photos:** square thumbnails with 12 px radius, cropped and never stretched. The hero is 280 px tall with a credit pill. While loading, or when no open photo exists, show a tinted tile with the group icon.

## Accessibility checklist

- AA contrast for all text (ratios above).
- Text at 200% still works: rows grow and names wrap, and scientific names are never truncated.
- Screen readers read each row as one item, e.g. "Eurasian Blackbird, *Turdus merula*, seen today in Garden, lifer". Photos read "Photo of Eurasian Blackbird by Luiz Lapa, CC BY".
- Touch targets are 44 pt or larger, and every icon-only button has a label.
- Reduced motion is respected, and dark mode is supported.

## Localisation

British English first. All UI strings live in ARB files (Flutter `gen-l10n`), and dates use `intl`. Species names come from iNaturalist by locale and region. Units (km or miles) follow the system setting, overridable in Settings.
