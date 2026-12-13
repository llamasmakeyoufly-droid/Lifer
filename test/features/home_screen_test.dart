import 'dart:async';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/field_guide.dart';
import 'package:lifer/app/widgets/map.dart';
import 'package:lifer/app/widgets/photos.dart';
import 'package:lifer/app/widgets/taxon_widgets.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/features/home/android_home.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app.dart';
import '../helpers/tree.dart';

void main() {
  setUpAll(initializeDateFormatting);

  testApp('an empty list invites the first sighting', (app) async {
    expect(find.text('Start your list'), findsOneWidget);
    expect(find.text('Your first milestone is 10 species.'), findsOneWidget);
    expect(find.byType(FieldLandscape), findsOneWidget);
    // On a phone, with four tabs, the log button is a round "+".
    expect(find.byTooltip('Log sighting'), findsOneWidget);
    await app.tester.tap(find.byTooltip('Log sighting'));
    await app.tester.pumpAndSettle();
    expect(find.text('What did you see?'), findsOneWidget);
  });

  testApp('first visit offers logging and a way to browse without a sighting', (app) async {
    await app.tap(find.text('What did you see?'));
    expect(find.text('Add a sighting'), findsOneWidget);
    app.router.pop();
    await app.tester.pumpAndSettle();
    await app.tap(find.text('Birds'));
    expect(
      app.router.routerDelegate.currentConfiguration.uri.toString(),
      Routes.treeAt('inat:${aves.$1}'),
    );
  });

  testApp('first visit reflows at 200% text on a narrow Android phone', (app) async {
    final tester = app.tester;
    final ratio = tester.view.devicePixelRatio;
    tester.view.physicalSize = const Size(320, 640) * ratio;
    tester.view.padding = FakeViewPadding(top: 24 * ratio, bottom: 24 * ratio);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    await app.scrollTo(find.text('Insects'));
    expect(find.text('Insects').hitTestable(), findsOneWidget);
    await tester.tap(find.byTooltip('Log sighting'));
    await tester.pumpAndSettle();
    expect(find.text('Add a sighting'), findsOneWidget);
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
      await app.tap(find.text('Eurasian Blackbird').first);
      expect(find.textContaining('Your 2nd sighting of this species.'), findsOneWidget);
    },
  );

  testApp(
    'unavailable photos use the illustration without misattributing it',
    // Visiting the species loads its recorded photograph metadata.
    location: Routes.taxon('inat:${blackbird.$1}'),
    seed: (db) async {
      await seedTaxa(db, {blackbirdLineage: 'Eurasian Blackbird'});
      await SightingRepository(db).add(sightingOf(blackbird, place: 'Garden'));
    },
    (app) async {
      await app.go(Routes.home);
      final art = find.byType(FieldLandscape);
      final credit = find.byType(PhotoCredit);
      expect(app.tester.getSize(art).aspectRatio, closeTo(16 / 9, 0.01));
      expect(credit, findsNothing);
      await app.tester.tap(art);
      await app.tester.pumpAndSettle();
      expect(find.byTooltip('Edit sighting'), findsOneWidget);
      expect(art, findsOneWidget);
      expect(credit, findsNothing);
      expect(find.textContaining('CC BY'), findsNothing);
    },
  );

  for (final succeeds in [true, false]) {
    testWidgets('credit follows a photo load that ${succeeds ? "succeeds" : "fails"}', (
      tester,
    ) async {
      const url = 'https://example.org/species.jpg';
      final loading = Completer<ImageInfo>();
      // Supply the image stream in memory so the real image builder runs
      // without a platform cache or an HTTP request.
      const provider = CachedNetworkImageProvider(url);
      imageCache.putIfAbsent(provider, () => OneFrameImageStreamCompleter(loading.future));
      addTearDown(() => imageCache.evict(provider));
      var opened = false;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildTheme(Brightness.light),
            home: Scaffold(
              body: ListView(
                children: [
                  AndroidSightingMedia(
                    name: 'Blackbird',
                    photo: const TaxonPhotoRow(
                      taxonId: 'inat:12716',
                      photoId: 'test',
                      position: 0,
                      license: 'cc-by',
                      attribution: 'Test photographer',
                      source: 'inat',
                      fetchedAt: 0,
                      urlLarge: url,
                    ),
                    onTap: () => opened = true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      final credit = find.byType(PhotoCredit);
      expect(credit, findsNothing);
      if (succeeds) {
        final image = await tester.runAsync(createTestImage);
        loading.complete(ImageInfo(image: image!));
      } else {
        loading.completeError(Exception('offline'));
      }
      await tester.pumpAndSettle();
      if (succeeds) {
        expect(tester.widget<PhotoCredit>(credit).linked, isFalse);
        expect(find.textContaining('CC BY'), findsOneWidget);
        expect(find.byType(FieldLandscape), findsNothing);
      } else {
        expect(credit, findsNothing);
        expect(find.byType(FieldLandscape), findsOneWidget);
      }
      final media = find.byType(AspectRatio);
      expect(tester.getSize(media).aspectRatio, closeTo(16 / 9, 0.01));
      await tester.tap(media);
      expect(opened, isTrue);
    });
  }

  testApp(
    'the group links open the matching branch of the tree',
    seed: (db) async {
      await seedTaxa(db, {blackbirdLineage: 'Eurasian Blackbird', waterMintLineage: 'Water Mint'});
      final sightings = SightingRepository(db);
      await sightings.add(sightingOf(blackbird, at: DateTime(2026, 6)));
      await sightings.add(sightingOf(waterMint, at: DateTime(2026, 7)));
    },
    (app) async {
      final semantics = app.tester.ensureSemantics();
      await app.scrollTo(find.text('Your life list'));
      expect(find.bySemanticsLabel('Birds, 1 species'), findsOneWidget);
      expect(find.bySemanticsLabel('Plants, 1 species'), findsOneWidget);

      // Each group is a full-height, labelled link to its branch.
      await app.tester.tap(find.bySemanticsLabel('Birds, 1 species'));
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

  for (final size in [
    const Size(320, 700),
    const Size(393, 852),
    const Size(844, 393),
    const Size(640, 320),
  ]) {
    testApp(
      'Home and its group shortcuts work at 200% text in $size',
      seed: (db) async {
        await seedTaxa(db, {
          blackbirdLineage: 'Eurasian Blackbird',
          waterMintLineage: 'Water Mint',
        });
        final sightings = SightingRepository(db);
        await sightings.add(sightingOf(blackbird, at: DateTime(2026, 6)));
        await sightings.add(sightingOf(waterMint, at: DateTime(2026, 7)));
      },
      (app) async {
        final tester = app.tester;
        final ratio = tester.view.devicePixelRatio;
        tester.view.physicalSize = size * ratio;
        tester.view.padding = size.width > size.height
            ? FakeViewPadding(left: 44 * ratio, right: 44 * ratio, bottom: 21 * ratio)
            : FakeViewPadding(top: 59 * ratio, bottom: 34 * ratio);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpAndSettle();

        final search = tester.getRect(find.byTooltip('Search species'));
        expect(search.top, greaterThanOrEqualTo(tester.view.padding.top / ratio));
        expect(search.right, lessThanOrEqualTo(size.width - tester.view.padding.right / ratio));
        final log = tester.getRect(find.byTooltip('Log sighting'));
        expect(log.bottom, lessThanOrEqualTo(size.height - tester.view.padding.bottom / ratio));

        // In landscape the navigation rail also scrolls vertically.
        final page = find.descendant(of: find.byType(CoverPage), matching: find.byType(Scrollable));
        final birds = find.text('Birds');
        await tester.scrollUntilVisible(birds, 200, scrollable: page.first);
        await tester.pumpAndSettle();
        await tester.tap(birds);
        await tester.pumpAndSettle();
        expect(
          app.router.routerDelegate.currentConfiguration.uri.toString(),
          Routes.treeAt('inat:${aves.$1}'),
        );
        await tester.tap(find.byTooltip('Log sighting'));
        await tester.pumpAndSettle();
        expect(find.text('What did you see?'), findsOneWidget);
      },
    );
  }

  testApp(
    'opens the latest sighting, and the whole list',
    seed: (db) async {
      await seedTaxa(db, {blackbirdLineage: 'Eurasian Blackbird'});
      await SightingRepository(db).add(sightingOf(blackbird, place: 'Garden'));
    },
    (app) async {
      await app.tap(find.widgetWithText(TaxonNameText, 'Eurasian Blackbird'));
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
