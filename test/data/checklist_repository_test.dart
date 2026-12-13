import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/checklist_repository.dart';
import 'package:lifer/data/repositories/life_list_repository.dart';
import 'package:lifer/data/repositories/search_repository.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/data/repositories/taxon_repository.dart';
import 'package:lifer/data/sources/inaturalist/inat_client.dart';
import 'package:lifer/domain/checklist_groups.dart';
import 'package:lifer/domain/licences.dart';
import 'package:lifer/domain/settings.dart';

import '../helpers/fakes.dart';

const norfolk = INatPlace(
  id: 30379,
  name: 'Norfolk',
  displayName: 'Norfolk, England, GB',
  ancestorPlaceIds: [97391, 6857, 6858, 30379],
  adminLevel: 20,
);

const rules = CountingRules();
typedef Point = ({double lat, double lng});

const Point norwich = (lat: 52.6309, lng: 1.2974);
const Point cambridge = (lat: 52.2053, lng: 0.1218);

/// Species of Norfolk dragonflies in the fixtures.
const commonDarter = 'inat:55625';
const ruddyDarter = 'inat:113525';
const azureDamselfly = 'inat:51678';
const blueDamselfly = 'inat:99901';
const brownHawker = 'inat:82106';

/// Species whose default photo has no open licence.
const withoutOpenPhoto = [61536, 93437, 94041, 94048, 109650, 130407, 208111];

void main() {
  late LiferDatabase db;
  late FakeClock clock;
  late FakeAdapter adapter;
  late SightingRepository sightings;
  late ChecklistRepository checklists;

  setUp(() {
    db = memoryDatabase();
    clock = FakeClock();
    final clients = fixtureClients(clock: clock);
    adapter = clients.adapter;
    final taxa = TaxonRepository(db, clients.inat, clients.gbif, now: clock.call);
    sightings = SightingRepository(db, now: clock.call);
    checklists = ChecklistRepository(db, clients.inat, taxa, sightings, now: clock.call);
  });

  tearDown(() => db.close());

  Future<String> makeDragonflies() =>
      checklists.create(place: norfolk, group: ChecklistGroups.dragonflies, names: ukNames);

  Future<ChecklistView> view(String id, [CountingRules counting = rules]) async =>
      (await checklists.watchView(id, counting).first)!;

  ChecklistEntry entry(ChecklistView view, String taxonId) =>
      view.entries.firstWhere((e) => e.id == taxonId);

  Future<String> logAt(String taxonId, Point where, {String? evidence}) => sightings.add(
    SightingDraft(
      recordedName: taxonId,
      taxonId: taxonId,
      observedAt: clock.now,
      latitude: where.lat,
      longitude: where.lng,
      evidence: evidence == null ? Evidence.seen : Evidence.parse(evidence),
    ),
  );

  group('downloading', () {
    test('makes a checklist of every species with research-grade records there', () async {
      final progress = <ChecklistProgress>[];
      final id = await checklists.create(
        place: norfolk,
        group: ChecklistGroups.dragonflies,
        names: ukNames,
        onProgress: progress.add,
      );
      final list = await view(id);
      expect(list.checklist.name, 'Dragonflies and damselflies of Norfolk');
      expect(list.checklist.placeLabel, 'Norfolk, England, GB');
      expect(list.checklist.placeAncestry, ',97391,6857,6858,30379,');
      expect(list.checklist.speciesCount, 35);
      expect(list.checklist.builtAt, isNotNull);
      expect(list.total, 35);
      expect(list.entries.first.taxon.commonName, 'Common Darter');
      expect(list.entries.first.records, greaterThan(list.entries.last.records));
      expect(
        progress.map((p) => p.stage),
        containsAllInOrder([ChecklistStage.species, ChecklistStage.details, ChecklistStage.saving]),
      );
      expect(progress.firstWhere((p) => p.total > 0).total, 35);
    });

    test("keeps the place's own establishment and statuses that apply there", () async {
      final list = await view(await makeDragonflies());
      expect(entry(list, blueDamselfly).species.establishment, 'native');
      expect(entry(list, blueDamselfly).introduced, isFalse);
      // Vulnerable on the European Red List, which covers Norfolk.
      expect(entry(list, brownHawker).statusLevel, 30);
      expect(entry(list, brownHawker).statusPlace, 'Europe');
      expect(entry(list, brownHawker).species.statusAuthority, 'IUCN');
      expect(entry(list, commonDarter).statusLevel, isNull);
    });

    test('leaves out a regional status when it cannot say where it applies', () async {
      final clients = fixtureClients(
        clock: clock,
        fixtures: [
          for (final fixture in allFixtures)
            if (fixture != 'inat/place_97391.json') fixture,
        ],
      );
      final taxa = TaxonRepository(db, clients.inat, clients.gbif, now: clock.call);
      final offlinePlaces = ChecklistRepository(db, clients.inat, taxa, sightings, now: clock.call);
      final id = await offlinePlaces.create(
        place: norfolk,
        group: ChecklistGroups.dragonflies,
        names: ukNames,
      );
      final list = await view(id);
      expect(entry(list, brownHawker).statusLevel, isNull);
      expect(entry(list, brownHawker).statusPlace, isNull);
    });

    test('groups species by family', () async {
      final list = await view(await makeDragonflies());
      expect(list.hasFamilies, isTrue);
      expect(entry(list, commonDarter).family?.scientificName, 'Libellulidae');
      expect(entry(list, azureDamselfly).family?.scientificName, 'Coenagrionidae');
    });

    test('finds openly licensed photos for species whose usual photo is not', () async {
      final list = await view(await makeDragonflies());
      for (final id in withoutOpenPhoto) {
        final photo = entry(list, 'inat:$id').photo;
        expect(photo, isNotNull, reason: 'inat:$id');
        expect(PhotoLicences.isAllowed(photo!.license), isTrue);
      }
      expect(list.entries.every((e) => e.photo != null), isTrue);
      // Each species is searched once.
      final searches = adapter.requests.where((r) => r.uri.path.startsWith('/v2/taxa/')).length;
      await checklists.findPhotos(list.checklist.id);
      expect(
        adapter.requests.where((r) => r.uri.path.startsWith('/v2/taxa/')),
        hasLength(searches),
      );
    });

    test("stores the place's boundary", () async {
      final list = await view(await makeDragonflies());
      expect(list.checklist.area, contains('Polygon'));
      expect(list.checklist.minLat, lessThan(norwich.lat));
      expect(list.checklist.maxLat, greaterThan(norwich.lat));
    });

    test('leaves nothing behind when the download fails', () async {
      adapter.offline = true;
      await expectLater(makeDragonflies(), throwsA(isA<DioException>()));
      expect(await checklists.watchAll().first, isEmpty);
    });

    test('keeps the list as it was when downloading it again fails', () async {
      final id = await makeDragonflies();
      adapter.offline = true;
      await expectLater(checklists.download(id, names: ukNames), throwsA(isA<DioException>()));
      expect((await view(id)).total, 35);
    });

    test('previews how many species a list would have', () async {
      expect(await checklists.previewTotal(norfolk, ChecklistGroups.dragonflies), 35);
    });
  });

  group('in season', () {
    test('nothing is in season in a month with no records', () async {
      final list = await view(await makeDragonflies());
      expect(list.checklist.seasonMonth, 12);
      expect(list.inSeason, 0);
    });

    test("compares each species' share of records in the month with the whole list's", () async {
      clock.now = DateTime.utc(2027, 9, 10, 12);
      final list = await view(await makeDragonflies());
      expect(list.checklist.seasonMonth, 9);
      expect(entry(list, commonDarter).inSeason, isTrue);
      expect(entry(list, commonDarter).species.seasonRecords, 272);
      expect(list.inSeason, inInclusiveRange(1, 17));
      final notRecorded = list.entries.where((e) => e.species.seasonRecords == 0);
      expect(notRecorded, isNotEmpty);
      expect(notRecorded.any((e) => e.inSeason), isFalse);
    });

    test('catches up when the month turns', () async {
      final id = await makeDragonflies();
      clock.now = DateTime.utc(2027, 9, 10, 12);
      await checklists.refreshSeason(id);
      final list = await view(id);
      expect(list.checklist.seasonMonth, 9);
      expect(entry(list, commonDarter).inSeason, isTrue);
    });
  });

  group('what you have seen', () {
    test('ticking a species off logs a sighting today in the place', () async {
      final id = await makeDragonflies();
      final checklist = (await checklists.checklist(id))!;
      final sightingId = await checklists.tick(checklist, commonDarter);

      final sighting = (await sightings.sighting(sightingId))!;
      expect(sighting.taxonId, commonDarter);
      expect(sighting.recordedName, 'Sympetrum striolatum');
      expect(sighting.recordedCommonName, 'Common Darter');
      expect(sighting.placeLabel, 'Norfolk, England, GB');
      expect(sighting.datePrecision, 'day');
      expect(sighting.latitude, isNull);

      final list = await view(id);
      expect(entry(list, commonDarter).seenHere, isTrue);
      expect(entry(list, commonDarter).onLifeList, isTrue);
      expect(list.seenHere, 1);

      final life = await LifeListRepository(db).watchEntries(rules).first;
      expect(life.map((e) => e.species.id), [commonDarter]);
    });

    test('a tick in a place within counts; a tick in a bigger place does not', () async {
      final id = await makeDragonflies();
      final inside = await logAt(ruddyDarter, (lat: 0, lng: 0));
      final outside = await logAt(azureDamselfly, (lat: 0, lng: 0));
      await db
          .into(db.sightingPlaces)
          .insert(
            SightingPlacesCompanion.insert(
              sightingId: inside,
              placeId: 999,
              placeAncestry: ',97391,6857,6858,30379,999,',
            ),
          );
      await db
          .into(db.sightingPlaces)
          .insert(
            SightingPlacesCompanion.insert(
              sightingId: outside,
              placeId: 6858,
              placeAncestry: ',97391,6857,6858,',
            ),
          );
      final list = await view(id);
      expect(entry(list, ruddyDarter).seenHere, isTrue);
      expect(entry(list, azureDamselfly).seenHere, isFalse);
      expect(entry(list, azureDamselfly).onLifeList, isTrue);
    });

    test('a sighting with coordinates counts where it falls inside the boundary', () async {
      final id = await makeDragonflies();
      await logAt(ruddyDarter, norwich);
      await logAt(azureDamselfly, cambridge);
      final list = await view(id);
      expect(entry(list, ruddyDarter).seenHere, isTrue);
      expect(entry(list, azureDamselfly).seenHere, isFalse);
      expect(entry(list, azureDamselfly).onLifeList, isTrue);
      expect((list.seenHere, list.onLifeList), (1, 2));
    });

    test('follows your counting rules', () async {
      final id = await makeDragonflies();
      await logAt(ruddyDarter, norwich, evidence: 'heard');
      expect(entry(await view(id), ruddyDarter).seenHere, isTrue);
      final strict = await view(id, const CountingRules(countHeardOnly: false));
      expect(entry(strict, ruddyDarter).seenHere, isFalse);
      expect(entry(strict, ruddyDarter).onLifeList, isFalse);
    });

    test('unticking deletes the ticked sighting, and restoring it undoes that', () async {
      final id = await makeDragonflies();
      final checklist = (await checklists.checklist(id))!;
      final sightingId = await checklists.tick(checklist, commonDarter);

      final result = await checklists.untick(checklist, commonDarter, rules);
      expect(result.removed, [sightingId]);
      expect(result.remaining, isEmpty);
      expect(entry(await view(id), commonDarter).seenHere, isFalse);

      await sightings.restore(sightingId);
      expect(entry(await view(id), commonDarter).seenHere, isTrue);
    });

    test('unticking leaves sightings recorded inside the boundary, and says so', () async {
      final id = await makeDragonflies();
      final checklist = (await checklists.checklist(id))!;
      final recorded = await logAt(commonDarter, norwich);
      final result = await checklists.untick(checklist, commonDarter, rules);
      expect(result.removed, isEmpty);
      expect(result.remaining, [recorded]);
      expect(entry(await view(id), commonDarter).seenHere, isTrue);
    });

    test('deleting a checklist keeps your sightings', () async {
      final id = await makeDragonflies();
      final checklist = (await checklists.checklist(id))!;
      await checklists.tick(checklist, commonDarter);
      await checklists.delete(id);
      expect(await checklists.watchAll().first, isEmpty);
      expect(await db.select(db.checklistSpecies).get(), isEmpty);
      final life = await LifeListRepository(db).watchEntries(rules).first;
      expect(life.single.species.id, commonDarter);
    });

    test('summaries count species and what you have seen', () async {
      final id = await makeDragonflies();
      final checklist = (await checklists.checklist(id))!;
      await checklists.tick(checklist, commonDarter);
      await logAt(azureDamselfly, cambridge);
      final summary = (await checklists.watchSummaries(rules).first).single;
      expect(summary.isBuilt, isTrue);
      expect((summary.total, summary.seenHere, summary.onLifeList), (35, 1, 2));
      expect(summary.cover?.taxonId, commonDarter);
    });

    test('updates as you tick', () async {
      final id = await makeDragonflies();
      final checklist = (await checklists.checklist(id))!;
      final seen = checklists.watchView(id, rules).map((v) => v!.seenHere);
      final expectation = expectLater(seen, emitsThrough(1));
      await checklists.tick(checklist, ruddyDarter);
      await expectation;
    });
  });

  group('places', () {
    test('around you: standard places smallest first, then a few community places', () async {
      final places = await checklists.placesAround(norwich.lat, norwich.lng);
      expect(places.take(4).map((p) => p.name), ['Norfolk', 'England', 'United Kingdom', 'Europe']);
      // Community places as big as the country, such as "Western
      // Palearctic", are left out.
      expect(places.skip(4).map((p) => p.name), ['Norwich City Council', 'VC-27 - East Norfolk']);
      expect(places.skip(4).every((p) => p.isCommunity), isTrue);
    });

    test('search puts places in your region first', () async {
      final places = await checklists.searchPlaces('Norfolk', nearPlaceId: 6857);
      expect(places.first.id, 30379);
      expect(places, hasLength(10));
    });

    test('names a checklist after its group and place, and can rename it', () async {
      final id = await makeDragonflies();
      await checklists.rename(id, '  Broads dragonflies ');
      expect((await checklists.checklist(id))!.name, 'Broads dragonflies');
      await checklists.rename(id, '   ');
      expect((await checklists.checklist(id))!.name, 'Broads dragonflies');
    });
  });

  test('offline search knows how often species on your checklists are recorded there', () async {
    await makeDragonflies();
    // A second list holding the same species keeps the larger count, not the sum.
    await db
        .into(db.checklists)
        .insert(
          ChecklistsCompanion.insert(
            id: 'other',
            name: 'Other',
            placeId: 1,
            placeName: 'Other',
            placeLabel: 'Other',
            placeAncestry: ',1,',
            groupTaxonId: 'inat:47792',
            groupLabel: 'Dragonflies',
            createdAt: 0,
            updatedAt: 0,
          ),
        );
    await db
        .into(db.checklistSpecies)
        .insert(
          ChecklistSpeciesCompanion.insert(
            checklistId: 'other',
            taxonId: commonDarter,
            recordCount: 3,
            seasonRecords: const Value(0),
          ),
        );
    final clients = fixtureClients(clock: clock);
    final search = SearchRepository(
      db,
      clients.inat,
      TaxonRepository(db, clients.inat, clients.gbif, now: clock.call),
    );
    final results = await search.searchLocal('darter');
    final darter = results.firstWhere((r) => r.taxon.id == commonDarter);
    expect(darter.localRecords, greaterThan(800));
    expect(results.every((r) => r.localRecords != null), isTrue);
  });
}
