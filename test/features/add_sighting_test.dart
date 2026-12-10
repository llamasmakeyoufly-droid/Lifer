import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';

import '../helpers/app.dart';
import '../helpers/tree.dart';

void main() {
  setUpAll(initializeDateFormatting);

  testApp('find a species, then save it as a lifer', (app) async {
    await app.tester.tap(find.bySemanticsLabel('Add a sighting'));
    await app.tester.pumpAndSettle();
    await app.type('blackbird');
    expect(find.text('Matches'), findsOneWidget);
    expect(find.text('Red-winged Blackbird'), findsOneWidget);

    await app.tap(find.text('Eurasian Blackbird'));
    expect(find.text('New sighting'), findsOneWidget);
    expect(find.text('New lifer: species #1 on your list'), findsOneWidget);

    await app.tap(find.text('Heard only'));
    await app.tap(find.text('Save sighting'));
    expect(find.text('Lifer! Eurasian Blackbird is species number 1.'), findsOneWidget);
    expect(find.text('Your life list'), findsOneWidget);

    final saved = await app.db.select(app.db.sightings).getSingle();
    expect(saved.taxonId, 'inat:12716');
    expect(saved.recordedName, 'Turdus merula');
    expect(saved.evidence, Evidence.heard.name);
    expect(saved.isWild, isTrue);
  });

  testApp(
    'a captive sighting is saved but does not count',
    location: Routes.log(taxonId: 'inat:${blackbird.$1}'),
    seed: (db) => seedTaxa(db, {blackbirdLineage: 'Eurasian Blackbird'}),
    (app) async {
      expect(find.text('New lifer: species #1 on your list'), findsOneWidget);
      await app.tap(find.text('Wild'));
      expect(find.text('New lifer: species #1 on your list'), findsNothing);

      await app.tap(find.text('Save sighting'));
      expect(find.text('Saved Eurasian Blackbird'), findsOneWidget);
      // On Home as the latest sighting, but not as a lifer.
      expect(find.text('Latest sighting'), findsOneWidget);
      expect(find.text('Seen in captivity this afternoon.'), findsOneWidget);
      expect(find.text('Lifer'), findsNothing);
    },
  );

  testApp('offline, a sighting can still be saved to identify later', location: Routes.add, (
    app,
  ) async {
    // No recorded answer for this search, as when iNaturalist is unreachable.
    await app.type('little brown bird');
    expect(find.textContaining("Can't reach iNaturalist right now"), findsOneWidget);

    await app.tap(find.text('Not sure? Save “little brown bird sp.” and identify later'));
    expect(
      find.text('Saved as unidentified. It joins your list once you choose a species.'),
      findsOneWidget,
    );

    await app.tap(find.text('Save sighting'));
    expect(find.text('Saved little brown bird sp.'), findsOneWidget);
    expect(find.text('1 sighting is waiting for a name'), findsOneWidget);

    final saved = await app.db.select(app.db.sightings).getSingle();
    expect(saved.taxonId, isNull);
    expect(saved.recordedName, 'little brown bird sp.');
  });

  testApp(
    'undo removes the sighting just saved',
    location: Routes.log(taxonId: 'inat:${blackbird.$1}'),
    seed: (db) => seedTaxa(db, {blackbirdLineage: 'Eurasian Blackbird'}),
    (app) async {
      await app.tap(find.text('Save sighting'));
      await app.tester.tap(find.text('Undo'));
      await app.tester.pumpAndSettle();

      expect(find.text('Start your list'), findsOneWidget);
      final live = await (app.db.select(
        app.db.sightings,
      )..where((s) => s.deletedAt.isNull())).get();
      expect(live, isEmpty);
    },
  );
}
