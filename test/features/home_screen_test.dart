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
    'counts species and marks each lifer among recent sightings',
    seed: (db) async {
      await seedTaxa(db, {
        blackbirdLineage: 'Eurasian Blackbird',
        songThrushLineage: 'Song Thrush',
      });
      final sightings = SightingRepository(db);
      await sightings.add(sightingOf(blackbird, at: DateTime(2026, 6)));
      await sightings.add(sightingOf(blackbird, at: DateTime(2026, 6, 2)));
      await sightings.add(sightingOf(songThrush, at: DateTime(2026, 6, 3), place: 'Garden'));
    },
    (app) async {
      expect(find.text('species seen'), findsOneWidget);
      expect(find.text('2'), findsWidgets);
      expect(find.text('Recent sightings'), findsOneWidget);
      expect(find.text('Eurasian Blackbird'), findsNWidgets(2));
      // The first blackbird and the song thrush were new; the second blackbird was not.
      expect(find.text('Lifer'), findsNWidgets(2));
      expect(find.textContaining('2nd sighting'), findsOneWidget);
      expect(find.textContaining('Garden'), findsOneWidget);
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
