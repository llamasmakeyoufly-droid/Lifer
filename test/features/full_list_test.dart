import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';

import '../helpers/app.dart';
import '../helpers/tree.dart';

Future<void> _seed(LiferDatabase db) async {
  await seedTaxa(db, {
    blackbirdLineage: 'Eurasian Blackbird',
    songThrushLineage: 'Song Thrush',
    waterMintLineage: 'Water Mint',
  });
  final sightings = SightingRepository(db);
  await sightings.add(sightingOf(blackbird, at: DateTime(2026, 3)));
  await sightings.add(sightingOf(blackbird, at: DateTime(2026, 5)));
  await sightings.add(sightingOf(songThrush, at: DateTime(2026, 4)));
  await sightings.add(sightingOf(waterMint, at: DateTime(2026, 7)));
  await sightings.add(sightingOf(null, at: DateTime(2026, 8)));
}

void main() {
  setUpAll(initializeDateFormatting);

  testApp('lists every species, newest lifer first', location: Routes.list(), seed: _seed, (
    app,
  ) async {
    expect(find.text('3 species, newest lifers first'), findsOneWidget);
    expect(find.textContaining(', 2 sightings'), findsOneWidget);
    final mint = app.tester.getTopLeft(find.text('Water Mint'));
    final blackbird = app.tester.getTopLeft(find.text('Eurasian Blackbird'));
    expect(mint.dy, lessThan(blackbird.dy));

    await app.tester.tap(find.byTooltip('Show as a grid'));
    await app.tester.pumpAndSettle();
    expect(find.byTooltip('Show as a list'), findsOneWidget);
    expect(find.text('Water Mint'), findsOneWidget);
  });

  testApp('filters by name and by group', location: Routes.list(), seed: _seed, (app) async {
    await app.type('thrush');
    expect(find.text('Song Thrush'), findsOneWidget);
    expect(find.text('Eurasian Blackbird'), findsNothing);
    expect(find.text('Showing 1 of 3, newest lifers first'), findsOneWidget);

    await app.type('');
    await app.tester.tap(find.text('Plants 1', findRichText: true));
    await app.tester.pumpAndSettle();
    expect(find.text('Water Mint'), findsOneWidget);
    expect(find.text('Song Thrush'), findsNothing);
  });

  testApp(
    'the group from the home screen opens pre-selected',
    location: Routes.list(group: 'unidentified'),
    seed: _seed,
    (app) async {
      expect(find.text('wren sp.'), findsOneWidget);
      expect(find.text('Song Thrush'), findsNothing);
    },
  );
}
