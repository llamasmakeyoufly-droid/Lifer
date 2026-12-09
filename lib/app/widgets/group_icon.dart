import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:material_ui/material_ui.dart';

/// A simple glyph for each everyday group, drawn in its kingdom's colour.
class GroupIcon extends StatelessWidget {
  const new(this.group, {super.key, this.size = 22, this.color});

  final LifeGroup group;
  final double size;
  final Color? color;

  static IconData? iconData(LifeGroup group) => switch (group) {
    LifeGroup.birds => Icons.flutter_dash,
    LifeGroup.mammals => Icons.pets,
    LifeGroup.reptiles => Icons.egg_outlined,
    LifeGroup.amphibians => Icons.water_drop_outlined,
    LifeGroup.fish => Icons.set_meal_outlined,
    LifeGroup.insects => Icons.emoji_nature,
    LifeGroup.arachnids => Icons.bug_report_outlined,
    LifeGroup.molluscs => Icons.cyclone,
    LifeGroup.otherAnimals => Icons.cruelty_free_outlined,
    LifeGroup.plants => Icons.eco_outlined,
    LifeGroup.fungi => null, // Drawn below: there is no mushroom icon.
    LifeGroup.chromista => Icons.waves,
    LifeGroup.protozoa => Icons.bubble_chart_outlined,
    LifeGroup.other => Icons.blur_on,
  };

  @override
  Widget build(BuildContext context) {
    final tint = color ?? context.colors.kingdom(group.kingdom);
    final data = iconData(group);
    if (data != null) return Icon(data, size: size, color: tint);
    return CustomPaint(size: Size.square(size), painter: _MushroomPainter(tint));
  }
}

/// The soft tile colour behind a group's icon.
Color groupTint(BuildContext context, LifeGroup group) {
  final colors = context.colors;
  return Color.lerp(colors.surface, colors.kingdom(group.kingdom), 0.14)!;
}

class _MushroomPainter extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final cap = Path()
      ..moveTo(3 * s, 12 * s)
      ..cubicTo(3 * s, 6.5 * s, 7 * s, 3.5 * s, 12 * s, 3.5 * s)
      ..cubicTo(17 * s, 3.5 * s, 21 * s, 6.5 * s, 21 * s, 12 * s)
      ..close();
    final stem = Path()
      ..moveTo(9.5 * s, 12 * s)
      ..lineTo(9 * s, 19 * s)
      ..quadraticBezierTo(9 * s, 20.5 * s, 10.5 * s, 20.5 * s)
      ..lineTo(13.5 * s, 20.5 * s)
      ..quadraticBezierTo(15 * s, 20.5 * s, 15 * s, 19 * s)
      ..lineTo(14.5 * s, 12 * s);
    canvas
      ..drawPath(cap, stroke)
      ..drawPath(stem, stroke);
  }

  @override
  bool shouldRepaint(_MushroomPainter oldDelegate) => oldDelegate.color != color;
}
