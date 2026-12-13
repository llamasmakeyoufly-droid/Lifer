import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:intl/intl.dart' show DateFormat;
import 'package:lifer/app/format.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Records in each month of the year as twelve columns, January first, all
/// in one colour, rising from a hairline. Only the busiest month carries its
/// number; [month], this month, has its letter set in bold. Each column
/// reads out its month and count, and shows them when tapped.
class MonthBars extends StatelessWidget {
  const new({required this.counts, this.month, super.key})
    : assert(counts.length == 12, 'one count for each month');

  /// Records in each month, January first.
  final List<int> counts;

  /// This month, 1 to 12.
  final int? month;

  /// The tallest column's height.
  static const double plotHeight = 72;

  /// The space between the busiest column and its number.
  static const double _labelGap = 2;

  static String _records(int count) => count == 1 ? '1 record' : '${Format.count(count)} records';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textStyles;
    final peak = counts.reduce(math.max);
    final valueStyle = text.labelSmall?.copyWith(color: colors.ink2);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final label = TextSpan(text: Format.count(peak), style: valueStyle);
    final labelHeight = peak == 0 ? 0.0 : _ColumnsPainter.measure(label, scaler, direction).height;
    final months = [for (var m = 1; m <= 12; m++) DateTime(2000, m)];
    final name = DateFormat('MMMM', Format.locale);
    final letter = DateFormat('MMMMM', Format.locale);
    final letterStyle = text.labelSmall?.copyWith(color: colors.muted);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: labelHeight + _labelGap + plotHeight,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ColumnsPainter(
                      counts: counts,
                      label: label,
                      scaler: scaler,
                      direction: direction,
                      column: colors.path,
                      baseline: colors.rule,
                    ),
                  ),
                ),
                // A target over each column, as tall as the chart, for the
                // tooltip and for screen readers.
                Positioned.fill(
                  child: Row(
                    children: [
                      for (final (i, date) in months.indexed)
                        Expanded(
                          child: Tooltip(
                            message: '${name.format(date)}: ${_records(counts[i])}',
                            triggerMode: TooltipTriggerMode.tap,
                            excludeFromSemantics: true,
                            child: Semantics(
                              label: [
                                name.format(date),
                                if (i + 1 == month) 'this month',
                                _records(counts[i]),
                              ].join(', '),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Insets.xxs),
          ExcludeSemantics(
            child: Row(
              children: [
                for (final (i, date) in months.indexed)
                  Expanded(
                    child: Text(
                      letter.format(date),
                      textAlign: TextAlign.center,
                      style: i + 1 == month
                          ? letterStyle?.copyWith(color: colors.ink, fontWeight: FontWeight.w700)
                          : letterStyle,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ColumnsPainter extends CustomPainter {
  new({
    required this.counts,
    required this.label,
    required this.scaler,
    required this.direction,
    required this.column,
    required this.baseline,
  });

  final List<int> counts;

  /// The busiest month's number.
  final TextSpan label;
  final TextScaler scaler;
  final TextDirection direction;
  final Color column;
  final Color baseline;

  /// Thin columns, never filling their twelfth of the width.
  static const double _maxWidth = 16;

  /// Rounded at the top, square on the baseline.
  static const double _radius = 4;

  /// So that a month with a record or two still shows.
  static const double _minHeight = 2;

  static Size measure(TextSpan label, TextScaler scaler, TextDirection direction) {
    final painter = TextPainter(text: label, textScaler: scaler, textDirection: direction)
      ..layout();
    final size = painter.size;
    painter.dispose();
    return size;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final peak = counts.reduce(math.max);
    final slot = size.width / 12;
    final width = math.min(_maxWidth, slot * 0.55);
    canvas.drawLine(
      Offset(0, size.height - 0.5),
      Offset(size.width, size.height - 0.5),
      Paint()
        ..color = baseline
        ..strokeWidth = 1,
    );
    if (peak == 0) return;

    final paint = Paint()..color = column;
    final mirror = direction == TextDirection.rtl;
    double centre(int i) => slot * ((mirror ? 11 - i : i) + 0.5);
    for (final (i, count) in counts.indexed) {
      if (count == 0) continue;
      final height = math.max(_minHeight, count / peak * MonthBars.plotHeight);
      final radius = Radius.circular(math.min(_radius, height / 2));
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(centre(i) - width / 2, size.height - height, width, height),
          topLeft: radius,
          topRight: radius,
        ),
        paint,
      );
    }

    // The busiest month's number, over its column and inside the chart.
    final busiest = counts.indexOf(peak);
    final text = TextPainter(text: label, textScaler: scaler, textDirection: direction)..layout();
    final left = math.max<double>(
      0,
      math.min(centre(busiest) - text.width / 2, size.width - text.width),
    );
    final top = size.height - MonthBars.plotHeight - MonthBars._labelGap - text.height;
    text
      ..paint(canvas, Offset(left, top))
      ..dispose();
  }

  @override
  bool shouldRepaint(_ColumnsPainter old) =>
      !listEquals(old.counts, counts) ||
      old.label != label ||
      old.scaler != scaler ||
      old.direction != direction ||
      old.column != column ||
      old.baseline != baseline;
}
