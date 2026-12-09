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
    'Inter': [
      'Inter-Regular',
      'Inter-Italic',
      'Inter-Medium',
      'Inter-SemiBold',
      'Inter-SemiBoldItalic',
      'Inter-Bold',
    ],
    'InterTight': ['InterTight-SemiBold', 'InterTight-Bold', 'InterTight-ExtraBold'],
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
  await sightings.add(sightingOf(null, at: DateTime(2026, 8, 1, 6), place: 'Marsh'));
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
    'tree_birds': (Routes.treeAt('inat:${aves.$1}'), _seed),
    'sighting': (Routes.sighting('s1'), _seed),
    'profile': (Routes.profile, _seed),
    'credits': (Routes.credits, null),
    'taxonomy_updates': (Routes.updates, seedWrensChecked),
  };

  for (final MapEntry(key: name, value: (location, seed)) in screens.entries) {
    // At 2× rather than the phone's 3×, to keep the images small.
    testApp('$name looks right', location: location, seed: seed, pixelRatio: 2, (app) async {
      if (name == 'find_species') await app.type('blackbird');
      await expectLater(find.byType(LiferApp), matchesGoldenFile('screens/$name.png'));
    });
  }
}
