@Tags(['golden'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifer/app/app.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/widgets/field_guide.dart';
import 'package:lifer/app/widgets/photos.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/data/repositories/taxon_repository.dart';

import '../helpers/app.dart';
import '../helpers/checklists.dart';
import '../helpers/fakes.dart';
import '../helpers/fonts.dart';
import '../helpers/tree.dart';
import '../helpers/wrens.dart';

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

Future<void> _seedChecklist(LiferDatabase db) async {
  await seedDragonflies(db, ticked: [commonDarter, azureDamselfly]);
}

// Image decoding runs outside the widget tester’s fake clock. Wait for
// the bundled artwork before comparing a first launch with its baseline.
Future<void> _waitForArtwork(TestApp app) async {
  final tester = app.tester;
  final art = find.byType(FieldLandscape);
  if (art.evaluate().isEmpty) return;
  final context = tester.element(art.first);
  final scene = tester.widget<FieldLandscape>(art.first).scene;
  await tester.runAsync(() => precacheImage(AssetImage(scene.asset), context));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    await loadFonts();
  });

  testWidgets('Android Home and sighting with a cached species photograph', (tester) async {
    // Use only the licensed fixture documented in DESIGN.md. No live image
    // request is needed to exercise the production cache and credit layout.
    const provider = CachedNetworkImageProvider(
      'https://inaturalist-open-data.s3.amazonaws.com/photos/356885346/large.jpg',
    );
    final frame = await tester.runAsync(() async {
      final bytes = await File('test/fixtures/inat/356885346.jpg').readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      try {
        return await codec.getNextFrame();
      } finally {
        codec.dispose();
      }
    });
    imageCache.putIfAbsent(
      provider,
      () => OneFrameImageStreamCompleter(Future.syncValue(ImageInfo(image: frame!.image))),
    );
    addTearDown(() => imageCache.evict(provider));

    final app = await TestApp.start(
      tester,
      pixelRatio: 2,
      enableCachedPhotos: true,
      seed: (db) async {
        final clients = fixtureClients();
        await TaxonRepository(
          db,
          clients.inat,
          clients.gbif,
        ).refreshDetails('inat:${blackbird.$1}', names: ukNames);
        await seedSightings(db)
            .add(sightingOf(blackbird, at: DateTime(2026, 12, 9, 9), place: 'Garden'));
      },
    );
    expect(find.textContaining('Luiz Lapa, CC BY'), findsOneWidget);
    expect(find.byType(FieldLandscape), findsNothing);
    await expectLater(find.byType(LiferApp), matchesGoldenFile('screens/home_photo.png'));
    await tester.tap(find.text('Eurasian Blackbird').first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Edit sighting'), findsOneWidget);
    expect(tester.widget<PhotoCredit>(find.byType(PhotoCredit)).linked, isTrue);
    expect(find.textContaining('Luiz Lapa, CC BY'), findsOneWidget);
    await expectLater(find.byType(LiferApp), matchesGoldenFile('screens/sighting_photo.png'));
    await app.shutdown();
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
    'lists_empty': (Routes.lists, null),
    'lists': (Routes.lists, _seedChecklist),
    'new_checklist': (Routes.newChecklist, null),
    'checklist': (Routes.checklist(dragonfliesId), _seedChecklist),
    'credits': (Routes.credits, null),
    'taxonomy_updates': (Routes.updates, seedWrensChecked),
  };

  // What to do on a screen before taking its picture.
  final steps = <String, Future<void> Function(TestApp app)>{
    'find_species': (app) => app.type('blackbird'),
    'tree_all': (app) => app.tap(find.text('All life')),
    'new_checklist': (app) async {
      await app.type('Norfolk');
      await app.tap(find.text('County · Norfolk, England, GB'));
      await app.tap(find.text('Dragonflies and damselflies'));
    },
  };

  // Screens also checked in the dark, which changes more than their colours.
  const dark = {'home', 'sighting', 'tree'};

  for (final MapEntry(key: name, value: (location, seed)) in screens.entries) {
    // At 2× rather than the phone's 3×, to keep the images small.
    testApp('$name looks right', location: location, seed: seed, pixelRatio: 2, (app) async {
      await steps[name]?.call(app);
      await _waitForArtwork(app);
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
        await _waitForArtwork(app);
        await expectLater(find.byType(LiferApp), matchesGoldenFile('screens/${name}_dark.png'));
      });
    }
  }
}
