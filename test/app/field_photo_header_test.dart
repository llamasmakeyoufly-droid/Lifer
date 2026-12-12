import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/field_guide.dart';
import 'package:lifer/app/widgets/field_photo_header.dart';
import 'package:lifer/app/widgets/photos.dart';
import 'package:lifer/data/db/database.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('only the visible, loaded photo has a linked credit', (tester) async {
    final photos = [
      for (final i in [0, 1])
        TaxonPhotoRow(
          taxonId: 'inat:12716',
          photoId: 'image-$i',
          position: i,
          license: 'cc-by',
          attribution: 'Photographer $i',
          source: 'inat',
          sourceUrl: 'https://example.org/photos/$i',
          fetchedAt: 0,
          urlLarge: 'https://example.org/photos/$i.jpg',
        ),
    ];
    final frames = [Completer<ImageInfo>(), Completer<ImageInfo>()];
    for (final (i, photo) in photos.indexed) {
      final provider = CachedNetworkImageProvider(photo.urlLarge!);
      imageCache.putIfAbsent(provider, () => OneFrameImageStreamCompleter(frames[i].future));
      addTearDown(() => imageCache.evict(provider));
    }
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: Scaffold(
            body: FieldPhotoHeader(photos: photos, name: 'Blackbird', actions: const []),
          ),
        ),
      ),
    );
    final credit = find.byType(PhotoCredit);
    expect(credit, findsNothing);
    expect(find.byTooltip('Back'), findsOneWidget);

    frames.first.complete(ImageInfo(image: (await tester.runAsync(createTestImage))!));
    await tester.pumpAndSettle();
    expect(tester.widget<PhotoCredit>(credit).linked, isTrue);
    expect(find.textContaining('Photographer 0'), findsOneWidget);
    expect(find.text('1 of 2'), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-460, 0), 900);
    await tester.pumpAndSettle();
    frames.last.completeError(Exception('offline'));
    await tester.pumpAndSettle();
    expect(credit, findsNothing);
    expect(find.byType(FieldLandscape), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(460, 0), 900);
    await tester.pumpAndSettle();
    expect(find.textContaining('Photographer 0'), findsOneWidget);
    expect(find.textContaining('Photographer 1'), findsNothing);
  });
}
