import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/life_list_repository.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/data/repositories/taxon_repository.dart';
import 'package:lifer/domain/kingdom.dart';
import 'package:lifer/domain/settings.dart';
import 'package:lifer/domain/taxonomy.dart';

import '../helpers/fakes.dart';
import '../helpers/tree.dart';

void main() {
  late LiferDatabase db;
  late SightingRepository sightings;
  late LifeListRepository lifeList;
  const defaults = CountingRules();

  setUp(() async {
    db = memoryDatabase();
    sightings = SightingRepository(db);
    lifeList = LifeListRepository(db);
    await seedTaxa(db, {
      nominateLineage: 'Blackbird',
      songThrushLineage: 'Song Thrush',
      peppermintLineage: 'Peppermint',
      waterMintLineage: 'Water Mint',
    });
  });
  tearDown(() => db.close());

  Future<List<String>> listed([CountingRules rules = defaults]) async => [
    for (final e in await lifeList.watchEntries(rules).first) e.species.scientificName,
  ];

  test('a subspecies counts as its species', () async {
    await sightings.add(sightingOf(blackbirdNominate));
    expect(await listed(), ['Turdus merula']);
  });

  test('a sighting identified only to genus does not count', () async {
    await sightings.add(sightingOf(turdus));
    expect(await listed(), isEmpty);
  });

  test('an unidentified sighting does not count', () async {
    await sightings.add(sightingOf(null));
    expect(await listed(), isEmpty);
  });

  test('several sightings of one species count once', () async {
    await sightings.add(sightingOf(blackbird, at: DateTime(2026, 3, 2)));
    await sightings.add(sightingOf(blackbirdNominate, at: DateTime(2025, 1, 5)));
    final entries = await lifeList.watchEntries(defaults).first;
    expect(entries, hasLength(1));
    expect(entries.single.sightingCount, 2);
    expect(entries.single.firstSeen.year, 2025);
    expect(entries.single.lastSeen.year, 2026);
  });

  test('newest lifers come first', () async {
    await sightings.add(sightingOf(blackbird, at: DateTime(2024)));
    await sightings.add(sightingOf(songThrush, at: DateTime(2026)));
    expect(await listed(), ['Turdus philomelos', 'Turdus merula']);
  });

  test('captive sightings are left out unless you count them', () async {
    await sightings.add(sightingOf(blackbird, isWild: false));
    expect(await listed(), isEmpty);
    expect(await listed(const CountingRules(countCaptive: true)), ['Turdus merula']);
  });

  test('heard-only sightings count unless you turn them off', () async {
    await sightings.add(sightingOf(blackbird, evidence: Evidence.heard));
    expect(await listed(), ['Turdus merula']);
    expect(await listed(const CountingRules(countHeardOnly: false)), isEmpty);
  });

  test('signs and other evidence always count', () async {
    await sightings.add(sightingOf(blackbird, evidence: Evidence.sign));
    await sightings.add(sightingOf(songThrush, evidence: Evidence.other));
    expect(await listed(const CountingRules(countHeardOnly: false)), hasLength(2));
  });

  test('hybrids are left out unless you count them', () async {
    await sightings.add(sightingOf(peppermint));
    expect(await listed(), isEmpty);
    expect(await listed(const CountingRules(countHybrids: true)), ['Mentha × piperita']);
  });

  test('deleting a sighting removes the species; undo brings it back', () async {
    final id = await sightings.add(sightingOf(blackbird));
    await sightings.delete(id);
    expect(await listed(), isEmpty);
    await sightings.restore(id);
    expect(await listed(), ['Turdus merula']);
  });

  test('the list updates as you add sightings', () async {
    final updates = lifeList.watchEntries(defaults).map((e) => e.length);
    final expectation = expectLater(updates, emitsInOrder([0, 1]));
    await Future<void>.delayed(Duration.zero);
    await sightings.add(sightingOf(blackbird));
    await expectation;
  });

  test('summary counts species, groups, ranks and kingdoms', () async {
    await sightings.add(sightingOf(blackbird, at: DateTime(2025, 5)));
    await sightings.add(sightingOf(songThrush, at: DateTime(2026, 2)));
    await sightings.add(sightingOf(waterMint, at: DateTime(2026, 7)));
    await sightings.add(sightingOf(peppermint, at: DateTime(2026, 7)));

    final summary = await lifeList.watchSummary(defaults, now: () => DateTime(2026, 12, 9)).first;
    expect(summary.total, 3);
    expect(summary.thisYear, 2);
    expect(summary.orders, 2);
    expect(summary.families, 2);
    expect(summary.kingdoms, {Kingdom.animals: 2, Kingdom.plants: 1});
    expect(summary.topGroups.first, (group: 'Aves', count: 2));
  });

  test('seen counts roll up every ancestor', () async {
    await sightings.add(sightingOf(blackbirdNominate));
    await sightings.add(sightingOf(songThrush));
    final seen = await lifeList.watchSeenCounts(defaults).first;
    expect(seen['inat:12705'], 2); // Turdus
    expect(seen['inat:3'], 2); // Aves
    expect(seen['inat:12716'], 1);
    expect(seen['inat:47126'], isNull);
  });

  test('no rank counts fewer species than a rank beneath it', () async {
    await sightings.add(sightingOf(blackbird));
    await sightings.add(sightingOf(songThrush));
    await sightings.add(sightingOf(waterMint));
    // The blackbird's full record, as its species page fetches it, with
    // ranks the seeded lineages leave out.
    final clients = fixtureClients();
    await TaxonRepository(
      db,
      clients.inat,
      clients.gbif,
    ).refreshDetails('inat:${blackbird.$1}', names: ukNames, force: true);

    final seen = await lifeList.watchSeenCounts(defaults).first;
    final taxa = TaxonRepository(db, clients.inat, clients.gbif);
    for (final species in [blackbird, songThrush, waterMint]) {
      final lineage = await taxa.watchAncestors('inat:${species.$1}').first;
      final counts = [for (final rank in lineage) seen[rank.id] ?? 0];
      for (var i = 1; i < counts.length; i++) {
        expect(
          counts[i - 1],
          greaterThanOrEqualTo(counts[i]),
          reason: '${lineage[i - 1].scientificName} above ${lineage[i].scientificName}',
        );
      }
    }
    expect(seen['inat:${turdidae.$1}'], 2);
  });

  test('numbers each sighting within its species, the lifer first', () async {
    final second = await sightings.add(sightingOf(blackbird, at: DateTime(2026, 3)));
    final first = await sightings.add(sightingOf(blackbirdNominate, at: DateTime(2025)));
    final captive = await sightings.add(sightingOf(blackbird, at: DateTime(2024), isWild: false));
    final thrush = await sightings.add(sightingOf(songThrush));
    final ordinals = await lifeList.watchSightingOrdinals(defaults).first;
    expect(ordinals, {first: 1, second: 2, thrush: 1});
    expect(ordinals.containsKey(captive), isFalse);
  });

  group('lifer check', () {
    test('a new species is a lifer, numbered next', () async {
      await sightings.add(sightingOf(blackbird));
      final check = await lifeList.check('inat:12748', defaults);
      expect(check.isLifer, isTrue);
      expect(check.speciesId, 'inat:12748');
      expect(check.number, 2);
    });

    test('a subspecies of a species you have seen is not', () async {
      await sightings.add(sightingOf(blackbird));
      final check = await lifeList.check('inat:900001', defaults);
      expect(check.isLifer, isFalse);
      expect(check.speciesId, 'inat:12716');
    });

    test('a genus is never a lifer', () async {
      final check = await lifeList.check('inat:12705', defaults);
      expect(check.isLifer, isFalse);
      expect(check.speciesId, isNull);
    });

    test('a captive-only species is still a lifer when seen wild', () async {
      await sightings.add(sightingOf(blackbird, isWild: false));
      expect((await lifeList.check('inat:12716', defaults)).isLifer, isTrue);
    });
  });

  group('new group', () {
    Future<String?> newGroup(String id, [CountingRules rules = defaults]) async =>
        (await lifeList.watchNewGroup(id, rules, treeRanks).first)?.scientificName;

    test('names the highest group the sighting brought to the list', () async {
      final first = await sightings.add(sightingOf(blackbird, at: DateTime(2026, 3)));
      final thrush = await sightings.add(sightingOf(songThrush, at: DateTime(2026, 4)));
      final mint = await sightings.add(sightingOf(waterMint, at: DateTime(2026, 5)));
      expect(await newGroup(first), 'Animalia');
      // Thrushes, and everything above them, came with the blackbird.
      expect(await newGroup(thrush), isNull);
      expect(await newGroup(mint), 'Plantae');
    });

    test('goes by when things were seen, not when they were logged', () async {
      final blackbirdId = await sightings.add(sightingOf(blackbird, at: DateTime(2026, 3)));
      final thrush = await sightings.add(sightingOf(songThrush, at: DateTime(2026, 2)));
      expect(await newGroup(thrush), 'Animalia');
      expect(await newGroup(blackbirdId), isNull);
    });

    test('a later sighting of the same species brings nothing new', () async {
      await sightings.add(sightingOf(blackbird, at: DateTime(2026, 3)));
      final again = await sightings.add(sightingOf(blackbird, at: DateTime(2026, 4)));
      expect(await newGroup(again), isNull);
    });

    test("sightings that don't count are left out", () async {
      final captive = await sightings.add(
        sightingOf(blackbird, at: DateTime(2026, 2), isWild: false),
      );
      final wild = await sightings.add(sightingOf(songThrush, at: DateTime(2026, 3)));
      expect(await newGroup(captive), isNull);
      expect(await newGroup(wild), 'Animalia');
      expect(await newGroup(wild, const CountingRules(countCaptive: true)), isNull);
      expect(await newGroup(captive, const CountingRules(countCaptive: true)), 'Animalia');
    });
  });
}
