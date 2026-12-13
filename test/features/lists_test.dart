import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/data/db/database.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app.dart';
import '../helpers/checklists.dart';

/// The tick box for [name] on a checklist.
Finder _box(String name) =>
    find.byWidgetPredicate((w) => w is Checkbox && w.semanticLabel == 'Seen $name here');

bool _ticked(WidgetTester tester, String name) => tester.widget<Checkbox>(_box(name)).value!;

/// Taps [finder] where it is, scrolling only when it is out of sight
/// ([TestApp.tap] always scrolls it to the top).
Future<void> _press(WidgetTester tester, Finder finder) async {
  if (finder.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<List<SightingRow>> _sightings(LiferDatabase db) =>
    (db.select(db.sightings)..orderBy([(s) => OrderingTerm.asc(s.createdAt)])).get();

void main() {
  setUpAll(initializeDateFormatting);

  testApp('the Lists tab explains checklists until you make one', location: Routes.lists, (
    app,
  ) async {
    expect(find.text('How checklists work'), findsOneWidget);
    expect(find.text('New checklist'), findsOneWidget);
  });

  testApp(
    'makes a checklist of a place you search for, and downloads its species',
    location: Routes.lists,
    (app) async {
      await app.tester.tap(find.text('New checklist'));
      await app.tester.pumpAndSettle();
      expect(find.text('Make checklist'), findsOneWidget);

      // Places in your region (the United Kingdom) come first.
      await app.type('Norfolk');
      final norfolkRow = find.text('County · Norfolk, England, GB');
      expect(
        app.tester.getTopLeft(norfolkRow).dy,
        lessThan(app.tester.getTopLeft(find.text('Country')).dy),
      );
      await _press(app.tester, norfolkRow);
      expect(find.text('Change'), findsOneWidget);

      await _press(app.tester, find.text('Dragonflies and damselflies'));
      await app.scrollTo(find.text('Dragonflies and damselflies of Norfolk'));
      expect(find.text('35 species recorded in Norfolk', findRichText: true), findsOneWidget);

      await app.tester.tap(find.text('Make checklist'));
      await app.tester.pumpAndSettle();
      expect(find.text('0 of 35 seen here'), findsOneWidget);
      expect(find.text('Common Darter'), findsOneWidget);
      expect(find.text('35 species'), findsOneWidget);

      // Back on the tab, the list waits with its numbers.
      await app.tester.tap(find.byType(BackButton));
      await app.tester.pumpAndSettle();
      expect(find.text('Dragonflies and damselflies of Norfolk'), findsOneWidget);
      expect(find.text('0 of 35 seen here'), findsOneWidget);
    },
  );

  testApp('finds the places around you', location: Routes.newChecklist, (app) async {
    await app.tester.tap(find.text('Places around me'));
    await app.tester.pumpAndSettle();
    for (final place in [
      'Norfolk',
      'England',
      'United Kingdom',
      'Europe',
      'VC-27 - East Norfolk',
    ]) {
      expect(find.text(place), findsOneWidget);
    }
    expect(find.text('Western Palearctic'), findsNothing);

    app.locator.fix = null;
    await app.tester.tap(find.text('Places around me'));
    await app.tester.pumpAndSettle();
    expect(
      find.text('Location services are turned off. You can search for a place instead.'),
      findsOneWidget,
    );
  });

  testApp(
    'says so when iNaturalist cannot be reached, and keeps your choices',
    location: Routes.newChecklist,
    (app) async {
      await app.type('Norfolk');
      await _press(app.tester, find.text('County · Norfolk, England, GB'));
      await _press(app.tester, find.text('Butterflies'));
      app.adapter.offline = true;
      await app.tester.tap(find.text('Make checklist'));
      await app.tester.pumpAndSettle();
      expect(
        find.text("Couldn't reach iNaturalist. Check your connection and try again."),
        findsOneWidget,
      );
      await app.scrollTo(find.text('Butterflies of Norfolk'));
      expect(find.text('Butterflies of Norfolk'), findsOneWidget);
      expect(await app.db.select(app.db.checklists).get(), isEmpty);
    },
  );

  testApp(
    'ticking a species off logs a sighting there, and puts it on your life list',
    location: Routes.checklist(dragonfliesId),
    seed: seedDragonflies,
    (app) async {
      expect(find.text('0 of 35 seen here'), findsOneWidget);
      expect(_ticked(app.tester, 'Common Darter'), isFalse);

      await app.tester.tap(_box('Common Darter'));
      await app.tester.pumpAndSettle();
      expect(find.text('Common Darter is new to your life list'), findsOneWidget);
      expect(_ticked(app.tester, 'Common Darter'), isTrue);
      expect(find.text('1 of 35 seen here'), findsOneWidget);
      final sighting = (await _sightings(app.db)).single;
      expect(sighting.taxonId, commonDarter);
      expect(sighting.placeLabel, 'Norfolk, England, GB');
      expect(sighting.datePrecision, 'day');
      expect(DateTime.fromMillisecondsSinceEpoch(sighting.observedAt), DateTime(2026, 12, 9, 12));

      // Unticking deletes the tick, and Undo brings it back.
      await app.tester.tap(_box('Common Darter'));
      await app.tester.pumpAndSettle();
      expect(find.text('Unticked Common Darter'), findsOneWidget);
      expect(_ticked(app.tester, 'Common Darter'), isFalse);
      expect(find.text('0 of 35 seen here'), findsOneWidget);

      await app.tester.tap(find.text('Undo'));
      await app.tester.pumpAndSettle();
      expect(_ticked(app.tester, 'Common Darter'), isTrue);
      expect((await _sightings(app.db)).single.deletedAt, isNull);
    },
  );

  testApp(
    'shows what you still have to find, what you have seen, and matches names',
    location: Routes.checklist(dragonfliesId),
    seed: (db) => seedDragonflies(db, ticked: [commonDarter]),
    (app) async {
      await _press(app.tester, find.text('To find 34', findRichText: true));
      expect(find.text('Common Darter'), findsNothing);
      expect(find.text('Showing 34 of 35'), findsOneWidget);

      await _press(app.tester, find.text('Seen here 1', findRichText: true));
      expect(find.text('Common Darter'), findsOneWidget);
      expect(find.text('Showing 1 of 35'), findsOneWidget);

      await _press(app.tester, find.text('All 35', findRichText: true));
      await app.type('azure');
      expect(find.text('Azure Damselfly'), findsOneWidget);
      expect(find.text('Common Darter'), findsNothing);
    },
  );

  testApp(
    'dates ticks with only a year when catching up on old sightings',
    location: Routes.checklist(dragonfliesId),
    seed: seedDragonflies,
    (app) async {
      await app.tester.tap(find.byTooltip('More'));
      await app.tester.pumpAndSettle();
      await app.tester.tap(find.text('Date new ticks'));
      await app.tester.pumpAndSettle();
      await app.tester.tap(find.text('In a year'));
      await app.tester.pumpAndSettle();
      await app.tester.tap(find.text('2024'));
      await app.tester.pumpAndSettle();
      expect(find.text('New ticks are dated 2024'), findsOneWidget);

      await app.tester.tap(_box('Common Darter'));
      await app.tester.pumpAndSettle();
      final sighting = (await _sightings(app.db)).single;
      expect(sighting.datePrecision, 'year');
      expect(DateTime.fromMillisecondsSinceEpoch(sighting.observedAt).year, 2024);

      await app.tester.tap(find.text('Use today'));
      await app.tester.pumpAndSettle();
      expect(find.textContaining('New ticks are dated'), findsNothing);
    },
  );

  testApp(
    "a species' page tells you about it in the checklist's place",
    location: Routes.checklist(dragonfliesId),
    seed: (db) => seedDragonflies(db, ticked: [commonDarter]),
    (app) async {
      await _press(app.tester, find.text('Common Darter'));
      await app.scrollTo(find.text('Your sightings'));
      expect(find.text('Seen once, today.'), findsOneWidget);
      await app.scrollTo(find.text('In Norfolk'));
      expect(find.text('856 research-grade records in Norfolk on iNaturalist.'), findsOneWidget);
      await app.scrollTo(find.text('Recorded from June to November, most often in September.'));
      expect(find.bySemanticsLabel(RegExp(r'^September, 272 records$')), findsOneWidget);
      expect(
        app.adapter.requests.map((r) => r.uri.queryParameters),
        contains(containsPair('place_id', '30379')),
      );
    },
  );

  testApp(
    "without the months, a species' page still has what the checklist knows",
    location: Routes.checklist(dragonfliesId),
    seed: seedDragonflies,
    (app) async {
      // There are no records of Brown Hawkers by month in the fixtures, as
      // when you are offline.
      await app.type('brown hawker');
      await _press(app.tester, find.text('Brown Hawker'));
      await app.scrollTo(find.text('In Norfolk'));
      expect(find.text('76 research-grade records in Norfolk on iNaturalist.'), findsOneWidget);
      expect(find.text('Vulnerable in Europe, IUCN'), findsOneWidget);
      expect(find.text('Through the year'), findsNothing);
    },
  );

  testApp(
    'deleting a checklist keeps the species you ticked off',
    location: Routes.checklist(dragonfliesId),
    seed: (db) => seedDragonflies(db, ticked: [commonDarter]),
    (app) async {
      await app.tester.tap(find.byTooltip('More'));
      await app.tester.pumpAndSettle();
      await app.tester.tap(find.text('Delete'));
      await app.tester.pumpAndSettle();
      await app.tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await app.tester.pumpAndSettle();
      expect(find.text('How checklists work'), findsOneWidget);
      expect(await app.db.select(app.db.checklists).get(), isEmpty);
      expect((await _sightings(app.db)).single.deletedAt, isNull);
    },
  );
}
