---
version: 1
slug: "lib-features-home-home-screen-dart"
primary_target: "lib/features/home/home_screen.dart"
related_targets: ["lib/features/tree","lib/features/sighting","lib/features/species","lib/features/add_sighting","lib/features/life_list","lib/features/settings","lib/app"]
---

Scope: the whole Lifer app, Android and iOS (Flutter, Material 3 structure), first surface Home. Visitor mode: Operate.

Audience and job: all-round naturalists logging a sighting outdoors in seconds, and looking back over the list and their own tree at home. Constraints in PRODUCT.md.

## Current direction

Use `DESIGN.md` and the Flutter renders in `test/goldens/screens/` for the current layout. The latest sighting and its route lead Home. Group links sit under the life-list summary and Log sighting sits within navigation. Neutral surfaces, restrained green actions and finer tree branches keep names and photographs prominent.

## Previous direction contract (historical reference)

THESIS: Lifer is the naturalist's own Ordnance Survey sheet for the tree of life: a white map sheet under an Explorer-orange cover band, each species' lineage walked as a waymarked footpath, and the groups you have seen standing as tabs down the sheet's edge. It refuses the category default (green photo cards, progress rings, badges) and the rejected cream-and-serif field journal.

OWN-WORLD: Explorer orange #F28A1E cover band and Log sighting button; pure white sheet; ink #1C1B19; grid blue #1F64B4 for links and selection; path green #2F8F3A route lines; access-land yellow #FFF0A6 with an orange edge for first-time ground; group tab colours mixed from map inks. Fira Sans, Fira Sans Condensed for map labels, scientific names in italic. One 4 dp unit, 4 dp corners, no cards: hierarchy by type size alone. Every record states its own status in place. Marks mean numbers. Material 3 navigation bar and one extended FAB.

STORY: In one look the naturalist reads their latest sighting and its route through the tree (and any new ground it broke), their total, the distance to the next milestone, and the shape of their list across groups on the tab rail. They log a sighting in one tap, and walk into the tree from any tab or waypoint.

FIRST VIEWPORT: Home at 393 x 852: orange cover band (Lifer, search, the date); white sheet with the latest sighting's photo near 16:9, an access-yellow "No. N on your list" label on lifers and the photo credit; common name in bold at 26 sp, scientific name in italic, one story line; the waymarked route from kingdom to species, labels alternating above and below, new ground washed yellow; "Your life list" with the count, the milestone sentence and an OS-style scale bar. A tab rail runs down the right edge, one tab per group seen, height proportional to species, the latest sighting's group extended. The extended FAB sits bottom right above the Home, Tree, Profile navigation bar.

FORM: Explorer, an Ordnance Survey Explorer map, no. 4 of 7 on the grounded list, assigned by the roll; user-pinned amendment: the fore-edge tab rail of challenger rw-manual-acetate-tab-board, translated into map inks, where an opened group's tab colour becomes that sheet's cover band. seed:77b99cc19696d756. Signature interaction: tap a waypoint or a tab to open that branch in the tree. Motion: 200 ms standard ease-out shared-axis and fade-through; a crossfade or cut when animations are off.

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance

Raised from the declined challengers: hierarchy by type size alone (variable-font specimen); every record shows its state in place (jet-age ticket wallet); one 4 dp unit, whole multiples (Emigre bitmap specimen); every mark a measured quantity (Labanotation score).

Resolved in the build: tablets and phones on their side (600 dp and wider) take a Material navigation rail in place of the bar, and every screen holds its content to one centred 600 dp column while cover bands and photos run to the edges.

Unresolved: the drawn conventional sign for each group.
