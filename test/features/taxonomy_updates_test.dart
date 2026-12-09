import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/domain/taxonomy_changes.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app.dart';
import '../helpers/wrens.dart';

void main() {
  setUpAll(initializeDateFormatting);

  Future<SightingRow> stored(TestApp app, String id) =>
      (app.db.select(app.db.sightings)..where((s) => s.id.equals(id))).getSingle();

  /// Checks now, as the button does, and waits for the result.
  Future<void> checkNow(TestApp app) async {
    await app.tester.tap(find.text('Check now'));
    await app.tester.pumpAndSettle();
  }

  testApp('nothing to show before the first check', location: Routes.updates, (app) async {
    expect(find.text('Not checked yet'), findsOneWidget);
    expect(find.text('Nothing has changed on your list yet.'), findsOneWidget);
    expect(find.text('Waiting for you'), findsNothing);
  });

  testApp(
    'a check applies the rename and asks about the split',
    location: Routes.updates,
    seed: seedWrens,
    (app) async {
      await checkNow(app);
      expect(find.text('1 change applied, 1 waiting for you'), findsOneWidget);
      expect(find.text('Checked today'), findsOneWidget);

      // The rename happened by itself.
      expect((await stored(app, 's1')).taxonId, 'inat:1720028');
      await app.scrollTo(find.text('Recent changes'));
      expect(
        find.text('Troglodytes troglodytes is now Nannus troglodytes', findRichText: true),
        findsOneWidget,
      );

      // The split waits, with the three species it became.
      await app.scrollTo(find.text('Winter Wren has been split'));
      expect(find.textContaining('now treats it as 3 species'), findsOneWidget);
      expect(find.text('Pacific Wren'), findsOneWidget);
      expect(find.textContaining('Nannus hiemalis', findRichText: true), findsOneWidget);
      expect((await stored(app, 's2')).taxonId, 'inat:7547');
    },
  );

  testApp(
    'choose a species for each sighting of a split',
    location: Routes.updates,
    seed: seedWrens,
    (app) async {
      await checkNow(app);
      await app.scrollTo(find.text('Save choices'));

      // Vancouver Island: Pacific Wren. Ohio: Winter Wren. (The menus, not
      // their "Choose" hints, which let taps through to the menu.)
      final menus = find.byType(DropdownButton<String>);
      expect(find.text('Choose'), findsNWidgets(2));
      await app.tester.tap(menus.first);
      await app.tester.pumpAndSettle();
      await app.tester.tap(find.text('Pacific Wren (Nannus pacificus)').last);
      await app.tester.pumpAndSettle();
      await app.tester.tap(menus.last);
      await app.tester.pumpAndSettle();
      await app.tester.tap(find.text('Winter Wren (Nannus hiemalis)').last);
      await app.tester.pumpAndSettle();

      await app.tap(find.text('Save choices'));
      expect(find.text('Moved 2 sightings.'), findsOneWidget);
      expect(find.text('Waiting for you'), findsNothing);
      expect((await stored(app, 's2')).taxonId, 'inat:1720021');
      expect((await stored(app, 's3')).taxonId, 'inat:1720022');
      // What you recorded stays.
      expect((await stored(app, 's2')).recordedName, 'Troglodytes troglodytes');
      await app.scrollTo(
        find.text('Troglodytes troglodytes split: you chose for each sighting', findRichText: true),
      );
    },
  );

  testApp('the same species for all, in one tap', location: Routes.updates, seed: seedWrens, (
    app,
  ) async {
    await checkNow(app);
    await app.tap(find.widgetWithText(ActionChip, 'All: Winter Wren'));
    await app.tap(find.text('Save choices'));
    expect((await stored(app, 's2')).taxonId, 'inat:1720022');
    expect((await stored(app, 's3')).taxonId, 'inat:1720022');
  });

  testApp('keep the old name', location: Routes.updates, seed: seedWrens, (app) async {
    await checkNow(app);
    await app.tap(find.text('Keep the old name'));
    expect(find.textContaining('Kept the old name'), findsOneWidget);
    expect(find.text('Waiting for you'), findsNothing);
    expect((await stored(app, 's2')).taxonId, 'inat:7547');
    final split = await (app.db.select(
      app.db.taxonomyChanges,
    )..where((c) => c.kind.equals(ChangeKind.split.name))).getSingle();
    expect(split.status, ChangeStatus.dismissed.storage);
  });

  testApp('home says when a change needs your choice', seed: seedWrens, (app) async {
    await app.go(Routes.updates);
    await checkNow(app);
    await app.go(Routes.home);
    await app.tap(find.text('A taxonomy change needs your choice'));
    expect(find.text('Winter Wren has been split'), findsOneWidget);
  });

  testApp('offline, the check says so', location: Routes.updates, seed: seedWrens, (app) async {
    app.adapter.offline = true;
    await checkNow(app);
    expect(find.text("Couldn't reach iNaturalist. Try again later."), findsOneWidget);
    expect(find.text('Not checked yet'), findsOneWidget);
  });
}
