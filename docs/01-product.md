# 1 · Product brief

## Vision

Lifer is a personal life list for all of life. When you see a species (a bird in the garden, a fungus in the woods, a beetle on a wall) you log it in seconds, even with no signal. Lifer files it in the right place in the tree of life using current, authoritative taxonomy. It shows you a credited photo and a short description, and lets you explore how much of each branch of life you have seen.

## Who it is for

- Naturalists who record across many groups, not just one. Most listing apps are for birds only.
- People learning taxonomy who want to see where each species sits.
- Casual nature lovers who want a simple record of what they have seen.

## Core concepts

| Term | Meaning in Lifer |
|---|---|
| **Taxon** | Any named group in the tree of life, at any rank: kingdom, family, species, subspecies, complex… |
| **Rank** | The level of a taxon. Lifer supports every rank its source uses (e.g. *complex*, *section*, *subspecies*), not only the seven classic ones. |
| **Sighting** | One record by you: what, when, where, how many, how you detected it (seen / heard only / signs / other), notes and your photos. |
| **Life list** | Every distinct species with at least one counting sighting. Subspecies roll up to their species. |
| **Lifer** | Your first sighting of a species. |
| **Reference taxonomy** | The single classification Lifer uses to build its tree. Lifer uses iNaturalist's (see [data sources](04-data-sources.md)). |
| **Cross-reference** | The same taxon's ID in other databases (Catalogue of Life, GBIF, Wikidata, Open Tree of Life). |
| **Checklist** | Every species of one group recorded in a place, such as the dragonflies of Norfolk, downloaded from research-grade iNaturalist records. You tick species off as you see them, and each tick is a sighting. Checklists also make their species searchable offline and rank them first in search. |
| **Taxonomy change** | A rename, split, merge or reclassification in the reference taxonomy that affects your records. |

## What counts towards the life list

- A sighting counts when it is identified to species rank or below, is of a wild organism, and has not been deleted.
- A sighting identified only to a higher rank ("wren sp.", or a genus) is kept and shown, but adds no lifer until it is identified.
- Captive and cultivated sightings are kept but excluded by default (a setting).
- You choose how you detected each sighting: **seen**, **heard only**, **signs** (tracks, feathers, droppings, nests…) or **other**. Every method counts by default and is shown on the sighting; Settings can leave heard-only sightings out of your totals.
- Hybrids are kept but not counted as separate species by default (a setting).

## Version 1: the species catalogue

1. **Find any taxon.** Fast search by common or scientific name, with names in your language and region, and species recorded near you ranked first.
2. **Log a sighting** in a few taps. It works offline, and you can save an unidentified sighting and resolve it later.
3. **Home:** your latest sighting told as a sentence, your total, lifers this year, a breakdown by kingdom, the next milestone, and earlier sightings; the full life list is one tap away.
4. **Tree:** by default, your own tree: the species you have seen, joined through kingdom, class, order and family like a cladogram. A switch turns it into a browser of all life, from Life → kingdom → … → species, with "seen / total" at every level.
5. **Species page:** credited photo, names, classification with your count at each level, Wikipedia summary, your sightings and cross-reference IDs.
6. **Taxonomy refresh** keeps your list current. Renames are applied automatically; splits come to you to review.
7. **Your data is yours:** export to CSV and JSON at any time.

## Milestone 2: checklists

8. **Checklists** in the Lists tab: choose a place, by name or around you, and a group such as birds, dragonflies or orchids. Lifer downloads every species recorded there, commonest first, with photos, records, origin and conservation status. Filters show what you still have to find, what you have seen there, possible lifers and what is in season now. Ticking a species off logs a sighting in that place.
9. **A species in its place:** the species page says how often it is recorded in the checklist's place or your region, in which months, and shows a world map of its records from GBIF.

## Later (see the [roadmap](07-roadmap.md))

Later milestones add:
- "Nearby": species recorded near you that you have not seen yet, built on checklists;
- statistics, year lists and place lists;
- maps;
- a phylogenetic "your tree of life" view;
- backup and sync across devices;
- imports from iNaturalist and eBird;
- identification from photos.

## Quality bar

- **Offline-first.** Logging sightings and browsing your list never need a connection.
- **Fast.** Local search results appear within about 100 ms. Screens render from the local database first.
- **Private.** No account is needed. Your location stays on your phone, except when you ask for the places around you to make a checklist: then a position rounded to about a kilometre goes to iNaturalist. There are no third-party analytics by default.
- **Accessible.** WCAG 2.2 AA contrast, screen-reader labels, text scaling to 200%, and touch targets of 44 pt or more.
- **A good API citizen.** The app identifies itself, respects rate limits and caches aggressively.
- **Correct attribution.** Every photo and text excerpt shows its author or source and its licence.
- **British English first**, translatable from day one.
