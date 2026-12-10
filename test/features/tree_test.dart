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
  await sightings.add(sightingOf(blackbird, at: DateTime(2026, 3, 14)));
  await sightings.add(sightingOf(songThrush, at: DateTime(2026, 4, 2)));
  // The latest lifer, and the first plant.
  await sightings.add(sightingOf(waterMint, at: DateTime(2026, 7, 9)));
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
    'your tree branches from Life to each species you have seen',
    location: Routes.tree,
    seed: _seed,
    (app) async {
      expect(find.text('Tree of life'), findsOneWidget);
      expect(
        find.text(
          'Your 3 species, and how they branch: 2 kingdoms, 2 classes, 2 orders and 2 families.',
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Life, 3 species of yours'), findsOneWidget);
      // Nothing else branches off between the animals and the thrushes:
      // one path runs down through a waymark for each.
      for (final group in [
        'Animals, kingdom Animalia',
        'Birds, class Aves',
        'Perching Birds, order Passeriformes',
        'Thrushes, family Turdidae',
      ]) {
        final row = find.bySemanticsLabel('$group, 2 species of yours');
        await app.scrollTo(row);
        expect(row, findsOneWidget);
      }
      // The water mint broke new ground from its kingdom down.
      for (final group in [
        'Plants, kingdom Plantae',
        'Dicots, class Magnoliopsida',
        'Mints, Plantains, Olives, and Allies, order Lamiales',
        'Mint Family, family Lamiaceae',
      ]) {
        final row = find.bySemanticsLabel('$group, 1 species of yours, new ground');
        await app.scrollTo(row);
        expect(row, findsOneWidget);
      }
      final lifer = find.bySemanticsLabel('Water Mint, Mentha aquatica, your latest lifer');
      await app.scrollTo(lifer);
      expect(lifer, findsOneWidget);
      expect(find.text('Eurasian Blackbird'), findsOneWidget);
      expect(find.text('Song Thrush'), findsOneWidget);
      expect(find.text('Water Mint'), findsOneWidget);
      // Most species first.
      expect(
        tester(app).getTopLeft(find.text('Song Thrush')).dy,
        lessThan(tester(app).getTopLeft(find.text('Water Mint')).dy),
      );
    },
  );

  testApp('folds a group away, and opens it again', location: Routes.tree, seed: _seed, (
    app,
  ) async {
    await app.tap(find.byTooltip('Collapse Thrushes'));
    expect(find.text('Eurasian Blackbird'), findsNothing);
    expect(find.text('Song Thrush'), findsNothing);
    expect(find.text('Water Mint'), findsOneWidget);

    await app.tap(find.byTooltip('Expand Thrushes'));
    expect(find.text('Eurasian Blackbird'), findsOneWidget);
  });

  testApp(
    'a group opens in All life, and a species opens its page',
    location: Routes.tree,
    seed: _seed,
    (app) async {
      // Each waymark opens its own group.
      await app.tap(find.bySemanticsLabel(RegExp('^Birds, class Aves')));
      expect(_location(app), '/tree/inat:${aves.$1}');
      app.router.pop();
      await app.tester.pumpAndSettle();

      await app.tap(find.bySemanticsLabel(RegExp('^Mint Family, family Lamiaceae')));
      expect(_location(app), '/tree/inat:${lamiaceae.$1}');
      app.router.pop();
      await app.tester.pumpAndSettle();

      await app.tap(find.text('Water Mint'));
      expect(_location(app), '/taxon/inat:${waterMint.$1}');
    },
  );

  testApp('an empty tree says how it grows', location: Routes.tree, (app) async {
    expect(find.text('Your tree starts with one species'), findsOneWidget);
    await app.tap(find.text('Explore all life'));
    expect(
      find.textContaining('of the 1,139,702 iNaturalist knows', findRichText: true),
      findsOneWidget,
    );
  });

  testApp(
    'All life lists the kingdoms with species seen of each total',
    location: Routes.tree,
    seed: _seed,
    (app) async {
      await app.tap(find.text('All life'));
      expect(find.text('Tree of life'), findsOneWidget);
      expect(
        find.textContaining('of the 1,139,702 iNaturalist knows', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('2 of 777,422'), findsOneWidget); // Animals
      expect(find.text('1 of 285,352'), findsOneWidget); // Plants
      expect(find.text('0 of 64,698'), findsOneWidget); // Fungi
      // Most seen first.
      expect(
        tester(app).getTopLeft(find.text('Animals')).dy,
        lessThan(tester(app).getTopLeft(find.text('Plants')).dy),
      );

      // The choice stays while you look around.
      await app.go(Routes.home);
      await app.go(Routes.tree);
      expect(
        find.textContaining('of the 1,139,702 iNaturalist knows', findRichText: true),
        findsOneWidget,
      );
      await app.tap(find.text('Your tree'));
      expect(find.bySemanticsLabel('Life, 3 species of yours'), findsOneWidget);
    },
  );

  testApp(
    'walks down from a kingdom, and back up by the path',
    location: Routes.tree,
    seed: _seed,
    (app) async {
      await app.tap(find.text('All life'));
      await app.tap(find.text('Animals'));
      expect(find.textContaining('Kingdom', findRichText: true), findsOneWidget);
      // Chordata's total comes with the list; the rest are fetched one by one.
      expect(find.text('2 of 79,672'), findsOneWidget);
      expect(find.text('Arthropods'), findsOneWidget);
      expect(find.text('Molluscs'), findsOneWidget);

      await app.go(Routes.treeAt('inat:${aves.$1}'));
      expect(find.text('2 of 6,679'), findsOneWidget); // Perching birds
      // Up by the route's first waymark.
      await app.tap(find.bySemanticsLabel('Kingdom Animals'));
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
