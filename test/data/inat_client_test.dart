import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/data/sources/gbif/gbif_client.dart';
import 'package:lifer/data/sources/inaturalist/inat_client.dart';

import '../helpers/fakes.dart';

void main() {
  group('INatTaxon.fromJson', () {
    test('normalises ancestor IDs to root → self from search results', () {
      final results = INatPage.fromJson(fixtureBody('inat/autocomplete_wren.json')).results;
      for (final taxon in results) {
        expect(taxon.ancestorIds.last, taxon.id);
        expect(taxon.ancestorIds.where((id) => id == taxon.id), hasLength(1));
      }
    });

    test('normalises ancestor IDs from the detail record, which leaves out self', () {
      final blackbird = INatPage.fromJson(fixtureBody('inat/taxon_12716.json')).results.single;
      expect(blackbird.ancestorIds.first, 48460);
      expect(blackbird.ancestorIds.last, 12716);
      expect(blackbird.isDetailed, isTrue);
      expect(
        blackbird.ancestors.map((a) => a.rank),
        containsAllInOrder(['kingdom', 'class', 'family', 'genus']),
      );
      expect(blackbird.taxonPhotos, isNotEmpty);
    });

    test('reads photos with their licences and sized URLs', () {
      final blackbird = INatPage.fromJson(fixtureBody('inat/taxon_12716.json')).results.single;
      final photo = blackbird.taxonPhotos.first;
      expect(photo.licenseCode, isNotNull);
      expect(photo.attribution, isNotEmpty);
      expect(photo.squareUrl, contains('square'));
      expect(photo.mediumUrl, contains('medium'));
      expect(photo.largeUrl, contains('large'));
    });

    test('reads successors of inactive taxa', () {
      final results = INatPage.fromJson(fixtureBody('inat/taxa_wren_changes.json')).results;
      final byId = {for (final t in results) t.id: t};
      expect(byId[145363]!.isActive, isFalse);
      expect(byId[145363]!.currentSynonymousTaxonIds, [1720028]);
      expect(byId[7547]!.currentSynonymousTaxonIds, unorderedEquals([1720021, 1720022, 1720028]));
      expect(byId[1720028]!.isActive, isTrue);
    });
  });

  group('INatClient', () {
    test('autocomplete asks for regional names', () async {
      final clients = fixtureClients();
      final results = await clients.inat.autocomplete('wren', names: ukNames);
      expect(results, hasLength(20));
      final query = clients.adapter.requests.single.uri.queryParameters;
      expect(query['locale'], 'en');
      expect(query['preferred_place_id'], '6857');
    });

    test('regional names come back when a region is set', () async {
      final results = INatPage.fromJson(fixtureBody('inat/autocomplete_wren.json')).results;
      expect(results.map((t) => t.preferredCommonName), contains('Eurasian Wren'));
    });

    test('taxa batches 30 IDs a request, the most the API allows', () async {
      final adapter = FakeAdapter(
        (_) => const FakeResponse(200, {'total_results': 0, 'results': <Object>[]}),
      );
      await INatClient(fakeDio(adapter)).taxa([for (var i = 1; i <= 61; i++) i], names: ukNames);
      final batches = [for (final r in adapter.requests) r.uri.pathSegments.last.split(',').length];
      expect(batches, [30, 30, 1]);
      expect(INatClient.maxIdsPerRequest, 30);
    });

    test('shares one request between identical callers', () async {
      final clients = fixtureClients();
      final both = await Future.wait([
        clients.inat.taxa([12716], names: ukNames),
        clients.inat.taxa([12716], names: ukNames),
      ]);
      expect(both.every((r) => r.single.id == 12716), isTrue);
      expect(clients.adapter.requests, hasLength(1));
    });

    test('lists children, including viruses under Life', () async {
      final clients = fixtureClients();
      final children = await clients.inat.children(48460, names: ukNames);
      expect(children.map((t) => t.name), containsAll(['Animalia', 'Plantae', 'Fungi']));
      expect(children.map((t) => t.id), contains(131236));
    });

    test('counts species beneath a taxon', () async {
      final clients = fixtureClients();
      expect(await clients.inat.speciesCount(3), 11387);
    });
  });

  group('GbifClient', () {
    test('parses a Catalogue of Life match', () {
      final match = GbifClient.parseMatch(fixtureBody('gbif/match_turdus_merula.json'))!;
      expect(match.colId, '7CYVX');
      expect(match.name, 'Turdus merula');
      expect(match.authorship, 'Linnaeus, 1758');
      expect(match.matchType, 'EXACT');
      expect(match.synonym, isFalse);
      expect(match.storedId, '7CYVX');
    });

    test('treats a higher-rank match as no match', () {
      expect(
        GbifClient.parseMatch({
          'usage': {'key': 'X', 'name': 'Turdus'},
          'diagnostics': {'matchType': 'HIGHERRANK'},
        }),
        isNull,
      );
    });

    test('stores the accepted ID for a synonym', () {
      final match = GbifClient.parseMatch({
        'usage': {'key': 'OLD', 'canonicalName': 'Troglodytes troglodytes'},
        'acceptedUsage': {'key': 'NEW', 'canonicalName': 'Nannus troglodytes'},
        'synonym': true,
        'diagnostics': {'matchType': 'EXACT'},
      })!;
      expect(match.storedId, 'NEW');
      expect(match.acceptedName, 'Nannus troglodytes');
    });
  });
}
