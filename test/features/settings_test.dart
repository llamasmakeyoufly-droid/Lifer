import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/settings_repository.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app.dart';
import '../helpers/tree.dart';

/// A Blackbird you heard and a Song Thrush you saw.
Future<void> _seed(LiferDatabase db) async {
  await seedTaxa(db, {blackbirdLineage: 'Eurasian Blackbird', songThrushLineage: 'Song Thrush'});
  final sightings = seedSightings(db);
  await sightings.add(sightingOf(blackbird, place: 'Garden', evidence: Evidence.heard));
  await sightings.add(sightingOf(songThrush, at: DateTime(2026, 7, 4, 6, 30)));
}

void main() {
  setUpAll(initializeDateFormatting);

  /// Your list under the rules saved now, straight from the database.
  Future<List<String>> listed(TestApp app) async {
    final rules = (await SettingsRepository(app.db).get()).rules;
    final rows = await app.db
        .lifeListEntries(
          countHeard: rules.countHeardOnly,
          countCaptive: rules.countCaptive,
          countHybrids: rules.countHybrids,
        )
        .get();
    return [for (final row in rows) row.t.scientificName]..sort();
  }

  testApp('opens from the Profile tab', seed: _seed, (app) async {
    await app.tester.tap(find.text('Profile'));
    await app.tester.pumpAndSettle();
    expect(find.text('Your settings and your data, all kept on this phone.'), findsOneWidget);
    expect(find.text('United Kingdom'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });

  testApp(
    'changing the region asks iNaturalist for that region’s names',
    location: Routes.profile,
    seed: _seed,
    (app) async {
      await app.tap(find.text('Region'));
      await app.tester.tap(find.text('Ireland'));
      await app.tester.pumpAndSettle();

      expect(find.text('Ireland'), findsOneWidget);
      expect((await SettingsRepository(app.db).get()).regionPlaceId, 6718);
      // Your list's names are fetched again, for Ireland.
      final asked = [
        for (final request in app.adapter.requests)
          request.uri.queryParameters['preferred_place_id'],
      ];
      expect(asked, contains('6718'));
      await app.scrollTo(find.text('Taxonomy updates'));
      expect(find.text('Checked today'), findsOneWidget);
    },
  );

  testApp('the language of common names can change', location: Routes.profile, seed: _seed, (
    app,
  ) async {
    await app.tap(find.text('Language of common names'));
    await app.tester.scrollUntilVisible(
      find.text('Svenska'),
      100,
      scrollable: find.descendant(of: find.byType(Dialog), matching: find.byType(Scrollable)),
    );
    await app.tester.tap(find.text('Svenska'));
    await app.tester.pumpAndSettle();
    expect(find.text('Svenska'), findsOneWidget);
    expect((await SettingsRepository(app.db).get()).nameLocale, 'sv');
  });

  testApp('counting rules change what your list counts', location: Routes.profile, seed: _seed, (
    app,
  ) async {
    expect(await listed(app), ['Turdus merula', 'Turdus philomelos']);

    await app.tap(find.text('Heard-only sightings'));
    expect(await listed(app), ['Turdus philomelos']);

    await app.tap(find.text('Heard-only sightings'));
    expect(await listed(app), hasLength(2));
  });

  testApp('the theme can be set to dark', location: Routes.profile, (app) async {
    await app.tap(find.text('Dark'));
    final element = app.tester.element(find.text('Profile').first);
    expect(Theme.of(element).brightness, Brightness.dark);
    expect(app.container.read(settingsProvider).theme.name, 'dark');
  });

  testApp('export a spreadsheet', location: Routes.profile, seed: _seed, (app) async {
    await app.tap(find.text('Export a spreadsheet'));
    final file = app.files.shared.single;
    expect(file.name, 'lifer-sightings-2026-12-09.csv');
    expect(file.mimeType, 'text/csv');
    final lines = file.contents.trim().split('\n');
    expect(lines, hasLength(3));
    expect(lines.first, startsWith('occurrenceID,scientificName,vernacularName'));
    expect(lines[1], contains('Turdus merula'));
  });

  testApp('back up, then restore on an empty phone', location: Routes.profile, seed: _seed, (
    app,
  ) async {
    await app.tap(find.text('Back up'));
    final backup = app.files.shared.single;
    expect(backup.name, 'lifer-backup-2026-12-09.json');

    // As if on a new phone.
    await app.db.delete(app.db.sightings).go();
    expect(await listed(app), isEmpty);

    app.files.picked = utf8.encode(backup.contents);
    await app.tap(find.text('Restore a backup'));
    expect(find.text('Restore this backup?'), findsOneWidget);
    expect(find.textContaining('It holds 2 sightings, saved on 9 Dec 2026.'), findsOneWidget);
    await app.tester.tap(find.text('Restore'));
    await app.tester.pumpAndSettle();

    expect(find.text('Restored 2 sightings.'), findsOneWidget);
    expect(await listed(app), hasLength(2));
  });

  testApp('restoring something else says it is not a backup', location: Routes.profile, (
    app,
  ) async {
    app.files.picked = utf8.encode('occurrenceID,scientificName\n');
    await app.tap(find.text('Restore a backup'));
    expect(find.text("This file isn't a Lifer backup."), findsOneWidget);
    expect(find.text('Restore this backup?'), findsNothing);
  });

  testApp('sources and credits', location: Routes.profile, (app) async {
    await app.tap(find.text('Sources and credits'));
    expect(find.text('iNaturalist'), findsOneWidget);
    expect(find.text('Terms of use'), findsOneWidget);
    await app.scrollTo(find.text('Their licences'));
    expect(find.text('Open-source software'), findsOneWidget);
  });
}
