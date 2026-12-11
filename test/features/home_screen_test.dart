import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/widgets/taxon_widgets.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';

import '../helpers/app.dart';
import '../helpers/tree.dart';

void main() {
  setUpAll(initializeDateFormatting);

  testApp('an empty list invites the first sighting', (app) async {
    expect(find.text('Start your list'), findsOneWidget);
    expect(find.text('Your first milestone is 10 species.'), findsOneWidget);
    // One way in: the Log sighting button.
    expect(find.text('Log sighting'), findsOneWidget);
    await app.tester.tap(find.text('Log sighting'));
    await app.tester.pumpAndSettle();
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
      expect(find.text('Lifer'), findsOneWidget);
      expect(find.text('Wednesday 9 December'), findsOneWidget);

      // The song thrush was new: the second species on the list, its name
      // set over its route through the tree, which ends on new ground.
      expect(find.text('Song Thrush'), findsWidgets);
      expect(find.bySemanticsLabel('Species Song Thrush, new ground'), findsOneWidget);
      expect(find.text('No. 2 on your list'), findsOneWidget);
      expect(find.text('Seen at Garden on Wednesday morning, 3\u00A0June.'), findsOneWidget);
      // The blackbird had already walked the thrushes' route: nothing new
      // above the species.
      expect(find.textContaining('for you:'), findsNothing);

      await app.scrollTo(find.text('8 more to reach 10 species.'));
      expect(find.textContaining('2 species', findRichText: true), findsOneWidget);
      expect(find.textContaining('2 new in 2026', findRichText: true), findsOneWidget);

      await app.scrollTo(find.text('Earlier sightings'));
      expect(find.text('Eurasian Blackbird'), findsNWidgets(2));
      // The first blackbird's tag; the second blackbird was not new, and
      // the thrush's own label gives its number.
      expect(find.widgetWithText(Tag, 'Lifer'), findsOneWidget);
    },
  );

  testApp(
    'the groups on your list stand as tabs that open the tree',
    seed: (db) async {
      await seedTaxa(db, {blackbirdLineage: 'Eurasian Blackbird', waterMintLineage: 'Water Mint'});
      final sightings = SightingRepository(db);
      await sightings.add(sightingOf(blackbird, at: DateTime(2026, 6)));
      await sightings.add(sightingOf(waterMint, at: DateTime(2026, 7)));
    },
    (app) async {
      final semantics = app.tester.ensureSemantics();
      expect(find.bySemanticsLabel('Birds, 1 species'), findsOneWidget);
      expect(find.bySemanticsLabel('Plants, 1 species'), findsOneWidget);

      // The rail takes the touch itself, and opens the tab under it.
      await app.tester.tap(find.bySemanticsLabel('Birds, 1 species'), warnIfMissed: false);
      await app.tester.pumpAndSettle();
      expect(
        app.router.routerDelegate.currentConfiguration.uri.toString(),
        Routes.treeAt('inat:${aves.$1}'),
      );
      semantics.dispose();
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
      expect(find.text('No. 1 on your list'), findsNothing);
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
      // A link set in the count's line, which a screen reader reads in full.
      final link = find.semantics.byLabel('1 sighting to identify');
      expect(link, findsOne);
      app.tester.semantics.tap(link);
      await app.tester.pumpAndSettle();
      expect(find.text('wren sp.'), findsOneWidget);
    },
  );

  testApp(
    "the link's touch target reaches into the space beneath its line",
    seed: (db) => SightingRepository(db).add(sightingOf(null)),
    (app) async {
      await app.scrollTo(find.text('Your life list'));
      final (:paragraph, :run) = _identifyRun(app);
      await app.tester.tapAt(paragraph.localToGlobal(run.bottomCenter + const Offset(0, 20)));
      await app.tester.pumpAndSettle();
      expect(find.text('Life list'), findsOneWidget);
    },
  );

  testApp(
    "the link's touch target stops at a touch height",
    seed: (db) => SightingRepository(db).add(sightingOf(null)),
    (app) async {
      await app.scrollTo(find.text('Your life list'));
      final (:paragraph, :run) = _identifyRun(app);
      await app.tester.tapAt(paragraph.localToGlobal(run.topCenter + const Offset(0, 52)));
      await app.tester.pumpAndSettle();
      expect(find.text('Life list'), findsNothing);
      expect(find.text('Your life list'), findsOneWidget);
    },
  );
}

({RenderParagraph paragraph, Rect run}) _identifyRun(TestApp app) {
  const suffix = '1\u00A0to\u00A0identify';
  final finder = find.byWidgetPredicate(
    (widget) =>
        widget is RichText &&
        widget.text.toPlainText(includeSemanticsLabels: false).endsWith(suffix),
  );
  final paragraph = app.tester.renderObject<RenderParagraph>(finder);
  final plain = paragraph.text.toPlainText(includeSemanticsLabels: false);
  final start = plain.length - suffix.length;
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: start, extentOffset: plain.length),
    boxHeightStyle: ui.BoxHeightStyle.max,
  );
  return (paragraph: paragraph, run: boxes.last.toRect());
}
