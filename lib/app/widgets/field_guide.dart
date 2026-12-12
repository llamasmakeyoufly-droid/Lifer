import 'package:lifer/app/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

/// The mark used by the main Android tabs and the launcher.
class SwiftMark extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(32, 32), painter: _Swift(context.colors.link));
}

/// A small silhouette in the same ink as the wordmark.
class _Swift extends CustomPainter {
  const new(this.ink);
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final bird = Path()
      ..moveTo(31, 7)
      ..quadraticBezierTo(27, 5, 23, 9)
      ..cubicTo(17, 9, 13, 3, 1, 4)
      ..quadraticBezierTo(10, 7, 16, 15)
      ..lineTo(3, 23)
      ..lineTo(14, 20)
      ..lineTo(9, 27)
      ..lineTo(21, 18)
      ..quadraticBezierTo(24, 22, 24, 31)
      ..quadraticBezierTo(29, 23, 26, 13)
      ..quadraticBezierTo(27, 9, 31, 7)
      ..close();
    canvas.drawPath(bird, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_Swift oldDelegate) => ink != oldDelegate.ink;
}

enum FieldScene {
  riverbank,
  woodland,
  coast;

  String get asset => 'assets/illustrations/$name.webp';
}

/// Local Android artwork. These landscapes are decorative and never
/// represent photographic evidence or suggest the observer's location.
class FieldLandscape extends StatelessWidget {
  const new(this.scene, {super.key});

  final FieldScene scene;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      scene.asset,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      color: Theme.of(context).brightness == Brightness.dark ? const Color(0x420E211C) : null,
      colorBlendMode: BlendMode.srcATop,
    );
  }
}
