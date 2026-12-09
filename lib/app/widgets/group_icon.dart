import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:material_ui/material_ui.dart';

/// A simple glyph for each everyday group, drawn in its kingdom's colour.
///
/// The animals people log most, and the fungi, are drawn here as line
/// glyphs on a 24-unit grid, like a field guide's margin marks: the icon
/// font has no bird but Flutter's mascot, and its fish is a meal on a plate.
/// The rest come from the icon font, which suits them.
class GroupIcon extends StatelessWidget {
  const new(this.group, {super.key, this.size = 22, this.color});

  final LifeGroup group;
  final double size;
  final Color? color;

  static IconData? iconData(LifeGroup group) => switch (group) {
    LifeGroup.mammals => Icons.pets,
    LifeGroup.insects => Icons.emoji_nature_outlined,
    LifeGroup.molluscs => Icons.cyclone,
    LifeGroup.otherAnimals => Icons.cruelty_free_outlined,
    LifeGroup.plants => Icons.eco_outlined,
    LifeGroup.chromista => Icons.waves,
    LifeGroup.protozoa => Icons.bubble_chart_outlined,
    LifeGroup.other => Icons.blur_on,
    // Drawn below.
    LifeGroup.birds ||
    LifeGroup.fish ||
    LifeGroup.reptiles ||
    LifeGroup.amphibians ||
    LifeGroup.arachnids ||
    LifeGroup.fungi => null,
  };

  @override
  Widget build(BuildContext context) {
    final tint = color ?? context.colors.kingdom(group.kingdom);
    final data = iconData(group);
    if (data != null) return Icon(data, size: size, color: tint);
    return CustomPaint(size: Size.square(size), painter: _GlyphPainter(group, tint));
  }
}

/// Line glyphs in the weight of the icon font's outlined set.
class _GlyphPainter extends CustomPainter {
  const new(this.group, this.color);

  final LifeGroup group;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 24-unit grid, scaled to the size asked for.
    canvas.scale(size.width / 24);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;

    switch (group) {
      case LifeGroup.birds:
        _bird(canvas, line, fill);
      case LifeGroup.fish:
        _fish(canvas, line, fill);
      case LifeGroup.reptiles:
        _turtle(canvas, line);
      case LifeGroup.amphibians:
        _frog(canvas, line, fill);
      case LifeGroup.arachnids:
        _spider(canvas, line, fill);
      case _:
        _mushroom(canvas, line);
    }
  }

  /// A songbird on a perch, facing right.
  static void _bird(Canvas canvas, Paint line, Paint fill) {
    final body = Path()
      ..moveTo(21.5, 8.4)
      ..lineTo(18.2, 7.1)
      ..cubicTo(17.8, 5.2, 16.4, 4.1, 14.8, 4.2)
      ..cubicTo(12.8, 4.3, 11.6, 5.9, 11.7, 7.9)
      ..cubicTo(9, 8.9, 6.7, 11.3, 5.7, 14.2)
      ..lineTo(2.6, 17.9)
      ..lineTo(6.6, 17.2)
      ..cubicTo(8.3, 18.2, 10.9, 18.4, 13.1, 17.6)
      ..cubicTo(16.2, 16.4, 17.9, 13.4, 17.9, 10.4)
      ..close();
    canvas
      ..drawPath(body, line)
      ..drawCircle(const Offset(15.3, 7.2), 1, fill)
      ..drawLine(const Offset(10.6, 18.3), const Offset(10.2, 20.8), line)
      ..drawLine(const Offset(13.2, 17.6), const Offset(13.4, 20.8), line)
      ..drawLine(const Offset(7.2, 20.8), const Offset(17.4, 20.8), line);
  }

  /// A fish, facing right.
  static void _fish(Canvas canvas, Paint line, Paint fill) {
    final body = Path()
      ..moveTo(21, 12)
      ..cubicTo(18.6, 6.8, 11.4, 6.4, 7.4, 12)
      ..cubicTo(11.4, 17.6, 18.6, 17.2, 21, 12)
      ..close();
    final tail = Path()
      ..moveTo(7.4, 12)
      ..lineTo(3, 8.4)
      ..lineTo(3, 15.6)
      ..close();
    final gill = Path()
      ..moveTo(14.6, 9.4)
      ..quadraticBezierTo(15.7, 12, 14.6, 14.6);
    canvas
      ..drawPath(body, line)
      ..drawPath(tail, line)
      ..drawPath(gill, line)
      ..drawCircle(const Offset(17.6, 11), 1, fill);
  }

  /// A tortoise, facing right.
  static void _turtle(Canvas canvas, Paint line) {
    final shell = Path()
      ..moveTo(3, 15.5)
      ..cubicTo(3.4, 8.4, 15.6, 8.4, 16, 15.5)
      ..close();
    final head = Path()
      ..moveTo(15.4, 12.4)
      ..cubicTo(16.6, 10.6, 20.8, 10.4, 21, 12.8)
      ..cubicTo(21.1, 14.4, 19.2, 14.9, 16, 15.2);
    final rim = Path()
      ..moveTo(6.6, 10.6)
      ..lineTo(9.5, 15.5)
      ..lineTo(12.4, 10.6);
    canvas
      ..drawPath(shell, line)
      ..drawPath(head, line)
      ..drawPath(rim, line)
      ..drawLine(const Offset(5.6, 15.5), const Offset(5.2, 19), line)
      ..drawLine(const Offset(13.4, 15.5), const Offset(13.8, 19), line);
  }

  /// A frog, face on.
  static void _frog(Canvas canvas, Paint line, Paint fill) {
    final head = Path()
      ..moveTo(5.6, 9.4)
      ..cubicTo(3, 11, 2.6, 15, 4.9, 17.2)
      ..cubicTo(7.4, 19.6, 16.6, 19.6, 19.1, 17.2)
      ..cubicTo(21.4, 15, 21, 11, 18.4, 9.4);
    final mouth = Path()
      ..moveTo(8, 14.6)
      ..quadraticBezierTo(12, 16.8, 16, 14.6);
    canvas
      ..drawPath(head, line)
      ..drawPath(mouth, line)
      ..drawCircle(const Offset(8, 8), 2.6, line)
      ..drawCircle(const Offset(16, 8), 2.6, line)
      ..drawCircle(const Offset(8, 8), 0.9, fill)
      ..drawCircle(const Offset(16, 8), 0.9, fill);
  }

  /// A spider from above: two body parts and eight legs.
  static void _spider(Canvas canvas, Paint line, Paint fill) {
    for (final side in [-1.0, 1.0]) {
      double x(double dx) => 12 + side * dx;
      final legs = Path()
        ..moveTo(x(1.6), 9.2)
        ..lineTo(x(5.2), 6.4)
        ..lineTo(x(6.6), 2.8)
        ..moveTo(x(1.9), 10.6)
        ..lineTo(x(6.4), 9.6)
        ..lineTo(x(9), 7.2)
        ..moveTo(x(1.9), 12)
        ..lineTo(x(6.4), 13.4)
        ..lineTo(x(9), 16)
        ..moveTo(x(1.6), 13.2)
        ..lineTo(x(5), 17)
        ..lineTo(x(6.2), 21);
      canvas.drawPath(legs, line);
    }
    canvas
      ..drawCircle(const Offset(12, 10.6), 2.2, fill)
      ..drawOval(Rect.fromCenter(center: const Offset(12, 16.2), width: 6, height: 7), fill);
  }

  /// A mushroom: a domed cap on a short stem.
  static void _mushroom(Canvas canvas, Paint line) {
    final cap = Path()
      ..moveTo(3, 12)
      ..cubicTo(3, 6.5, 7, 3.5, 12, 3.5)
      ..cubicTo(17, 3.5, 21, 6.5, 21, 12)
      ..close();
    final stem = Path()
      ..moveTo(9.5, 12)
      ..lineTo(9, 19)
      ..quadraticBezierTo(9, 20.5, 10.5, 20.5)
      ..lineTo(13.5, 20.5)
      ..quadraticBezierTo(15, 20.5, 15, 19)
      ..lineTo(14.5, 12);
    canvas
      ..drawPath(cap, line)
      ..drawPath(stem, line);
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.group != group || oldDelegate.color != color;
}
