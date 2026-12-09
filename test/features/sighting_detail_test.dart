import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';

import '../helpers/app.dart';
import '../helpers/tree.dart';

/// A Song Thrush in March (s1), then a Blackbird this morning (s2).
Future<void> _seed(LiferDatabase db) async {
  await seedTaxa(db, {blackbirdLineage: 'Eurasian Blackbird', songThrushLineage: 'Song Thrush'});
  final sightings = seedSightings(db);
  await sightings.add(sightingOf(songThrush, at: DateTime(2026, 3, 1, 7)));
  await sightings.add(
    sightingOf(
      blackbird,
      at: DateTime(2026, 12, 9, 8, 15),
      place: 'Garden',
      evidence: Evidence.heard,
      count: 3,
      notes: 'Singing from the holly.',
      location: (latitude: 52.62191, longitude: 1.23918, accuracy: 12),
    ),
  );
}

void main() {
  setUpAll(initializeDateFormatting);

  Future<SightingRow> stored(TestApp app, String id) =>
      (app.db.select(app.db.sightings)..where((s) => s.id.equals(id))).getSingle();

  testApp('shows everything you recorded', location: Routes.sighting('s2'), seed: _seed, (
    app,
  ) async {
    expect(find.text('Eurasian Blackbird'), findsOneWidget);
    expect(find.text('Lifer: species #2 on your list'), findsOneWidget);
    expect(find.text('Wednesday 9 December 2026, 08:15'), findsOneWidget);
    expect(find.text('Garden'), findsOneWidget);
    expect(find.text('52.6219° N, 1.2392° E\nAccurate to 12 m'), findsOneWidget);
    expect(find.text('Show on map'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Heard only'), findsOneWidget);
    expect(find.text('Wild'), findsOneWidget);
    await app.scrollTo(find.text('Logged on 9 Dec 2026'));
    expect(find.text('Singing from the holly.'), findsOneWidget);
    // Nothing has been renamed.
    expect(find.text('Recorded as'), findsNothing);
  });

  testApp(
    'a later sighting says which one it is',
    location: Routes.sighting('s3'),
    seed: (db) async {
      await _seed(db);
      await seedSightings(db).add(sightingOf(blackbird, at: DateTime(2026, 12, 9, 11)));
    },
    (app) async {
      expect(find.text('Your 2nd sighting of this species'), findsOneWidget);
      expect(find.textContaining('Lifer'), findsNothing);
      // Neither a place nor a count.
      expect(find.text('Not recorded'), findsNWidgets(2));
    },
  );

  testApp(
    "a sighting that doesn't count says why",
    location: Routes.sighting('s1'),
    seed: (db) async {
      await seedTaxa(db, {blackbirdLineage: 'Eurasian Blackbird'});
      await seedSightings(db).add(sightingOf(blackbird, isWild: false));
    },
    (app) async {
      expect(
        find.text("Captive and planted sightings don't count towards your list."),
        findsOneWidget,
      );
      expect(find.text('Captive or cultivated'), findsOneWidget);
      expect(find.textContaining('Lifer'), findsNothing);
    },
  );

  testApp('edit a sighting', location: Routes.sighting('s2'), seed: _seed, (app) async {
    await app.tester.tap(find.text('Edit sighting'));
    await app.tester.pumpAndSettle();
    expect(find.text('Save changes'), findsOneWidget);

    await app.tap(find.byTooltip('One more'));
    await app.tap(find.text('Save changes'));
    expect(find.text('Changes saved'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    final saved = await stored(app, 's2');
    expect(saved.individualCount, 4);
    expect(saved.notes, 'Singing from the holly.');
    expect(saved.recordedName, 'Turdus merula');
  });

  testApp(
    'editing keeps the name you recorded, even after a rename',
    location: Routes.sighting('s1'),
    seed: (db) async {
      await seedTaxa(db, {blackbirdLineage: 'Eurasian Blackbird'});
      await seedSightings(db).add(
        SightingDraft(
          taxonId: 'inat:${blackbird.$1}',
          recordedName: 'Merula merula',
          observedAt: DateTime(2026, 6, 1, 9, 30),
        ),
      );
    },
    (app) async {
      await app.scrollTo(find.text('Merula merula'));
      expect(find.text('Recorded as'), findsOneWidget);
      expect(find.text('The name has changed since you logged this.'), findsOneWidget);

      await app.tester.tap(find.text('Edit sighting'));
      await app.tester.pumpAndSettle();
      await app.tap(find.text('Heard only'));
      await app.tap(find.text('Save changes'));

      final saved = await stored(app, 's1');
      expect(saved.evidence, Evidence.heard.name);
      expect(saved.recordedName, 'Merula merula');
    },
  );

  testApp('delete a sighting, then undo', seed: _seed, (app) async {
    // From the latest sightings on the home screen.
    await app.tap(find.text('Today · Garden · Heard'));
    expect(find.text('Lifer: species #2 on your list'), findsOneWidget);

    await app.tester.tap(find.byTooltip('Delete sighting'));
    await app.tester.pumpAndSettle();
    expect(find.text('Deleted your sighting of Eurasian Blackbird'), findsOneWidget);
    expect(find.text('Your life list'), findsOneWidget);
    expect(find.text('Today · Garden · Heard'), findsNothing);
    expect((await stored(app, 's2')).deletedAt, isNotNull);

    await app.tester.tap(find.text('Undo'));
    await app.tester.pumpAndSettle();
    expect(find.text('Today · Garden · Heard'), findsOneWidget);
    expect((await stored(app, 's2')).deletedAt, isNull);
  });

  testApp(
    'identify a sighting saved without a name',
    location: Routes.sighting('s1'),
    seed: (db) => seedSightings(db).add(sightingOf(null)),
    (app) async {
      expect(find.text('wren sp.'), findsOneWidget);
      expect(find.text('TO IDENTIFY'), findsOneWidget);
      expect(
        find.text('Saved as unidentified. It joins your list once you choose a species.'),
        findsOneWidget,
      );

      await app.tester.tap(find.text('Identify'));
      await app.tester.pumpAndSettle();
      expect(find.text('Choose a species'), findsOneWidget);
      await app.type('blackbird');
      await app.tap(find.text('Eurasian Blackbird'));

      expect(find.text('Lifer! Eurasian Blackbird is species number 1.'), findsOneWidget);
      expect(find.text('Eurasian Blackbird'), findsOneWidget);
      expect(find.text('Lifer: species #1 on your list'), findsOneWidget);
      final saved = await stored(app, 's1');
      expect(saved.taxonId, 'inat:${blackbird.$1}');
      expect(saved.recordedName, 'Turdus merula');
    },
  );

  testApp(
    'a deleted sighting can be restored from its page',
    location: Routes.sighting('s1'),
    seed: (db) async {
      final sightings = seedSightings(db);
      await sightings.add(sightingOf(null));
      await sightings.delete('s1');
    },
    (app) async {
      expect(find.text('This sighting was deleted'), findsOneWidget);
      await app.tester.tap(find.text('Restore it'));
      await app.tester.pumpAndSettle();
      expect(find.text('wren sp.'), findsOneWidget);
    },
  );

  testApp("a sighting that isn't there says so", location: Routes.sighting('nope'), (app) async {
    expect(find.text("This sighting isn't on this phone"), findsOneWidget);
  });
}
