import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import '../helpers/goldens.dart';

/// A [width] × 2 PNG, every pixel opaque and coloured by [colour].
Future<Uint8List> _png(int width, (int, int, int) Function(int pixel) colour) async {
  const height = 2;
  final rgba = Uint8List(width * height * 4);
  for (var p = 0; p < width * height; p++) {
    final (r, g, b) = colour(p);
    rgba.setAll(p * 4, [r, g, b, 255]);
  }
  final buffer = await ui.ImmutableBuffer.fromUint8List(rgba);
  final descriptor = ui.ImageDescriptor.raw(
    buffer,
    width: width,
    height: height,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  final codec = await descriptor.instantiateCodec();
  final image = (await codec.getNextFrame()).image;
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  codec.dispose();
  descriptor.dispose();
  buffer.dispose();
  return png!.buffer.asUint8List();
}

void main() {
  late Uint8List base;

  setUpAll(() async => base = await _png(4, (p) => (40 * p, 100, 200)));

  test('the same image matches', () async {
    expect(await withinTolerance(base, await _png(4, (p) => (40 * p, 100, 200))), isTrue);
  });

  test('a shade of rounding on every pixel matches', () async {
    final shifted = await _png(4, (p) => (40 * p + 3, 97, 202));
    expect(await withinTolerance(base, shifted), isTrue);
  });

  test('one pixel that visibly changed fails', () async {
    final changed = await _png(4, (p) => (40 * p, p == 5 ? 140 : 100, 200));
    expect(await withinTolerance(base, changed), isFalse);
  });

  test('a different size fails', () async {
    expect(await withinTolerance(base, await _png(5, (p) => (0, 100, 200))), isFalse);
  });
}
