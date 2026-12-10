@Tags(['golden'])
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifer/app/app.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';

import '../helpers/app.dart';
import '../helpers/tree.dart';
import '../helpers/wrens.dart';

/// Loads the app's real fonts, so screenshots show text rather than boxes.
Future<void> loadFonts() async {
  final families = {
    'FiraSans': [
      'FiraSans-Regular',
      'FiraSans-Italic',
      'FiraSans-Medium',
      'FiraSans-SemiBold',
      'FiraSans-SemiBoldItalic',
      'FiraSans-Bold',
      'FiraSans-BoldItalic',
      'FiraSans-ExtraBold',
    ],
    'FiraSansCondensed': [
      'FiraSansCondensed-Regular',
      'FiraSansCondensed-Italic',
      'FiraSansCondensed-Medium',
      'FiraSansCondensed-SemiBold',
    ],
  };
  for (final MapEntry(key: family, value: files) in families.entries) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(rootBundle.load('assets/fonts/$file.ttf'));
    }
    await loader.load();
  }
  await (FontLoader(
    'MaterialIcons',
  )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}

Future<void> _seed(LiferDatabase db) async {
  await seedTaxa(db, {
    blackbirdLineage: 'Eurasian Blackbird',
    songThrushLineage: 'Song Thrush',
    waterMintLineage: 'Water Mint',
  });
  final sightings = seedSightings(db);
  await sightings.add(
    sightingOf(
      blackbird,
      at: DateTime(2026, 3, 14, 8),
      place: 'Garden',
      count: 2,
      notes: 'A pair feeding under the holly.',
      location: (latitude: 52.62191, longitude: 1.23918, accuracy: 12),
    ),
  );
  await sightings.add(sightingOf(songThrush, at: DateTime(2026, 4, 2, 7), place: 'Earlham Park'));
  await sightings.add(
    sightingOf(blackbird, at: DateTime(2026, 5, 20, 18), place: 'Garden', evidence: Evidence.heard),
  );
  await sightings.add(sightingOf(waterMint, at: DateTime(2026, 7, 9, 12), place: 'River Yare'));
  await sightings.add(sightingOf(null, at: DateTime(2026, 2, 1, 6), place: 'Marsh'));
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    await loadFonts();
  });

  final screens = <String, (String, Future<void> Function(LiferDatabase)?)>{
    'home_empty': (Routes.home, null),
    'home': (Routes.home, _seed),
    'find_species': (Routes.add, _seed),
    'log_sighting': (Routes.log(taxonId: 'inat:${blackbird.$1}'), _seed),
    'species': (Routes.taxon('inat:${blackbird.$1}'), _seed),
    'full_list': (Routes.list(), _seed),
    'tree': (Routes.tree, _seed),
    'tree_all': (Routes.tree, _seed),
    'tree_birds': (Routes.treeAt('inat:${aves.$1}'), _seed),
    'sighting': (Routes.sighting('s1'), _seed),
    'profile': (Routes.profile, _seed),
    'credits': (Routes.credits, null),
    'taxonomy_updates': (Routes.updates, seedWrensChecked),
  };

  // What to do on a screen before taking its picture.
  final steps = <String, Future<void> Function(TestApp app)>{
    'find_species': (app) => app.type('blackbird'),
    'tree_all': (app) => app.tap(find.text('All life')),
  };

  // Screens also checked in the dark, which changes more than their colours.
  const dark = {'home', 'sighting', 'tree'};

  for (final MapEntry(key: name, value: (location, seed)) in screens.entries) {
    // At 2× rather than the phone's 3×, to keep the images small.
    testApp('$name looks right', location: location, seed: seed, pixelRatio: 2, (app) async {
      await steps[name]?.call(app);
      await expectLater(find.byType(LiferApp), matchesGoldenFile('screens/$name.png'));
    });
    if (dark.contains(name)) {
      testApp('$name looks right in the dark', location: location, seed: seed, pixelRatio: 2, (
        app,
      ) async {
        app.tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
        addTearDown(app.tester.platformDispatcher.clearPlatformBrightnessTestValue);
        await app.tester.pumpAndSettle();
        await steps[name]?.call(app);
        await expectLater(find.byType(LiferApp), matchesGoldenFile('screens/${name}_dark.png'));
      });
    }
  }
}
