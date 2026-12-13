import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';

import '../helpers/app.dart';
import '../helpers/checklists.dart';
import '../helpers/tree.dart';
import '../helpers/wrens.dart';

Future<void> _seed(LiferDatabase db) async {
  await seedTaxa(db, {blackbirdLineage: 'Eurasian Blackbird', waterMintLineage: 'Water Mint'});
  final sightings = seedSightings(db);
  await sightings.add(sightingOf(blackbird, place: 'Garden'));
  await sightings.add(sightingOf(waterMint, evidence: Evidence.sign));
  await sightings.add(sightingOf(null));
}

Future<void> _seedChecklist(LiferDatabase db) =>
    seedDragonflies(db, ticked: [commonDarter, azureDamselfly]);

void main() {
  setUpAll(initializeDateFormatting);

  final screens = <String, (String, Future<void> Function(LiferDatabase)?)>{
    'home, empty': (Routes.home, null),
    'home': (Routes.home, _seed),
    'find species': (Routes.add, _seed),
    'log a sighting': (Routes.log(taxonId: 'inat:${blackbird.$1}'), _seed),
    'species page': (Routes.taxon('inat:${blackbird.$1}'), _seed),
    'full list': (Routes.list(), _seed),
    'tree': (Routes.tree, _seed),
    'tree, one class': (Routes.treeAt('inat:${aves.$1}'), _seed),
    'sighting': (Routes.sighting('s1'), _seed),
    'sighting, unidentified': (Routes.sighting('s3'), _seed),
    'profile': (Routes.profile, _seed),
    'sources and credits': (Routes.credits, null),
    'taxonomy updates': (Routes.updates, seedWrensChecked),
    'lists, empty': (Routes.lists, null),
    'lists': (Routes.lists, _seedChecklist),
    'new checklist': (Routes.newChecklist, null),
    'checklist': (Routes.checklist(dragonfliesId), _seedChecklist),
    'species from a checklist': (Routes.taxon(commonDarter, placeId: norfolk.id), _seedChecklist),
  };

  for (final (route, label) in [(Routes.profile, 'Region'), (Routes.updates, 'Check now')]) {
    testApp('$label fits a narrow phone at 200% text', location: route, (app) async {
      final tester = app.tester;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.physicalSize = const Size(320, 640) * tester.view.devicePixelRatio;
      await tester.pumpAndSettle();
      await app.scrollTo(find.text(label));
      expect(find.text(label).hitTestable(), findsOneWidget);
    });
  }

  for (final MapEntry(key: name, value: (location, seed)) in screens.entries) {
    for (final brightness in Brightness.values) {
      testApp(
        '$name meets the accessibility guidelines in $brightness',
        location: location,
        seed: seed,
        (app) async {
          final tester = app.tester;
          tester.platformDispatcher.platformBrightnessTestValue = brightness;
          addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
          final semantics = tester.ensureSemantics();
          await tester.pumpAndSettle();

          expect(
            _buttonsWithoutTap(tester),
            isEmpty,
            reason: 'buttons a screen reader cannot press',
          );
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          semantics.dispose();
        },
      );
    }
  }
}

/// Enabled buttons that a screen reader can reach but not press.
List<String> _buttonsWithoutTap(WidgetTester tester) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal())
    if (node.getSemanticsData() case final data
        when data.flagsCollection.isButton &&
            data.flagsCollection.isEnabled != Tristate.isFalse &&
            !data.hasAction(SemanticsAction.tap))
      if (data.label.isEmpty) data.tooltip else data.label,
];
