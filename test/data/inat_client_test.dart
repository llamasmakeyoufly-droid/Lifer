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

    test('counts the records it can map for a Catalogue of Life taxon', () async {
      final clients = fixtureClients();
      final records = await clients.gbif.records('7CYVX');
      expect(records.total, 14616233);
      expect(clients.adapter.requests.single.uri.queryParameters, {
        'checklistKey': GbifClient.colXrChecklistKey,
        'taxonKey': '7CYVX',
      });
    });

    test('maps a taxon over a pale or a dark world', () {
      expect(GbifClient.worldBasemap(dark: false), endsWith('?style=gbif-geyser'));
      expect(GbifClient.worldBasemap(dark: true), endsWith('?style=gbif-tuatara'));
      final records = Uri.parse(GbifClient.worldRecords('7CYVX'));
      expect(records.path, '/v2/map/occurrence/density/0/0/0@2x.png');
      expect(records.queryParameters['taxonKey'], '7CYVX');
      expect(records.queryParameters['checklistKey'], GbifClient.colXrChecklistKey);
    });
  });

  group('INatClient for checklists', () {
    test('searches places, without their boundaries', () async {
      final clients = fixtureClients();
      final places = await clients.inat.places('Norfolk');
      final norfolk = places.firstWhere((p) => p.id == 30379);
      expect(norfolk.name, 'Norfolk');
      expect(norfolk.displayName, 'Norfolk, England, GB');
      expect(norfolk.ancestorPlaceIds, [97391, 6857, 6858, 30379]);
      expect(norfolk.isCommunity, isFalse);
      expect(norfolk.geometry, isNull);
      // A place with no ancestors still lists itself.
      expect(places.firstWhere((p) => p.id == 207092).ancestorPlaceIds, [207092]);
      expect(clients.adapter.requests.single.uri.path, '/v2/search');
    });

    test('finds the places around you from a position rounded to about a kilometre', () async {
      final clients = fixtureClients();
      final places = await clients.inat.placesAround(52.6309, 1.2974);
      expect(places.map((p) => p.id), containsAll([30379, 6858, 6857, 149139]));
      expect(places.firstWhere((p) => p.id == 149139).isCommunity, isTrue);
      final sent = clients.adapter.requests.first.uri.queryParameters;
      expect((sent['lat'], sent['lng']), ('52.63', '1.30'));
    });

    test('looks places up by ID', () async {
      final clients = fixtureClients();
      final places = await clients.inat.placesById([97391]);
      expect(places.single.name, 'Europe');
      expect(places.single.adminLevel, -10);
      expect(await clients.inat.placesById([]), isEmpty);
      expect(clients.adapter.requests, hasLength(1));
    });

    test("reads a place's boundary", () async {
      final clients = fixtureClients();
      final geometry = await clients.inat.placeArea(30379);
      expect(geometry?['type'], 'Polygon');
    });

    test('lists species with their records and status in the place', () async {
      final clients = fixtureClients();
      final page = await clients.inat.speciesCounts(placeId: 30379, taxonId: 47792, names: ukNames);
      expect(page.totalResults, 35);
      expect(page.results, hasLength(35));
      final first = page.results.first;
      expect(first.taxon.name, 'Sympetrum striolatum');
      expect(first.taxon.preferredCommonName, 'Common Darter');
      expect(first.count, greaterThan(page.results.last.count));

      final blue = page.results.firstWhere((r) => r.taxon.id == 99901).taxon;
      expect(blue.establishmentMeans, 'native');
      expect(blue.establishmentPlaceId, 30379);
      final hawker = page.results.firstWhere((r) => r.taxon.id == 82106).taxon;
      expect(hawker.conservationStatus?.iucn, 30);
      expect(hawker.conservationStatus?.placeId, 97391);

      final uri = clients.adapter.requests.single.uri;
      expect(uri.path, '/v2/observations/species_counts');
      expect(uri.queryParameters['quality_grade'], 'research');
      expect(uri.queryParameters['fields'], INatClient.speciesCountFields);
    });

    test('counts species without listing them', () async {
      final clients = fixtureClients();
      expect(await clients.inat.speciesTotal(placeId: 30379, taxonId: 47792), 35);
    });

    test("reads one month's records for each species", () async {
      final clients = fixtureClients();
      final september = await clients.inat.recordCounts(placeId: 30379, taxonId: 47792, month: 9);
      expect(september, hasLength(17));
      expect(september[55625], 272);
      final december = await clients.inat.recordCounts(placeId: 30379, taxonId: 47792, month: 12);
      expect(december, isEmpty);
    });

    test('finds other photos of taxa, in batches', () async {
      final clients = fixtureClients();
      final photos = await clients.inat.taxonPhotos([
        208111,
        61536,
        93437,
        94041,
        94048,
        109650,
        130407,
      ]);
      expect(photos.keys, hasLength(7));
      expect(photos[61536]!.first.squareUrl, contains('square'));
    });

    test('lists the families of a group', () async {
      final clients = fixtureClients();
      final families = await clients.inat.families(47792, names: ukNames);
      expect(families, hasLength(57));
      expect(families.every((f) => f.rank == 'family'), isTrue);
      expect(families.map((f) => f.name), contains('Libellulidae'));
    });

    test('reads records by month of the year', () async {
      final clients = fixtureClients();
      final months = await clients.inat.monthCounts(taxonId: 55625, placeId: 30379);
      expect(months, hasLength(12));
      expect(months[7], 263);
      expect(months.first, 0);
    });
  });
}
