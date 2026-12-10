import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/data/repositories/taxon_repository.dart';
import 'package:lifer/data/sources/inaturalist/inat_client.dart';

import 'fakes.dart';

/// A rank in a synthetic lineage: (iNaturalist ID, name, rank, rank level).
/// The birds' IDs are iNaturalist's own, so that a lineage seeded here
/// agrees with the blackbird's recorded API answer.
typedef Node = (int, String, String, double);

const life = (48460, 'Life', 'stateofmatter', 100.0);
const animalia = (1, 'Animalia', 'kingdom', 70.0);
const chordata = (2, 'Chordata', 'phylum', 60.0);
const vertebrata = (355675, 'Vertebrata', 'subphylum', 57.0);
const aves = (3, 'Aves', 'class', 50.0);
const passeriformes = (7251, 'Passeriformes', 'order', 40.0);
const turdidae = (15977, 'Turdidae', 'family', 30.0);
const turdus = (12705, 'Turdus', 'genus', 20.0);
const blackbird = (12716, 'Turdus merula', 'species', 10.0);
const blackbirdNominate = (900001, 'Turdus merula merula', 'subspecies', 5.0);
const songThrush = (12748, 'Turdus philomelos', 'species', 10.0);
const plantae = (47126, 'Plantae', 'kingdom', 70.0);
const tracheophyta = (211194, 'Tracheophyta', 'phylum', 60.0);
const magnoliopsida = (47124, 'Magnoliopsida', 'class', 50.0);
const lamiales = (48623, 'Lamiales', 'order', 40.0);
const lamiaceae = (48623001, 'Lamiaceae', 'family', 30.0);
const mentha = (53328, 'Mentha', 'genus', 20.0);
const peppermint = (900002, 'Mentha × piperita', 'hybrid', 10.0);
const waterMint = (53327, 'Mentha aquatica', 'species', 10.0);

const List<(int, String, String, double)> blackbirdLineage = [
  life,
  animalia,
  chordata,
  vertebrata,
  aves,
  passeriformes,
  turdidae,
  turdus,
  blackbird,
];
const List<(int, String, String, double)> nominateLineage = [
  ...blackbirdLineage,
  blackbirdNominate,
];
const List<(int, String, String, double)> songThrushLineage = [
  life,
  animalia,
  chordata,
  vertebrata,
  aves,
  passeriformes,
  turdidae,
  turdus,
  songThrush,
];
const List<(int, String, String, double)> turdusLineage = [
  life,
  animalia,
  chordata,
  vertebrata,
  aves,
  passeriformes,
  turdidae,
  turdus,
];
const List<(int, String, String, double)> menthaLineage = [
  life,
  plantae,
  tracheophyta,
  magnoliopsida,
  lamiales,
  lamiaceae,
  mentha,
];
const List<(int, String, String, double)> peppermintLineage = [...menthaLineage, peppermint];
const List<(int, String, String, double)> waterMintLineage = [...menthaLineage, waterMint];

/// The English names iNaturalist gives the ranks above the species.
const ancestorNames = {
  1: 'Animals',
  2: 'Chordates',
  355675: 'Vertebrates',
  3: 'Birds',
  7251: 'Perching Birds',
  15977: 'Thrushes',
  12705: 'Typical Thrushes',
  47126: 'Plants',
  211194: 'Vascular Plants',
  47124: 'Dicots',
  48623: 'Mints, Plantains, Olives, and Allies',
  48623001: 'Mint Family',
  53328: 'Mints',
};

/// An API-shaped taxon for the last node of [lineage], with full ancestor
/// records the way the detail endpoint returns them (root first, no Life,
/// each with its English name).
INatTaxon taxonFor(List<Node> lineage, {String? common, String? iconic}) {
  final group = iconic ?? (lineage.contains(plantae) ? 'Plantae' : 'Aves');
  INatTaxon make(int end, {String? commonName}) {
    final (id, name, rank, level) = lineage[end];
    return INatTaxon(
      id: id,
      name: name,
      rank: rank,
      rankLevel: level,
      ancestorIds: [for (var i = 0; i <= end; i++) lineage[i].$1],
      preferredCommonName: commonName,
      iconicTaxonName: group,
    );
  }

  final self = make(lineage.length - 1, commonName: common);
  return INatTaxon(
    id: self.id,
    name: self.name,
    rank: self.rank,
    rankLevel: self.rankLevel,
    ancestorIds: self.ancestorIds,
    preferredCommonName: common,
    iconicTaxonName: group,
    ancestors: [
      for (var i = 1; i < lineage.length - 1; i++)
        make(i, commonName: ancestorNames[lineage[i].$1]),
    ],
  );
}

/// Stores the given lineages in [db].
Future<void> seedTaxa(LiferDatabase db, Map<List<Node>, String?> lineages) async {
  final clients = fixtureClients(fixtures: const []);
  final repository = TaxonRepository(db, clients.inat, clients.gbif);
  await repository.storeTaxa([
    for (final MapEntry(key: lineage, value: common) in lineages.entries)
      taxonFor(lineage, common: common),
  ], names: ukNames);
}

/// A draft sighting of [node] with sensible defaults.
SightingDraft sightingOf(
  Node? node, {
  DateTime? at,
  Evidence evidence = Evidence.seen,
  bool isWild = true,
  String? place,
  int? count,
  String? notes,
  ({double latitude, double longitude, double accuracy})? location,
}) {
  return SightingDraft(
    taxonId: node == null ? null : 'inat:${node.$1}',
    recordedName: node?.$2 ?? 'wren sp.',
    recordedRank: node?.$3,
    observedAt: at ?? DateTime(2026, 6, 1, 9, 30),
    evidence: evidence,
    isWild: isWild,
    placeLabel: place,
    individualCount: count,
    notes: notes,
    latitude: location?.latitude,
    longitude: location?.longitude,
    accuracyM: location?.accuracy,
  );
}

/// A sighting repository for seeding tests: sightings are logged at noon on
/// 9 December 2026, the test clock's time, with IDs s1, s2… in the order
/// they are added to [db].
SightingRepository seedSightings(LiferDatabase db) {
  return SightingRepository(
    db,
    now: () => DateTime(2026, 12, 9, 12),
    newId: () => 's${_issued[db] = (_issued[db] ?? 0) + 1}',
  );
}

final _issued = Expando<int>('sighting IDs issued');
