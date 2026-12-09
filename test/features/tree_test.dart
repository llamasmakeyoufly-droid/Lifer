import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/features/tree/tree_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app.dart';
import '../helpers/tree.dart';

Future<void> _seed(LiferDatabase db) async {
  await seedTaxa(db, {
    blackbirdLineage: 'Eurasian Blackbird',
    songThrushLineage: 'Song Thrush',
    waterMintLineage: 'Water Mint',
  });
  final sightings = SightingRepository(db);
  await sightings.add(sightingOf(blackbird));
  await sightings.add(sightingOf(songThrush));
  await sightings.add(sightingOf(waterMint));
}

TaxonRow _group(String name, {String? common, int? total, int? observations}) => TaxonRow(
  id: 'inat:$name',
  source: 'inat',
  sourceId: name,
  scientificName: name,
  commonName: common,
  rank: 'order',
  rankLevel: 40,
  isActive: true,
  extinct: false,
  speciesTotal: total,
  observationsCount: observations,
  fetchedAt: 0,
);

void main() {
  setUpAll(initializeDateFormatting);

  group('sortMembers', () {
    final big = _group('Passeriformes', common: 'Perching Birds', total: 6679);
    final small = _group('Gaviiformes', common: 'Loons', total: 5);
    final unknown = _group('Opisthocomiformes', common: 'Hoatzins', observations: 4643);
    final members = [small, unknown, big];
    List<String> names(List<TaxonRow> rows) => [for (final row in rows) row.scientificName];

    test('most seen first, then the larger groups', () {
      final sorted = sortMembers(members, {small.id: 1}, TreeSort.mostSeen);
      expect(names(sorted), ['Gaviiformes', 'Passeriformes', 'Opisthocomiformes']);
    });

    test('A–Z by the name shown first', () {
      expect(names(sortMembers(members, {}, TreeSort.alphabetical)), [
        'Opisthocomiformes', // Hoatzins
        'Gaviiformes', // Loons
        'Passeriformes', // Perching Birds
      ]);
      expect(names(sortMembers(members, {}, TreeSort.alphabetical, scientificFirst: true)), [
        'Gaviiformes',
        'Opisthocomiformes',
        'Passeriformes',
      ]);
    });

    test('largest first, unknown totals last', () {
      expect(names(sortMembers(members, {small.id: 1}, TreeSort.largest)), [
        'Passeriformes',
        'Gaviiformes',
        'Opisthocomiformes',
      ]);
    });
  });

  testApp(
    'the root lists the kingdoms with species seen of each total',
    location: Routes.tree,
    seed: _seed,
    (app) async {
      expect(find.text('Tree of life'), findsOneWidget);
      expect(find.text('of 1,139,702 species seen'), findsOneWidget);
      expect(find.text('2 of 777,422'), findsOneWidget); // Animals
      expect(find.text('1 of 285,352'), findsOneWidget); // Plants
      expect(find.text('0 of 64,698'), findsOneWidget); // Fungi
      // Most seen first.
      expect(
        tester(app).getTopLeft(find.text('Animals')).dy,
        lessThan(tester(app).getTopLeft(find.text('Plants')).dy),
      );
    },
  );

  testApp(
    'walks down from a kingdom, and back up by the path',
    location: Routes.tree,
    seed: _seed,
    (app) async {
      await app.tap(find.text('Animals'));
      expect(find.textContaining('KINGDOM', findRichText: true), findsOneWidget);
      // Chordata's total comes with the list; the rest are fetched one by one.
      expect(find.text('2 of 79,672'), findsOneWidget);
      expect(find.text('Arthropods'), findsOneWidget);
      expect(find.text('Molluscs'), findsOneWidget);

      await app.go(Routes.treeAt('inat:${aves.$1}'));
      expect(find.text('2 of 6,679'), findsOneWidget); // Perching birds
      await app.tap(find.text('Animals'));
      expect(_location(app), '/tree/inat:${animalia.$1}');
    },
  );

  testApp(
    'sorts, and hides groups you have not seen',
    location: Routes.treeAt('inat:${aves.$1}'),
    seed: _seed,
    (app) async {
      final tester = app.tester;
      await tester.tap(find.text('Sort: Most seen'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(CheckedPopupMenuItem<TreeSort>, 'A–Z'));
      await tester.pumpAndSettle();
      expect(find.text('Sort: A–Z'), findsOneWidget);
      // "Bustards" comes before "Perching Birds".
      expect(find.text('Bustards'), findsOneWidget);
      expect(find.text('Perching Birds'), findsNothing);

      await tester.tap(find.text('Seen only'));
      await tester.pumpAndSettle();
      expect(find.text('Perching Birds'), findsOneWidget);
      expect(find.text('Bustards'), findsNothing);
      expect(find.text('Hiding 46 groups with nothing on your list.'), findsOneWidget);
    },
  );

  testApp(
    'a genus lists its species, from the phone when iNaturalist cannot be reached',
    location: Routes.treeAt('inat:${turdus.$1}'),
    seed: _seed,
    (app) async {
      expect(find.textContaining("Can't reach iNaturalist"), findsOneWidget);
      expect(find.text('Eurasian Blackbird'), findsOneWidget);
      expect(find.text('Song Thrush'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Song Thrush.*On your list')), findsOneWidget);

      await app.tap(find.text('Song Thrush'));
      expect(_location(app), '/taxon/inat:${songThrush.$1}');
    },
  );

  testApp(
    "a group that isn't saved, offline, offers to try again",
    location: Routes.treeAt('inat:47170'),
    (app) async {
      expect(find.text("Can't load this group"), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    },
  );
}

WidgetTester tester(TestApp app) => app.tester;

String _location(TestApp app) => Uri.decodeComponent(app.router.state.uri.path);
