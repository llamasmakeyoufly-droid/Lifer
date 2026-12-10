import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';

import '../helpers/app.dart';
import '../helpers/tree.dart';

void main() {
  setUpAll(initializeDateFormatting);

  testApp('an empty list invites the first sighting', (app) async {
    expect(find.text('Start your list'), findsOneWidget);
    await app.tap(find.text('Log a sighting'));
    expect(find.text('What did you see?'), findsOneWidget);
  });

  testApp(
    'leads with the latest sighting, then your list and the sightings before it',
    seed: (db) async {
      await seedTaxa(db, {
        blackbirdLineage: 'Eurasian Blackbird',
        songThrushLineage: 'Song Thrush',
      });
      final sightings = SightingRepository(db);
      await sightings.add(sightingOf(blackbird, at: DateTime(2026, 6)));
      await sightings.add(sightingOf(blackbird, at: DateTime(2026, 6, 2)));
      await sightings.add(sightingOf(songThrush, at: DateTime(2026, 6, 3, 7, 30), place: 'Garden'));
    },
    (app) async {
      expect(find.text('Good afternoon'), findsOneWidget);
      expect(find.text('Wednesday 9 December'), findsOneWidget);

      // The song thrush was new: the second species on the list.
      expect(find.text('Latest sighting'), findsOneWidget);
      expect(find.text('Song Thrush'), findsOneWidget);
      expect(find.text('No. 2'), findsOneWidget);
      expect(find.text('Seen at Garden on Wednesday morning, 3\u00A0June.'), findsOneWidget);

      await app.scrollTo(find.text('8 more to reach 10 species.'));
      expect(find.text('species seen'), findsOneWidget);
      expect(find.text('2 new in 2026'), findsOneWidget);
      expect(find.text('Animals 2'), findsOneWidget);

      await app.scrollTo(find.text('Earlier sightings'));
      expect(find.text('Eurasian Blackbird'), findsNWidgets(2));
      // The thrush's label, and the first blackbird's tag; the second
      // blackbird was not new.
      expect(find.text('Lifer'), findsNWidgets(2));
    },
  );

  testApp(
    'a sighting of a species already on the list says which one it is',
    seed: (db) async {
      await seedTaxa(db, {blackbirdLineage: 'Eurasian Blackbird'});
      final sightings = SightingRepository(db);
      await sightings.add(sightingOf(blackbird, at: DateTime(2026, 6)));
      await sightings.add(sightingOf(blackbird, at: DateTime(2026, 6, 2), count: 3));
    },
    (app) async {
      expect(find.text('Three birds seen early on Tuesday morning, 2\u00A0June.'), findsOneWidget);
      expect(find.text('Your 2nd sighting of this species'), findsOneWidget);
      expect(find.text('No. 1'), findsNothing);
    },
  );

  testApp(
    'opens the latest sighting, and the whole list',
    seed: (db) async {
      await seedTaxa(db, {blackbirdLineage: 'Eurasian Blackbird'});
      await SightingRepository(db).add(sightingOf(blackbird, place: 'Garden'));
    },
    (app) async {
      await app.tap(find.text('Eurasian Blackbird'));
      expect(find.textContaining('Logged on'), findsOneWidget);
      app.router.pop();
      await app.tester.pumpAndSettle();
      await app.tap(find.text('See your list'));
      expect(find.text('Life list'), findsOneWidget);
    },
  );

  testApp(
    'points to sightings still waiting for a name',
    seed: (db) => SightingRepository(db).add(sightingOf(null)),
    (app) async {
      expect(find.text('1 sighting is waiting for a name'), findsOneWidget);
      await app.tap(find.text('1 sighting is waiting for a name'));
      expect(find.text('wren sp.'), findsOneWidget);
    },
  );
}
