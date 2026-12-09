import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/search_repository.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/data/repositories/taxon_repository.dart';
import 'package:lifer/domain/search_ranking.dart';

import '../helpers/fakes.dart';
import '../helpers/tree.dart';

void main() {
  group('matchQuality', () {
    test('grades exact, whole-word, prefix and no match', () {
      expect(matchQuality('wren', 'Wren'), MatchQuality.exact);
      expect(matchQuality('wren', 'Eurasian Wren'), MatchQuality.word);
      expect(matchQuality('eur wr', 'Eurasian Wren'), MatchQuality.prefix);
      expect(matchQuality('wren eurasian', 'Eurasian Wren'), MatchQuality.word);
      expect(matchQuality('wren', 'Wrentit'), MatchQuality.prefix);
      expect(matchQuality('ren', 'Wren'), MatchQuality.none);
      expect(matchQuality('wren', null), MatchQuality.none);
    });

    test('ignores case and accents', () {
      expect(matchQuality('bewick', "Béwick's Wren"), MatchQuality.prefix);
      expect(normaliseForSearch('Ærø Öland'), 'ærø oland');
    });
  });

  group('rankSearchResults', () {
    RankFacts facts(
      String common, {
      double rank = 10,
      int obs = 0,
      bool seen = false,
      bool active = true,
    }) => RankFacts(
      scientificName: 'Sci $common',
      commonName: common,
      rankLevel: rank,
      observations: obs,
      seen: seen,
      isActive: active,
    );

    List<String> rank(String query, List<RankFacts> items) => [
      for (final f in rankSearchResults(query, items, (f) => f)) f.commonName!,
    ];

    test('an exact name beats popularity', () {
      expect(rank('robin', [facts('American Robin', obs: 900000), facts('Robin', obs: 10)]), [
        'Robin',
        'American Robin',
      ]);
    });

    test('species you have seen come before ones you have not', () {
      expect(rank('wren', [facts('Pacific Wren', obs: 500), facts('Eurasian Wren', seen: true)]), [
        'Eurasian Wren',
        'Pacific Wren',
      ]);
    });

    test('whole words beat prefixes', () {
      expect(rank('wren', [facts('Wrentit', obs: 10000), facts('Rock Wren')]), [
        'Rock Wren',
        'Wrentit',
      ]);
    });

    test('species beat groups when the names match as well', () {
      expect(rank('wren', [facts('Wrens', rank: 30, obs: 99999), facts('Wrentit')]), [
        'Wrentit',
        'Wrens',
      ]);
    });

    test('retired taxa sink to the bottom', () {
      expect(rank('wren', [facts('Wren', active: false), facts('House Wren')]), [
        'House Wren',
        'Wren',
      ]);
    });
  });

  group('SearchRepository', () {
    late LiferDatabase db;
    late SearchRepository search;
    late FakeAdapter adapter;

    setUp(() async {
      db = memoryDatabase();
      final clients = fixtureClients();
      adapter = clients.adapter;
      final taxa = TaxonRepository(db, clients.inat, clients.gbif);
      search = SearchRepository(db, clients.inat, taxa);
      await seedTaxa(db, {blackbirdLineage: 'Blackbird', songThrushLineage: 'Song Thrush'});
    });
    tearDown(() => db.close());

    test('builds an FTS prefix query from typed words', () {
      expect(SearchRepository.ftsQuery(' song  thr '), '"song"* "thr"*');
      expect(SearchRepository.ftsQuery('"'), isNull);
      expect(SearchRepository.ftsQuery('   '), isNull);
    });

    test('finds cached species offline by common or scientific name', () async {
      expect((await search.searchLocal('song th')).map((r) => r.taxon.scientificName), [
        'Turdus philomelos',
      ]);
      expect((await search.searchLocal('turdus mer')).map((r) => r.taxon.commonName), [
        'Blackbird',
      ]);
      expect(adapter.requests, isEmpty);
    });

    test('marks species you have seen', () async {
      await SightingRepository(db).add(sightingOf(blackbird));
      final results = await search.searchLocal('turdus');
      final seen = {for (final r in results) r.taxon.scientificName: r.seen};
      expect(seen['Turdus merula'], isTrue);
      expect(seen['Turdus philomelos'], isFalse);
      expect(seen['Turdus'], isTrue, reason: 'the genus holds a species you have seen');
    });

    test('remote results are cached, so the next search is offline', () async {
      final remote = await search.searchRemote('wren', names: ukNames);
      expect(remote, hasLength(20));
      final local = await search.searchLocal('wren');
      expect(local.map((r) => r.taxon.commonName), contains('Eurasian Wren'));
    });

    test('merging keeps one result per taxon', () async {
      final local = await search.searchLocal('blackbird');
      final remote = await search.searchRemote('blackbird', names: ukNames);
      final merged = SearchRepository.merge('blackbird', local, remote);
      final ids = merged.map((r) => r.taxon.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
      expect(ids, contains('inat:12716'));
    });
  });
}
