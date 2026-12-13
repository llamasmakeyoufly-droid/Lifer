# Lifer design system

Lifer is a personal record of the tree of life. The interface gives space to species names, photographs and taxonomic relationships. Its character comes from those records, the humanist type, and the connected tree.

## Direction

- Headers and content share a quiet, nearly white surface. Dark mode uses charcoal green with the same hierarchy.
- One restrained green identifies actions, links and selection. Group colours are muted annotations in icons and nodes, always accompanied by names.
- Records sit directly on the page. Spacing and occasional hairlines organise sections.
- Fine, continuous branches connect small taxonomic nodes. Filled nodes and a soft tonal wash distinguish a new branch. The accompanying text explains what is new.
- Fira Sans remains the main face. Medium-weight titles give names prominence without making every heading loud. Scientific names retain their italic convention.
- Rounded controls and photographs soften the interface. Text remains high contrast and touch targets remain at least 48 dp.

This supersedes the orange map-cover palette, saturated side tabs, dashed paths and yellow outlined highlights. The earlier cream-and-serif concept is also superseded.

## Colour roles

`LiferColors` in `lib/app/theme/colors.dart` supplies every role through `context.colors`.

| Role | Light | Dark | Use |
|---|---|---|---|
| `sheet` | `#F8F9F6` | `#19201D` | Page and header |
| `sheet2` | `#EDF0EA` | `#242D27` | Photo placeholders and recessed surfaces |
| `sheet3` | `#E1E6DD` | `#303C33` | Pressed and disabled surfaces |
| `ink` | `#28352E` | `#E4EAE3` | Names and headings |
| `ink2` | `#4B5850` | `#C3CEC2` | Running text |
| `muted` | `#626E65` | `#A2AFA3` | Metadata and credits |
| `rule` | `#DCE2D9` | `#354238` | Decorative separators |
| `rule2` | `#7B877D` | `#7B8B7E` | Control boundaries |
| `action`, `link` | `#3D624E` | `#B0CBB5` | Actions, links, focus and filled new nodes |
| `onAction` | `#FFFFFF` | `#19201D` | Text on the primary action |
| `linkSoft` | `#E3EBE1` | `#344A3B` | Selected chips and segments |
| `path` | `#6A806F` | `#8CA590` | Branches and node rings |
| `access` | `#E8EEE4` | `#2C3C30` | New branches and lifer annotations |
| `error` | `#AC453C` | `#F0A69C` | Errors |

Group fills and lines live in ordered arrays matching `LifeGroup.values`. They use muted slate, moss, earth and grey-violet tones. Each group page uses the neutral header. Colour is supplementary to its label and glyph.

## Typography

Both fonts are bundled for offline use under the SIL Open Font License. Fira Sans sets names, controls and body text. Fira Sans Condensed is reserved for taxonomic route and tree labels, where complete names must fit in a small space.

| Style | Weight | Size / line height |
|---|---|---|
| Wordmark | 600 | 24 / 32 |
| Main page title | 500 | 28 / 36 |
| Featured species name | 500 | 24 / 32 |
| Screen header | 500 | 22 / 28 |
| Section heading | 500 | 18 / 24 |
| Row name | 500 | 16 / 22 |
| Body | 400 | 16 / 24, 14 / 20, 13 / 18 |
| Scientific name | 400 italic | 16 / 22 |
| Button | 500 | 15 / 20 |
| Label | 500 | 14 / 18, 12 / 16 |
| Route label | 500 condensed | 13 / 16 |
| Row count | 500 tabular | 16 / 20 |

All sizes follow the system text scale. Only genus and lower ranks are italicised. The user's scientific-name preference applies throughout.

## Layout and components

### Home

On Android, a swift sits beside the wordmark. The date shares the header with search and wraps underneath on small screens. On a first visit, the riverbank illustration introduces a prompt to log a sighting. Four named shortcuts open Birds, Plants, Fungi and Insects in the tree. They show no invented totals.

After the first entry, a 16:9 image opens the latest sighting. A cached or newly loaded species photo carries its full credit. Until it loads, if it fails, or when there is no photo, the illustration fills the same space without a photo credit. The names, observation and tappable route sit below it. For lists with more than one group, a thin strip shows each group’s share of the species total in the same order as the named links.

The iOS layout retains the small tree on first visit and the 48 dp group glyph for an entry with no photograph. The illustrations are bundled only on Android.

A hairline separates the life-list summary. The species count, new species this year and identification link share one line when space allows. The next milestone follows in a sentence. A horizontally scrollable row of links opens the corresponding groups in the tree. Each link shows a glyph, name and count at the chosen text size.

Earlier sightings form a vertical list. Each row has a thumbnail, a name, a date at the recorded precision and a place when available.

### Tree and routes

The Android Tree and Profile headers share Home’s swift and type. The woodland and coast illustrations are shallow 3:1 panoramas so that the first branches and settings stay in view. Both scroll away with their page. Deeper branches use the group name and route instead of another panorama.

Branches are solid, 1.5 dp lines. Nodes have a 4 dp radius and a 1.5 dp ring. New nodes are filled with the action ink. A pale, unbordered wash connects a new branch. Names and explanatory text carry the meaning.

Routes lay names alternately above and below the line. When names cannot fit at the current width or text size, they stack vertically. Every waypoint retains its label, rank, new-branch semantics and navigation action. Tree rows align to a 4 dp vertical rhythm.

### Controls and navigation

- Home, Tree, Lists and Profile share a 72 dp bottom navigation bar. The selected tab has a filled icon and a heavier label in the action colour. From 600 dp the destinations move to a scrollable side rail.
- Log sighting sits alongside the tabs on every screen in the shell. Each tab keeps about 64 dp beside it, so on phones it is a plus icon with a tooltip, as it is with enlarged text and in the rail. Wider bars show the extended button. The action has its own space outside the scroll view.
- Android uses rounded chips and buttons, 16 dp field corners and a tinted circle for each missing thumbnail. The other platforms retain 12 dp corners. Dialogs and sheets use 20 dp.
- Selected chips have a pale tonal fill and an action-coloured stroke. The active Android segment uses the action colour and its matching text ink. Field and outlined-button boundaries remain distinct, with a 2 dp focus border.
- Lifer and identification labels use small unbordered tonal backgrounds.
- Species, sighting and settings rows sit on the page with optional separators. Recessed `Well` surfaces are reserved for related facts or controls.

### Lists and checklists

A checklist is every species recorded in a place, from research-grade iNaturalist records, ready to tick off. The Lists tab explains this in a sentence and opens with a tonal New checklist row. Each checklist row has the group glyph, the name, the place and "2 of 35 seen here" over a thin progress bar in the `path` colour. The tab has no panorama yet.

- **New checklist.** One page with two choices. Where searches iNaturalist's places by name or finds the places around you. What offers groups as chips, under Animals, Plants and Fungi. The bar at the bottom says how many species the choice would give, such as "**35 species** recorded in Norfolk", above Make checklist. A long list carries on downloading if you leave the screen.
- **The checklist.** The title takes up to four lines and the place sits below it. A floating header holds "2 of 35 seen here", the progress bar and "2 on your life list · 0 in season in December". Below are search, filter chips (All, To find, Seen here, Lifers, In season) with counts, and a summary row with the sort menu (Most recorded, A to Z, By family). The More menu holds Date new ticks, Hide introduced species, Update from iNaturalist and Delete.
- **Rows.** Each row has a thumbnail, the name in the user's name order and the number of records. The tick box on the right is labelled "Seen [name] here" for screen readers. Ticking logs a sighting at the checklist's place, dated today or as chosen under Date new ticks, and a snackbar names any new lifer. Sightings with a GPS fix inside the place's boundary tick themselves. Unticking deletes the sightings ticked off in the place, with Undo, and keeps those with a GPS fix.
- **In season** means at least a quarter as large a share of the species' records falls in the current month as of the whole list's records. Comparing with the whole list allows for how many people go out recording in each month. It is a hint for what to look for now, not a claim about the species.
- Photos on checklists are openly licensed only, with a credit on the species page. Rows without one use the group glyph.

### Species page: a place and the world

Below Your sightings, a section describes the species in one place. Opened from a checklist it is the checklist's place, otherwise the user's region. Its title reads "In Norfolk" or "In the United Kingdom", and "Through the year" when the region is worldwide.

- A sentence gives the research-grade records there. Origin and status rows follow when a checklist knows them, such as "Vulnerable in Europe, IUCN".
- A twelve-column chart shows the records in each month, January first. Columns are at most 16 dp wide in the `path` colour, with 4 dp rounded tops on a hairline `rule` baseline. Only the highest column carries its number. The current month's letter is bold `ink`; the others are muted. Each column has a tooltip on tap and a screen-reader label such as "September, 272 records".
- A sentence under the chart says the same in words: "Recorded from June to November, most often in September." The quietest stretch of months, each with under 1% of the records, bounds the season. Under 20 records, it says how few.
- Offline, the section keeps what the checklist stored and leaves out the chart.

"Where it's recorded" follows: a world map of GBIF records for the species' Catalogue of Life ID, from 75° north to 60° south, in a 12 dp rounded frame. Green hexagons are darker where there are more records. GBIF's light or dark base map matches the appearance. The map has a screen-reader label, the number of records and the credit "Records from GBIF.org. Map © OpenMapTiles © OpenStreetMap contributors."

### Spacing and width

The spacing scale is 4, 8, 12, 16, 20, 24 and 40 dp. Screen margins are 16 dp. Content columns stop at 600 dp on wider screens. Full-width media can extend beyond that measure.

### Photographs

Crop without stretching, preserve the source credit and licence, and allow credits to wrap. Photo links and credit links keep their separate purposes. On Android, a sighting or species opens with the same inset 16:9 image and riverbank fallback as Home. Controls stay above the photograph and credits wrap beneath it. Swiping the species gallery changes the caption along with its image. Rows use the group glyph when a thumbnail is missing. Photos never block offline logging.

### Android artwork and test photograph

- [Riverbank](assets/illustrations/riverbank.webp) is an original illustration generated with OpenAI image generation for this screen, encoded as WebP. It is decorative and carries no information about the species or place.
- [Woodland](assets/illustrations/woodland.webp) and [Coast](assets/illustrations/coast.webp) are original illustrations generated with OpenAI image generation in the same limited palette and linocut style. The woodland shows a sunlit oak and bluebells. The coast shows dunes and a curving beach. Both are encoded as WebP and excluded from accessibility labels.
- Android’s adaptive icon, legacy launcher images and launch screen use the same swift silhouette as the header. The foreground vector in `android/app/src/main/res/drawable/lifer_swift.xml` follows the path in `SwiftMark`.
- The [Blackbird test image](test/fixtures/inat/356885346.jpg) is [Melro-preto, macho, Common Blackbird, male](https://www.flickr.com/photos/181980422@N05/52790386033/) © Luiz Lapa, [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/). The [iNaturalist image](https://inaturalist-open-data.s3.amazonaws.com/photos/356885346/medium.jpg) matches the recorded taxon response. The test uses the medium JPEG and the screen crops it to 16:9. It is excluded from the app bundle.

<details>
<summary>Riverbank art direction and generation prompt</summary>

An original panoramic landscape illustration for the Android home screen of a British naturalist’s species journal. Make only the artwork, edge-to-edge, wide horizontal 16:9. A tranquil English river on a fresh May morning. A sinuous ribbon of pale blue-green reflected sky leads from the open near foreground, meanders through lush reed beds and recedes towards an off-centre bend. Airy alder trees with delicately cut foliage on one bank and low fields in soft blue haze beyond. Near foreground at left has very distinctive, sharply observed botanical silhouettes of grasses, cow parsley umbels and a few dusty mauve flower heads. Three small, elegant dark swifts catch the air with differently angled sickle wings well inside the clear sky near the central third. A pale butter-yellow sun in the sky with fine horizontal cloud streaks. A British mid-century limited-colour linocut landscape print for a handsome nature book, exquisite hand-carved marks, varied expressive strokes in foliage, tiny flecks of unprinted paper, subtle ink grain and intentional negative space in the water and sky. Beautifully composed asymmetry, distinct near, middle and distant planes. Deep blue-green pine ink, glaucous sage, warm chartreuse, duck-egg blue, soft straw, a few tiny mauve accents. Luminous yet restrained, mature and graphic, legible even on a phone. Keep the centre open with a glowing river. Entire scene full bleed without a border. No lettering, no UI, no type, no logos, no people or buildings, no large animals, no mountains, no tropical foliage, no digital gradients, no 3D, no cartoon and no mockup.

</details>

## Accessibility and motion

Maintain AA text contrast in both appearances and distinguish interactive boundaries and meaningful marks. Softening decorative surfaces must not make text faint. Group labels and filled nodes supplement colour.

Touch targets are at least 48 dp. Controls carry screen-reader labels and tap actions. Test route labels at 130% and 200% text size. Check Home with enlarged text, phone safe areas and landscape layouts. The inline identification link extends its touch target into the non-interactive milestone sentence below it.

Small changes take 100 ms, selections 200 ms and photo transitions 300 ms. `Motion.of` removes duration when reduced motion is requested. Android keeps predictive back. iOS keeps native page transitions and edge-swipe back.

## Validation

Run `dart format lib test tool`, `dart analyze --fatal-infos`, and `flutter test`. Intentional visual changes require regenerating and inspecting `test/goldens/screens/` with `flutter test --update-goldens --tags golden`, then running the suite against those baselines. Accessibility and feature tests cover contrast, tap targets, labels, navigation, route text scaling, Home resizing and offline flows. Check platform safe areas on device before release.
