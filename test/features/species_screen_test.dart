import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';

import '../helpers/app.dart';
import '../helpers/tree.dart';

void main() {
  setUpAll(initializeDateFormatting);

  testApp(
    'shows your sightings, then the details fetched from iNaturalist',
    location: Routes.taxon('inat:${blackbird.$1}'),
    seed: (db) async {
      await seedTaxa(db, {blackbirdLineage: 'Eurasian Blackbird'});
      await SightingRepository(db).add(sightingOf(blackbird, place: 'Garden'));
    },
    (app) async {
      expect(find.text('Eurasian Blackbird'), findsWidgets);
      expect(find.text('1 sighting'), findsOneWidget);
      // From the full record: conservation status, native range, subspecies.
      expect(find.text('Least Concern'), findsOneWidget);
      expect(find.text('Native to the United Kingdom'), findsOneWidget);
      expect(find.textContaining('7 subspecies'), findsOneWidget);
      expect(app.adapter.requests.map((r) => r.uri.path), contains('/v1/taxa/12716'));

      await app.scrollTo(find.text('Your sightings'));
      expect(find.textContaining('Seen once, on'), findsOneWidget);

      // When it is about in your region, from its records month by month.
      await app.scrollTo(find.text('In the United Kingdom'));
      expect(
        find.text('32,912 research-grade records in the United Kingdom on iNaturalist.'),
        findsOneWidget,
      );
      await app.scrollTo(find.text('Recorded all year, most often in April.'));
      expect(find.bySemanticsLabel(RegExp(r'^April, 7,011 records$')), findsOneWidget);
      expect(
        app.adapter.requests.map((r) => r.uri.queryParameters),
        contains(containsPair('place_id', '6857')),
      );

      // Where in the world it is recorded, from GBIF's map of the Catalogue
      // of Life species.
      await app.scrollTo(find.text("Where it's recorded"));
      await app.scrollTo(find.textContaining('14,616,233 records with a location on GBIF.'));
      expect(find.textContaining('© OpenStreetMap contributors'), findsOneWidget);

      await app.scrollTo(find.text('Where it sits in the tree'));
      expect(find.textContaining('Turdidae', findRichText: true), findsOneWidget);
      await app.scrollTo(find.text('About'));
      expect(find.textContaining('true thrush'), findsOneWidget);
    },
  );

  testApp(
    'a species you have not seen offers to log it',
    location: Routes.taxon('inat:${blackbird.$1}'),
    seed: (db) => seedTaxa(db, {blackbirdLineage: 'Eurasian Blackbird'}),
    (app) async {
      expect(find.text('Not seen yet'), findsOneWidget);
      await app.tap(find.text('Log sighting'));
      expect(find.text('New sighting'), findsOneWidget);
      expect(find.text('New lifer: species #1 on your list'), findsOneWidget);
    },
  );

  testApp(
    'a higher taxon counts the species seen beneath it',
    location: Routes.taxon('inat:${turdus.$1}'),
    seed: (db) async {
      await seedTaxa(db, {
        blackbirdLineage: 'Eurasian Blackbird',
        songThrushLineage: 'Song Thrush',
      });
      final sightings = SightingRepository(db);
      await sightings.add(sightingOf(blackbird));
      await sightings.add(sightingOf(songThrush));
    },
    (app) async {
      expect(find.text('Turdus'), findsWidgets);
      expect(find.text('2 species seen'), findsOneWidget);
    },
  );
}
