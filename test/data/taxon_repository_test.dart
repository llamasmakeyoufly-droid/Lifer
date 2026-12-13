import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/taxon_repository.dart';
import 'package:lifer/domain/licences.dart';
import 'package:lifer/domain/taxonomy.dart';

import '../helpers/fakes.dart';

void main() {
  late LiferDatabase db;
  late FakeClock clock;
  late FakeAdapter adapter;
  late TaxonRepository taxa;

  setUp(() {
    db = memoryDatabase();
    clock = FakeClock();
    final clients = fixtureClients(clock: clock);
    adapter = clients.adapter;
    taxa = TaxonRepository(db, clients.inat, clients.gbif, now: clock.call);
  });
  tearDown(() => db.close());

  test('stores a species with its ancestors, names and summary', () async {
    await taxa.refreshDetails('inat:12716', names: ukNames);

    final blackbird = (await taxa.taxon('inat:12716'))!;
    expect(blackbird.scientificName, 'Turdus merula');
    expect(blackbird.displayName, 'Eurasian Blackbird');
    expect(blackbird.isItalic, isTrue);
    expect(blackbird.parentId, 'inat:12705');
    expect(blackbird.detailsFetchedAt, isNotNull);

    final ancestors = await taxa.watchAncestors('inat:12716').first;
    expect(
      ancestors.map((a) => a.scientificName),
      containsAllInOrder(['Animalia', 'Aves', 'Turdidae', 'Turdus']),
    );
    expect((await taxa.kingdomOf('inat:12716'))!.scientificName, 'Animalia');

    final names = await (db.select(
      db.taxonNames,
    )..where((n) => n.taxonId.equals('inat:12716'))).get();
    expect(
      names.map((n) => (n.kind, n.name)),
      containsAll([('scientific', 'Turdus merula'), ('common', 'Eurasian Blackbird')]),
    );

    final summary = await taxa.watchSummary('inat:12716').first;
    expect(summary!.license, 'CC BY-SA 4.0');
    expect(summary.body, isNotEmpty);
  });

  test('stores the IUCN status, whether it is native here, and subspecies', () async {
    await taxa.refreshDetails('inat:12716', names: ukNames);
    final blackbird = (await taxa.taxon('inat:12716'))!;
    expect(blackbird.iucnStatus, 'LC');
    expect(blackbird.establishmentMeans, 'native');

    final subspecies = await taxa.watchChildren('inat:12716').first;
    expect(subspecies, hasLength(7));
    expect(subspecies.every((t) => t.rank == 'subspecies'), isTrue);
    expect(subspecies.map((t) => t.commonName), contains('Western European Blackbird'));
  });

  test('keeps only photos whose licence allows it, in order', () async {
    await taxa.refreshDetails('inat:12716', names: ukNames);
    final photos = await taxa.watchPhotos('inat:12716').first;
    // The fixture has nine photos; two have no licence (all rights reserved).
    expect(photos, hasLength(7));
    expect(photos.every((p) => PhotoLicences.isAllowed(p.license)), isTrue);
    expect([for (final p in photos) p.position], [0, 1, 2, 3, 4, 5, 6]);
    expect(photos.first.attribution, isNotEmpty);
  });

  test('does not ask the network again while the record is fresh', () async {
    await taxa.refreshDetails('inat:12716', names: ukNames);
    clock.now = clock.now.add(const Duration(days: 29));
    await taxa.refreshDetails('inat:12716', names: ukNames);
    expect(adapter.requests, hasLength(1));

    clock.now = clock.now.add(const Duration(days: 2));
    await taxa.refreshDetails('inat:12716', names: ukNames);
    expect(adapter.requests, hasLength(2));
  });

  test('a search result does not replace the full photo set', () async {
    await taxa.refreshDetails('inat:12716', names: ukNames);
    final clients = fixtureClients();
    final results = await clients.inat.autocomplete('blackbird', names: ukNames);
    await taxa.storeTaxa(results, names: ukNames);
    expect(await taxa.watchPhotos('inat:12716').first, hasLength(7));
  });

  test('lists the children of Life, kingdoms first among them', () async {
    await taxa.refreshChildren(TaxonIds.life, names: ukNames);
    final children = await taxa.watchChildren(TaxonIds.life).first;
    expect(children.map((t) => t.scientificName), containsAll(['Animalia', 'Plantae', 'Fungi']));
    expect((await taxa.taxon(TaxonIds.life))!.childrenFetchedAt, isNotNull);
  });

  test('takes the species total from complete_species_count', () async {
    await taxa.refreshChildren('inat:3', names: ukNames);
    expect((await taxa.taxon('inat:7251'))!.speciesTotal, 6679);

    await taxa.refreshDetails('inat:12716', names: ukNames);
    final requests = adapter.requests.length;
    await taxa.refreshSpeciesTotal('inat:3');
    expect((await taxa.taxon('inat:3'))!.speciesTotal, 11036);
    expect(adapter.requests, hasLength(requests), reason: 'no need to count');
  });

  test('counts species when iNaturalist gives no total', () async {
    await taxa.refreshDetails('inat:12716', names: ukNames);
    await (db.update(
      db.taxa,
    )..where((t) => t.id.equals('inat:3'))).write(const TaxaCompanion(speciesTotal: Value(null)));
    await taxa.refreshSpeciesTotal('inat:3');
    final aves = (await taxa.taxon('inat:3'))!;
    expect(aves.speciesTotal, 11387);
    expect(aves.speciesTotalFetchedAt, isNotNull);
  });

  test('records the Catalogue of Life ID and authority', () async {
    await taxa.refreshDetails('inat:12716', names: ukNames);
    await taxa.refreshColId('inat:12716');
    final ids = await taxa.watchExternalIds('inat:12716').first;
    expect(ids.single.system, 'col');
    expect(ids.single.value, '7CYVX');
    expect((await taxa.taxon('inat:12716'))!.authority, 'Linnaeus, 1758');
  });

  group('records through the year', () {
    const blackbirdInTheUk = [2505, 2235, 3020, 7011, 5275, 4052, 2567, 1135, 807, 888, 1622, 1795];

    setUp(() => taxa.refreshDetails('inat:12716', names: ukNames));

    test('are fetched once, then kept while fresh', () async {
      expect(await taxa.placeMonths('inat:12716', 6857), blackbirdInTheUk);
      final asked = adapter.requests.length;
      expect(await taxa.placeMonths('inat:12716', 6857), blackbirdInTheUk);
      expect(adapter.requests, hasLength(asked));
    });

    test('are asked for again once stale, and an old copy serves offline', () async {
      await taxa.placeMonths('inat:12716', 6857);
      clock.now = clock.now.add(TaxonRepository.staleAfter * 2);
      adapter.offline = true;
      final asked = adapter.requests.length;
      expect(await taxa.placeMonths('inat:12716', 6857), blackbirdInTheUk);
      expect(adapter.requests.length, greaterThan(asked));
    });

    test('are unknown offline until first fetched', () async {
      adapter.offline = true;
      expect(await taxa.placeMonths('inat:12716', 6857), isNull);
    });
  });
}
