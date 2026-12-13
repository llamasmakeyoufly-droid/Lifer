# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Users

All-round naturalists: people who record across many groups (birds, plants, insects, fungi and more) and keep a serious life list. They use Lifer in two scenes about equally:

- outdoors, logging a sighting just after it happens, often one-handed, in daylight and sometimes without signal;
- at home, looking back over the list and the tree.

People learning taxonomy and casual nature lovers are secondary audiences named in the product docs (`docs/01-product.md`).

## Product Purpose

Lifer is a personal life list for all of life. You log a species in seconds, even offline. Lifer files it in its place in the tree of life using current, authoritative taxonomy (iNaturalist's), shows a credited photo and a short description, and lets you explore how much of each branch of life you have seen.

Success is a naturalist trusting Lifer as their one list, and opening it to watch their tree grow.

## Positioning

Your sightings as a tree. Lifer draws everything you have seen as your own tree of life, from kingdoms down to species, joined through class, order and family. Listing apps keep flat lists for one group at a time (eBird for birds); iNaturalist and Seek are built around observations and identification, not around a personal tree.

## Operating Context

- **Logging:** find the species by common or scientific name, then when, where, how many, how it was detected (seen, heard only, signs, other), notes. Saving never waits for a signal. An unidentified sighting ("wren sp.") can be saved and identified later.
- **Looking back:** Home (the latest sighting, totals, the next milestone), the full life list, Your tree, All life (seen / total at every level), species pages and sighting pages.
- **Taxonomy changes:** renames apply automatically; splits come to the user to review.
- **Your data:** CSV and JSON export, and JSON backup and restore, from Profile.

## Capabilities and Constraints

- One Flutter codebase for Android and iOS. Material 3 underpins the controls; on iPhone the same build still owes iOS its OS guarantees (safe areas, edge-swipe back, Reduce Motion).
- Offline-first: logging and browsing never need a connection, screens render from the local database first, and local search answers in about 100 ms.
- Private: no account, location stays on the phone unless you ask for the places around you (then a position rounded to about a kilometre goes to iNaturalist), no third-party analytics.
- Sources: iNaturalist taxonomy, names, openly licensed photos, checklists and records by month; GBIF and Catalogue of Life cross-references; GBIF maps of where species are recorded; Wikipedia summaries.
- What counts: species rank or below, wild, not deleted. Captive or cultivated sightings and hybrids are left out by default and heard-only ones count; all three are settings.
- Every rank the source uses is supported, not only the seven classic ones.
- Built in milestone 2: checklists of a place's species to tick off, which also rank search results.
- Later milestones, not yet built: "Nearby", statistics, a map of your sightings, sync, imports, identification from photos.

## Brand Commitments

- Name: Lifer. Android package `com.foundry.lifer`. Free.
- Voice: plain British English in sentence case. A species goes by its common name, with the scientific name beside it.
- Not gamified: no badges, streaks, points or confetti.
- Not cutesy: no cartoonish or childish illustration.

## Evidence on Hand

- Real taxonomy, names, photos and credits come from iNaturalist at runtime; recorded API responses for tests live in `test/fixtures/`.
- There are no users, testimonials, press or statistics yet, and none may be invented.
- A leaf mark and "lifer" wordmark exist in the current build; they are not binding.
- `test/goldens/screens/` shows the current screens. Their look (December 2026) was rejected by the owner as looking AI-made.

## Product Principles

1. The tree is the product. Every surface should make it easy to see where a species sits and how your tree has grown.
2. Logging is instant and never blocked: offline, one hand, seconds.
3. Science-correct and honest: ranks labelled, renames and splits shown, every photo credited.
4. Personal, not social: no feed, no competition, no account.
5. The pleasure is the lifer and the growing tree, never a game layered on top.

## Accessibility & Inclusion

WCAG 2.2 AA contrast, screen-reader labels, text scaling to 200%, touch targets of 48 dp on Android and 44 pt on iOS, and reduced motion honoured.
