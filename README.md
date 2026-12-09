# Lifer

Track every species you have seen, across the whole tree of life: birds, plants, fungi, insects and everything in between. Lifer files each sighting in its place in the taxonomy (kingdom → … → species) and uses public scientific APIs for up-to-date names, classification and photos.

- **Platforms:** iOS and Android, from one codebase
- **Status:** planning. There is no app code yet, and the decisions below are *proposed* until you confirm them.

## The plan

| Doc | What it covers |
|---|---|
| [1 · Product brief](docs/01-product.md) | Vision, core concepts, what counts as "seen", what v1 includes and what waits |
| [2 · Tech stack](docs/02-tech-stack.md) | Recommended language and framework (Flutter), the alternatives, proposed packages |
| [3 · Architecture](docs/03-architecture.md) | App layers, offline-first data flow, search, networking etiquette, testing, CI |
| [4 · Data sources](docs/04-data-sources.md) | iNaturalist, Catalogue of Life, GBIF, Wikipedia/Wikidata/Commons, Open Tree of Life: purpose, endpoints, limits, licences, findings from live testing |
| [5 · Data model](docs/05-data-model.md) | Local database schema, identifiers, life-list queries, handling taxonomy changes |
| [6 · Design](docs/06-design.md) | Navigation, screens, design tokens, accessibility |
| [7 · Roadmap](docs/07-roadmap.md) | Milestones (species catalogue first), acceptance criteria, decisions |

**Design mockups:** [Lifer — app design](https://claude.ai/artifact/S78eYoUqbmeGBzEdpozxn4). This is a clickable prototype of the five core screens plus the design system; it is private to you until you share it.

## Decisions

| # | Decision | Status |
|---|---|---|
| D1 | **Flutter (Dart)** for iOS and Android | Agreed |
| D2 | **Local-first:** the on-device SQLite database (drift) is the source of truth; no account in v1, accounts and sync later | Agreed |
| D3 | **iNaturalist is the reference taxonomy** (tree, names, photos); Catalogue of Life, GBIF, Wikidata and Open Tree IDs are stored as cross-references | Agreed |
| D4 | **Sightings keep the name "as recorded"**; taxonomy changes go through a reviewable log (renames automatic, splits reviewed by you) | Agreed |
| D5 | **Free and non-commercial.** Only openly licensed photos are shown, always credited; non-commercial (NC) licences are allowed | Agreed |
| D6 | **Milestone 1 is the species catalogue**: search, log, life list, tree browser, species page | Agreed |
| D7 | **UK and British English by default** for names and ranking, changeable in Settings | Agreed |
| D8 | **You choose how you detected each sighting** (seen, heard only, signs, other); all count by default | Agreed |
| D9 | **App ID `com.foundry.lifer`**; iOS builds run on a cloud macOS runner, so no Mac is needed | Agreed |

The full decision list, and what is still open, is at the end of the [roadmap](docs/07-roadmap.md#decisions).
