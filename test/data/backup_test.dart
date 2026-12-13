import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/backup_service.dart';
import 'package:lifer/data/repositories/checklist_repository.dart';
import 'package:lifer/data/repositories/life_list_repository.dart';
import 'package:lifer/data/repositories/settings_repository.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/data/repositories/taxon_repository.dart';
import 'package:lifer/domain/settings.dart';

import '../helpers/checklists.dart';
import '../helpers/fakes.dart';
import '../helpers/tree.dart';

void main() {
  late LiferDatabase db;
  late SightingRepository sightings;
  late BackupService backup;

  setUp(() async {
    db = memoryDatabase();
    sightings = SightingRepository(db);
    backup = BackupService(db, now: () => DateTime.utc(2026, 12, 9));
    await seedTaxa(db, {nominateLineage: 'Blackbird', songThrushLineage: 'Song Thrush'});
  });
  tearDown(() => db.close());

  group('CSV', () {
    test('has Darwin Core headers and one row per sighting', () async {
      await sightings.add(
        SightingDraft(
          taxonId: 'inat:12716',
          recordedName: 'Turdus merula',
          recordedCommonName: 'Blackbird',
          observedAt: DateTime(2026, 5, 4, 6, 15),
          latitude: 52.6219,
          longitude: 1.2392,
          accuracyM: 12.4,
          placeLabel: 'Garden, "the" back',
          individualCount: 2,
          notes: 'Singing, from the roof',
        ),
      );
      await sightings.add(sightingOf(null, at: DateTime(2026, 5, 5)));
      final deleted = await sightings.add(sightingOf(songThrush));
      await sightings.delete(deleted);

      final rows = Csv().decode(await backup.exportCsv());
      expect(rows.first, BackupService.csvColumns);
      expect(rows, hasLength(3), reason: 'header and two sightings; deleted ones are left out');

      final row = {for (var i = 0; i < rows.first.length; i++) '${rows.first[i]}': '${rows[1][i]}'};
      expect(row['scientificName'], 'Turdus merula');
      expect(row['vernacularName'], 'Blackbird');
      expect(row['taxonRank'], 'species');
      expect(row['eventDate'], startsWith('2026-05-04T06:15'));
      expect(row['decimalLatitude'], '52.6219');
      expect(row['coordinateUncertaintyInMeters'], '12');
      expect(row['individualCount'], '2');
      expect(row['locality'], 'Garden, "the" back');
      expect(row['occurrenceRemarks'], 'Singing, from the roof');
      expect(row['taxonID'], 'inat:12716');

      final unidentified = {
        for (var i = 0; i < rows.first.length; i++) '${rows.first[i]}': '${rows[2][i]}',
      };
      expect(unidentified['scientificName'], 'wren sp.');
      expect(unidentified['taxonID'], '');
    });

    test('dates honour the precision you recorded', () async {
      Future<String> dateFor(DatePrecision precision) async {
        final id = await sightings.add(
          SightingDraft(
            recordedName: 'x',
            observedAt: DateTime(2026, 5, 4, 6, 15),
            datePrecision: precision,
          ),
        );
        return BackupService.eventDate((await sightings.sighting(id))!);
      }

      expect(await dateFor(DatePrecision.year), '2026');
      expect(await dateFor(DatePrecision.month), '2026-05');
      expect(await dateFor(DatePrecision.day), '2026-05-04');
      expect(
        await dateFor(DatePrecision.minute),
        matches(RegExp(r'^2026-05-04T06:15[+-]\d\d:\d\d$')),
      );
    });
  });

  group('JSON backup', () {
    test('restores sightings, taxa and settings into an empty database', () async {
      await sightings.add(sightingOf(blackbirdNominate, place: 'Garden'));
      await sightings.add(sightingOf(songThrush, at: DateTime(2025, 3)));
      await SettingsRepository(db)
          .save(const AppSettings(regionPlaceId: 6718, rules: CountingRules(countCaptive: true)));

      // Through JSON text, as it would be saved to a file.
      final file = jsonEncode(await backup.exportJson());
      final restored = memoryDatabase();
      addTearDown(restored.close);

      final result = await BackupService(restored)
          .importJson(jsonDecode(file) as Map<String, dynamic>);

      expect(result.sightings, 2);
      final entries = await LifeListRepository(restored).watchEntries(const CountingRules()).first;
      expect(
        entries.map((e) => e.species.scientificName),
        unorderedEquals(['Turdus merula', 'Turdus philomelos']),
      );
      final settings = await SettingsRepository(restored).get();
      expect(settings.regionPlaceId, 6718);
      expect(settings.rules.countCaptive, isTrue);
      final ancestors = await restored.select(restored.taxonAncestors).get();
      expect(ancestors, isNotEmpty, reason: 'counts per group work offline after a restore');
    });

    test('restores checklists empty, and the place of each tick', () async {
      await seedDragonflies(db, ticked: [commonDarter]);
      final file = jsonEncode(await backup.exportJson());
      expect(BackupService.describe(jsonDecode(file)).checklists, 1);

      final restored = memoryDatabase();
      addTearDown(restored.close);
      final result = await BackupService(restored)
          .importJson(jsonDecode(file) as Map<String, dynamic>);
      expect(result.checklists, 1);
      final checklist = (await restored.select(restored.checklists).get()).single;
      expect(checklist.name, 'Dragonflies and damselflies of Norfolk');
      expect(checklist.builtAt, isNull, reason: 'its species are downloaded again');
      expect(checklist.area, isNotNull);

      // Downloaded again, the tick counts there, though it has no GPS fix.
      final clock = FakeClock(DateTime(2026, 12, 9, 12));
      final clients = fixtureClients(clock: clock);
      final taxa = TaxonRepository(restored, clients.inat, clients.gbif, now: clock.call);
      final checklists = ChecklistRepository(
        restored,
        clients.inat,
        taxa,
        SightingRepository(restored, now: clock.call),
        now: clock.call,
      );
      await checklists.download(checklist.id, names: ukNames);
      final view = (await checklists.watchView(checklist.id, const CountingRules()).first)!;
      expect(view.entries.firstWhere((e) => e.id == commonDarter).seenHere, isTrue);
      expect(view.seenHere, 1);

      final again = await BackupService(restored)
          .importJson(jsonDecode(file) as Map<String, dynamic>);
      expect(again.checklists, 0, reason: 'a checklist already on the phone is kept');
    });

    test('importing twice adds nothing new', () async {
      await sightings.add(sightingOf(blackbird));
      final json = await backup.exportJson();
      final again = await backup.importJson(jsonDecode(jsonEncode(json)) as Map<String, dynamic>);
      expect(again.sightings, 0);
      expect(await db.select(db.sightings).get(), hasLength(1));
    });

    test('refuses files that are not Lifer backups, or are from the future', () async {
      expect(
        () => backup.importJson({'format': 'something'}),
        throwsA(isA<BackupFormatException>()),
      );
      expect(
        () => backup.importJson({
          'format': BackupService.format,
          'formatVersion': BackupService.formatVersion + 1,
        }),
        throwsA(isA<BackupFormatException>()),
      );
    });
  });
}
