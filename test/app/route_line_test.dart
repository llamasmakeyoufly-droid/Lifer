import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/map.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fonts.dart';

const _waypoints = [
  Waypoint(id: 'inat:47126', label: 'Plants', rank: 'Kingdom'),
  Waypoint(id: 'inat:47124', label: 'Dicots', rank: 'Class'),
  Waypoint(id: 'inat:48623', label: 'Mints, Plantains, Olives, and Allies', rank: 'Order'),
  Waypoint(id: 'inat:48623001', label: 'Mint Family', rank: 'Family'),
  Waypoint(id: 'inat:53328', label: 'Mints', rank: 'Genus'),
  Waypoint(id: 'inat:53327', label: 'Water Mint', rank: 'Species'),
];

void main() {
  setUpAll(loadFonts);

  for (final scale in [1.0, 1.3, 2.0]) {
    for (final width in [361.0, 317.0, 288.0]) {
      testWidgets('sets every waypoint name in full at ${scale}x in $width dp', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: buildTheme(Brightness.light),
            home: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: Scaffold(
                body: Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: width,
                    child: const RouteLine(waypoints: _waypoints, newFrom: 0),
                  ),
                ),
              ),
            ),
          ),
        );

        for (final waypoint in _waypoints) {
          final finder = find.textContaining(
            RegExp('(^|  )${RegExp.escape(waypoint.label)}\$'),
            findRichText: true,
          );
          expect(finder, findsOneWidget, reason: 'Missing "${waypoint.label}" at ${scale}x/$width');

          final paragraph = tester.renderObject<RenderParagraph>(finder);
          expect(
            paragraph.didExceedMaxLines,
            isFalse,
            reason: '"${waypoint.label}" exceeded maxLines at ${scale}x/$width',
          );

          final painter = TextPainter(
            text: paragraph.text,
            textDirection: paragraph.textDirection,
            textScaler: paragraph.textScaler,
            textAlign: paragraph.textAlign,
            textWidthBasis: paragraph.textWidthBasis,
          )..layout(maxWidth: paragraph.constraints.maxWidth);
          final needed = painter.height;
          painter.dispose();

          expect(
            paragraph.size.height,
            greaterThanOrEqualTo(needed - 0.5),
            reason: '"${waypoint.label}" was clipped at ${scale}x/$width',
          );
        }

        if (scale == 1.0 && width == 361.0) {
          expect(find.text('Mints, Plantains, Olives, and Allies'), findsOneWidget);
        }
      });
    }
  }
}
