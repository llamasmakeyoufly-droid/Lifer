import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/settings_repository.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/data/repositories/taxon_repository.dart';
import 'package:lifer/data/repositories/taxonomy_refresher.dart';
import 'package:lifer/data/sources/inaturalist/inat_client.dart';

import 'fakes.dart';
import 'tree.dart';

/// Your wrens as they were before iNaturalist's 2025 change: one Eurasian
/// Wren (145363, since swapped for *Nannus troglodytes*) in the garden (s1),
/// and two of the old broad Winter Wren (7547, since split three ways) in
/// North America (s2, s3).
Future<void> seedWrens(LiferDatabase db) async {
  final clients = fixtureClients(fixtures: const []);
  final taxa = TaxonRepository(db, clients.inat, clients.gbif);
  final records = (fixtureBody('inat/taxa_wren_changes.json')['results'] as List<dynamic>)
      .cast<Map<String, dynamic>>();
  for (final id in [145363, 7547]) {
    final before = {...records.firstWhere((r) => r['id'] == id)}
      ..['is_active'] = true
      ..['current_synonymous_taxon_ids'] = <int>[];
    await taxa.storeTaxa([INatTaxon.fromJson(before)], names: ukNames);
  }
  final sightings = seedSightings(db);
  Future<void> wren(int id, DateTime at, String place) => sightings.add(
    SightingDraft(
      taxonId: 'inat:$id',
      recordedName: 'Troglodytes troglodytes',
      recordedRank: 'species',
      observedAt: at,
      placeLabel: place,
    ),
  );
  await wren(145363, DateTime(2024, 4, 20, 7), 'Garden');
  await wren(7547, DateTime(2019, 6, 2, 6), 'Vancouver Island');
  await wren(7547, DateTime(2021, 5, 1, 6), 'Ohio');
}

/// [seedWrens], then checked against iNaturalist at noon on 9 Dec 2026: the
/// rename is applied and the split waits for you.
Future<void> seedWrensChecked(LiferDatabase db) async {
  await seedWrens(db);
  final clock = FakeClock(DateTime(2026, 12, 9, 12));
  final clients = fixtureClients(clock: clock);
  var changes = 0;
  await TaxonomyRefresher(
    db,
    TaxonRepository(db, clients.inat, clients.gbif, now: clock.call),
    SightingRepository(db, now: clock.call),
    SettingsRepository(db),
    now: clock.call,
    newId: () => 'change-${++changes}',
  ).refresh(names: ukNames);
}
