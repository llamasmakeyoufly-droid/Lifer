import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/life_list_repository.dart';
import 'package:lifer/data/repositories/settings_repository.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/data/repositories/taxon_repository.dart';
import 'package:lifer/data/repositories/taxonomy_refresher.dart';
import 'package:lifer/data/sources/inaturalist/inat_client.dart';
import 'package:lifer/domain/settings.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/domain/taxonomy_changes.dart';

import '../helpers/fakes.dart';

/// In 2025 iNaturalist moved the Eurasian Wren to *Nannus*. The fixtures hold
/// the two old *Troglodytes troglodytes* concepts and their successors:
/// 145363 (Eurasian Wren) was swapped for *Nannus troglodytes* 1720028, and
/// 7547 (the old broad "Winter Wren") was split three ways.
void main() {
  late LiferDatabase db;
  late FakeClock clock;
  late SightingRepository sightings;
  late TaxonomyRefresher refresher;

  /// Stores [id] as it was before the change: active, with no successors.
  Future<void> seedAsBefore(TaxonRepository taxa, int id) async {
    final records = fixtureBody('inat/taxa_wren_changes.json')['results'] as List<dynamic>;
    final json = {...records.cast<Map<String, dynamic>>().firstWhere((r) => r['id'] == id)}
      ..['is_active'] = true
      ..['current_synonymous_taxon_ids'] = <int>[];
    await taxa.storeTaxa([INatTaxon.fromJson(json)], names: ukNames);
  }

  setUp(() async {
    db = memoryDatabase();
    clock = FakeClock();
    final clients = fixtureClients(clock: clock);
    final taxa = TaxonRepository(db, clients.inat, clients.gbif, now: clock.call);
    sightings = SightingRepository(db, now: clock.call);
    refresher = TaxonomyRefresher(db, taxa, sightings, SettingsRepository(db), now: clock.call);
    await seedAsBefore(taxa, 145363);
    await seedAsBefore(taxa, 7547);
  });
  tearDown(() => db.close());

  Future<String> addWren(int taxonId, String name) => sightings.add(
    SightingDraft(
      taxonId: 'inat:$taxonId',
      recordedName: name,
      recordedRank: 'species',
      observedAt: DateTime(2024, 4, 20, 7),
    ),
  );

  Future<List<TaxonomyChangeRow>> changes() => refresher.watchChanges().first;

  test('a swap moves your sightings and keeps what you recorded', () async {
    final first = await addWren(145363, 'Troglodytes troglodytes');
    final second = await addWren(145363, 'Troglodytes troglodytes');

    final report = await refresher.refresh(names: ukNames);

    expect(report.applied, 1);
    for (final id in [first, second]) {
      final sighting = (await sightings.sighting(id))!;
      expect(sighting.taxonId, 'inat:1720028');
      expect(sighting.recordedTaxonRef, 'inat:145363');
      expect(sighting.recordedName, 'Troglodytes troglodytes');
    }
    final swap = (await changes()).single;
    expect(ChangeKind.parse(swap.kind), ChangeKind.swap);
    expect(ChangeStatus.parse(swap.status), ChangeStatus.applied);
    expect(swap.sightingsAffected, 2);
    expect(decodeIdList(swap.newTaxonIds), ['inat:1720028']);
  });

  test('a split waits for you, and the species still counts meanwhile', () async {
    final id = await addWren(7547, 'Troglodytes troglodytes');

    final report = await refresher.refresh(names: ukNames);

    expect(report.needsReview, 1);
    expect((await sightings.sighting(id))!.taxonId, 'inat:7547');
    final split = (await changes()).single;
    expect(ChangeKind.parse(split.kind), ChangeKind.split);
    expect(ChangeStatus.parse(split.status), ChangeStatus.needsReview);
    expect(
      decodeIdList(split.newTaxonIds),
      unorderedEquals(['inat:1720021', 'inat:1720022', 'inat:1720028']),
    );
    expect(await refresher.watchOpenReviewCount().first, 1);

    // Every option is cached, so the review screen works offline.
    final cached = await (db.select(
      db.taxa,
    )..where((t) => t.id.isIn(decodeIdList(split.newTaxonIds)))).get();
    expect(
      cached.map((t) => t.commonName),
      containsAll(['Eurasian Wren', 'Pacific Wren', 'Winter Wren']),
    );

    final entries = await LifeListRepository(db).watchEntries(const CountingRules()).first;
    expect(entries.map((e) => e.species.id), ['inat:7547']);
  });

  test('resolving a split moves the sightings you assign', () async {
    final id = await addWren(7547, 'Troglodytes troglodytes');
    await refresher.refresh(names: ukNames);
    final split = (await changes()).single;

    await refresher.resolve(split.id, {id: 'inat:1720021'});

    expect((await sightings.sighting(id))!.taxonId, 'inat:1720021');
    final resolved = (await changes()).single;
    expect(ChangeStatus.parse(resolved.status), ChangeStatus.resolved);
    expect(await refresher.watchOpenReviewCount().first, 0);
  });

  test('dismissing a split keeps the sightings and stops asking', () async {
    final id = await addWren(7547, 'Troglodytes troglodytes');
    await refresher.refresh(names: ukNames);
    await refresher.dismiss((await changes()).single.id);

    clock.now = clock.now.add(const Duration(days: 8));
    await refresher.refresh(names: ukNames);

    expect((await sightings.sighting(id))!.taxonId, 'inat:7547');
    expect(await changes(), hasLength(1));
    expect(await refresher.watchOpenReviewCount().first, 0);
  });

  test('refreshing again logs nothing new', () async {
    await addWren(145363, 'Troglodytes troglodytes');
    await addWren(7547, 'Troglodytes troglodytes');
    await refresher.refresh(names: ukNames);
    clock.now = clock.now.add(const Duration(days: 8));

    final again = await refresher.refresh(names: ukNames);

    expect(again.applied, 0);
    expect(again.needsReview, 0);
    expect(await changes(), hasLength(2));
  });

  test('runs weekly', () async {
    expect(await refresher.isDue(), isTrue);
    await refresher.refresh(names: ukNames);
    expect(await refresher.isDue(), isFalse);
    clock.now = clock.now.add(const Duration(days: 8));
    expect(await refresher.isDue(), isTrue);
  });

  group('detectChanges', () {
    RefreshedTaxon gone(String id, [List<String> successors = const []]) =>
        RefreshedTaxon(id: id, isActive: false, successorIds: successors);

    test('classifies swaps, splits, merges and retirements', () {
      final detected = detectChanges(
        [
          gone('a', ['x']),
          gone('b', ['y', 'z']),
          gone('c', ['m']),
          gone('d', ['m']),
          gone('e'),
          const RefreshedTaxon(id: 'f', isActive: true),
          const RefreshedTaxon(id: 'g', isActive: true),
        ],
        moved: {'g'},
      );
      final byOld = {for (final c in detected) c.oldTaxonId: c};
      expect(byOld['a']!.kind, ChangeKind.swap);
      expect(byOld['b']!.kind, ChangeKind.split);
      expect(byOld['c']!.kind, ChangeKind.merge);
      expect(byOld['d']!.kind, ChangeKind.merge);
      expect(byOld['e']!.kind, ChangeKind.deactivated);
      expect(byOld.containsKey('f'), isFalse);
      expect(byOld['g']!.kind, ChangeKind.reclassified);
    });

    test('ignores a taxon listed as its own successor', () {
      expect(
        detectChanges([
          gone('a', ['a', 'x']),
        ]).single.kind,
        ChangeKind.swap,
      );
    });
  });
}
