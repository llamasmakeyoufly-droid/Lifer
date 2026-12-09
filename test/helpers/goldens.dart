import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Compares screenshots, forgiving tiny colour differences.
///
/// Anti-aliased edges can round a shade differently on another machine (CI
/// runners have different CPUs from the one that rendered the screenshots),
/// and that is not a change to the screen. A pixel that moves by more than
/// [tolerance] in any channel still fails, so any visible change is caught.
class ShadeTolerantComparator extends LocalFileComparator {
  new(super.testFile);

  /// How far one colour channel of one pixel may move, out of 255.
  static const tolerance = 8;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final expected = Uint8List.fromList(await getGoldenBytes(golden));
    if (await withinTolerance(imageBytes, expected)) return true;
    final result = await GoldenFileComparator.compareLists(imageBytes, expected);
    final message = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(message);
  }
}

/// Whether two PNG images are the same size and no channel of any pixel
/// differs by more than [tolerance].
Future<bool> withinTolerance(
  Uint8List a,
  Uint8List b, {
  int tolerance = ShadeTolerantComparator.tolerance,
}) async {
  if (listEquals(a, b)) return true;
  final first = await _pixels(a);
  final second = await _pixels(b);
  if (first.width != second.width || first.height != second.height) return false;
  for (var i = 0; i < first.rgba.length; i++) {
    if ((first.rgba[i] - second.rgba[i]).abs() > tolerance) return false;
  }
  return true;
}

Future<({int width, int height, Uint8List rgba})> _pixels(Uint8List png) async {
  final codec = await ui.instantiateImageCodec(png);
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  final data = await image.toByteData();
  final pixels = (width: image.width, height: image.height, rgba: data!.buffer.asUint8List());
  image.dispose();
  return pixels;
}
