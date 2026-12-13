# 6 · Design

**The spec:** [`DESIGN.md`](../DESIGN.md) at the root of the repository sets out the design system in full: its tokens, components and rules, written from the built app. [`PRODUCT.md`](../PRODUCT.md) says who Lifer is for and what it must never look like. This chapter is the overview: the direction, the navigation, the screens and how they behave.

**Mockups:** [Lifer — app design](https://claude.ai/artifact/S78eYoUqbmeGBzEdpozxn4) holds the five core screens as a clickable prototype (press Play) and a design-system board. It shows the earlier field-register look: its flows still hold, but not its colours or type. The screenshots in `test/goldens/screens/` show the app as it is now.

## Direction: a quiet personal record

Lifer gives space to species names, photographs and the relationships in the tree. Headers share the page's nearly white surface, with charcoal green in dark mode. One restrained green marks actions and selection. Group colours are small, muted annotations, always named.

Fira Sans remains the main face, with medium-weight headings and italic scientific names. Fine continuous branches join small nodes. A pale, unbordered wash marks new branches. Controls and photographs have softer corners. Rows sit directly on the page, separated by space and occasional rules.

On Home, the latest sighting takes the full column. The list summary includes a sentence about the next milestone and a row of named groups with counts. Earlier sightings show their dates and places. On Android the species photo leads Home and a bundled riverbank illustration fills its place when unavailable. The first visit pairs the same illustration with the logging prompt and four ways into the tree.

### Android Home references

The [JetNews home screen](https://github.com/android/compose-samples/blob/main/JetNews/app/src/main/java/com/example/jetnews/ui/home/HomeScreens.kt) places one featured item before shorter entries. Lifer uses that order for the latest sighting and earlier records. [BirdEcho](https://github.com/arunrajiah/birdecho) pairs species images with common and scientific names. [My eBird](https://support.ebird.org/en/support/solutions/articles/48000794682-my-ebird) connects totals to the underlying records. The [Seek user guide](https://static.inaturalist.org/wiki_page_attachments/SeekUserGuide2020.pdf#page=18) shows how browsing by group can help someone get started. Lifer’s shortcuts open the existing tree without requesting a location.

## Principles

1. **Credit every photo.** Show openly licensed images with author and licence.
2. **Keep the science clear.** Label ranks and show renames and synonyms.
3. **Give colour a second cue.** Every coloured mark also has a label or icon. Text must meet AA contrast.
4. **Expect to be offline.** Saving never waits for a signal.
5. **Design for one hand.** Keep touch targets at least 48 dp and give the main action a predictable place.

## Navigation

- **Home, Tree, Lists and Profile** share a bottom navigation bar. At 600 dp and wider the same tabs move to a side rail.
- **Log sighting** sits alongside the tabs, outside the scrolling content. A plus icon with a tooltip replaces the extended button on phones, at larger text sizes and in the rail.
- **Opening a record** pushes a new page. These pages include species, tree levels, checklists, the full life list, sighting detail and edit, taxonomy updates and settings.
- **Logging** opens a modal flow to find the species and record the details.
- **Wide screens** centre the content in one column up to 600 dp across. Full-width photos may run to the edges.
- **Deep links** use the routes `/taxon/{id}`, `/taxon/{id}?place={iNaturalist place ID}`, `/lists/{id}` and `/sighting/{id}` internally. The `lifer://` scheme still needs registration with iOS and Android.

## Screens

| Screen | Purpose | In mockups | Built |
|---|---|---|---|
| Home | The wordmark, search and date. A notice for taxonomy changes that need a choice. The latest sighting and its route, followed by the life-list summary, identification link, next milestone and group links. Earlier sightings appear in dated rows | Yes, as the earlier life list home | Yes |
| Tree · Your tree | A branching view from Life down to every species seen. A filled node and a soft wash mark the new branch. Counts and folding controls sit beside their groups. Tap a group to open it in All life | No, designed in the app | Yes |
| Tree · All life | A neutral header gives each group’s name, rank, other name and species count. Its route runs from the kingdom. Sort members by most seen, A–Z or largest, and show or hide unseen groups | Yes | Yes |
| Species page | Full-width photo with its credit, names and authority, whether you have seen it ("2 sightings, 1 heard only"; "First seen 14 Mar, last heard 20 May, always at Garden."), your latest note, your sightings, the species in a place ("In Norfolk": its records there, origin and status, and a chart of its records by month with "Recorded from June to November, most often in September."), a world map of its records from GBIF, its route through the tree and your count at each level (never fewer at a rank than at the rank beneath it), Wikipedia summary, cross-reference IDs | Yes | Yes. The place and the map came in milestone 2 |
| Lists | Your checklists, each with its place and "2 of 35 seen here" over a progress bar, and a way to make a new one. Explains checklists until you have one | No, designed in the app | Yes, in milestone 2 |
| New checklist | Where: a place by name or around you. What: a group, under Animals, Plants and Fungi. The bar counts the species the choice would give ("**35 species** recorded in Norfolk") above Make checklist | No, designed in the app | Yes, in milestone 2 |
| Checklist | Every species of the group recorded in the place, commonest first, each with a photo, records and a tick box. "2 of 35 seen here"; filters for all, to find, seen here, lifers and in season; search; sort by most recorded, A–Z or family. Ticking logs a sighting there; unticking offers undo. Date new ticks, hide introduced species, update and delete | No, designed in the app | Yes, in milestone 2 |
| Add 1 · find the species | Search with group filters; "Near you" first; former names searchable; "Save as unidentified" | Yes | Yes. Species recorded in your checklists' places rank first; a "Near you" section from your position is still to come |
| Add 2 · log the sighting | Lifer line; when, where, how many; how you detected it (seen / heard only / signs / other); wild or not; notes; your photos; save works offline | Yes (the mockup still shows an older "photo" option) | Yes, except your own photos |
| Full life list | Filter by group, year and evidence; sort by recent, A–Z or taxonomic; list or photo-grid view | Grid tile on design board | Partly: filter by group or name; sort by newest or oldest lifer, A–Z or most seen; list or grid. Year and evidence filters and taxonomic order are still to come |
| Sighting detail and edit | An available photo across the top, with "No. N on your list" on a lifer; the names; the sighting told as a sentence ("Two birds heard at Garden this morning."); its route through the tree, with the ground it broke softly highlighted, or which sighting of the species it was; your note as a quotation; then the exact time, the place to the metre and the name as recorded. Edit everything; delete with undo | No, designed in the app | Yes |
| Taxonomy updates | Swap notices; split chooser with candidate photos | No, designed in the app | Yes. A split doesn't yet suggest the species recorded nearest each sighting |
| Settings | Region and names, what counts, export and import, cache size, sources and credits, about | No, designed in the app | Yes, as the Profile tab, without cache size |
| First run | Choose region (for names and ranking); explain location use (only when logging) | To design | Not yet. The region starts as the UK and is changed in Profile, and location is asked for only when you tap "Use my location" |

## Interaction details

- **The lifer moment:**
  - The save screen says the sighting is new ("New lifer: species #249 on your list"), and a "Lifer!" message follows once it is saved.
  - On the sighting page and Home, a lifer carries "No. 249 on your list" on a soft tonal background.
  - In lists a lifer carries a small tonal "Lifer" annotation.
  - A soft tint along the route marks the new branch.
- **Sightings read as sentences:** the sighting page and Home tell a sighting the way a notebook would: how many (left out when it is one, the form's starting count), of what, how you knew, where and when. Recent times read as "this morning" or "last night", older ones as "on Monday afternoon, 7 December". A date recorded only to the month or year says no more than that.
- **Names:**
  - The common name comes first, in medium weight, with the scientific name always visible beneath it in italic. A setting puts scientific names first.
  - **Italicise genus and below only**; family and higher ranks stay upright.
  - Above species, the rank comes first: "Genus *Turdus*".
- **Seen species** carry a tick, as on a checklist.
- **Unidentified sightings** are marked "To identify", with a shortcut to identify them.
- **Offline:** search says it can't reach iNaturalist, shows the species saved on the phone, and still offers save-as-unidentified. Nothing else changes.
- **Totals** show "seen of total" against the reference taxonomy. Percentages appear only where they are meaningful.
- **Ranks:** the species page lists the main ranks from kingdom to species, with intermediate ranks (subphylum, superfamily…) behind "Show all levels".
- **Links** are green text set flush with the column, not buttons. Rows that open a deeper level (a group in the tree, a settings page) end in a chevron; rows of records (sightings, species) do not.

## Design tokens and accessibility

[`DESIGN.md`](../DESIGN.md) is the single reference for current colours, typography, spacing, shape and motion. The implementation lives in `lib/app/theme/`.

Text must meet AA contrast in both appearances. Control boundaries and meaningful marks remain distinct. Touch targets are at least 48 dp, and every control has a label and an accessible action. Route labels reflow vertically when they cannot fit. Group links scroll at the chosen text scale. The inline identification link keeps a full-height target by extending into the non-interactive space below it.

The test suite covers tap targets, contrast, labels, route text scaling, and Home at narrow and wide sizes with enlarged text. Check phone safe areas on device before release. Screenshot baselines in `test/goldens/screens/` are updated and visually reviewed for intentional design changes. Both appearances respect reduced motion and follow the same hierarchy.

## Localisation

British English first. UI strings belong in ARB files (Flutter `gen-l10n`), and dates use `intl`. So far only the app shell's strings are there: milestone 1's screen text is still written inline in Dart, and moves to ARB files before a second language is added. Species names come from iNaturalist by locale and region. Units (km or miles) follow the system setting, overridable in Settings.
