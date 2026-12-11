import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:lifer/app/format.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:material_ui/material_ui.dart';

/// Status-bar icons that read on [background], over a clear status bar.
SystemUiOverlayStyle overlayOn(Color background) =>
    (ThemeData.estimateBrightnessForColor(background) == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark)
        .copyWith(statusBarColor: const Color(0x00000000));

/// A main screen laid out like a folded map: a cover band across the top and
/// the sheet beneath.
///
/// The band scrolls away with the sheet, but a strip of its colour stays
/// behind the status bar, so the clock always sits on the cover. On a wide
/// screen the band and the sheet keep their content to one centred column
/// (see [Insets.measure]).
class CoverPage extends StatelessWidget {
  const new({required this.band, required this.slivers, super.key, this.color, this.controller});

  /// The band at the top, usually a [CoverBand].
  final Widget band;

  /// The sheet: what scrolls beneath the band.
  final List<Widget> slivers;

  /// The cover's colour: Explorer orange unless given, such as a group's ink.
  final Color? color;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final background = color ?? context.colors.cover;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayOn(background),
      child: Column(
        children: [
          ColoredBox(
            color: background,
            child: SizedBox(width: double.infinity, height: MediaQuery.paddingOf(context).top),
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: Measured(
                builder: (context, extra) {
                  final side = EdgeInsets.symmetric(horizontal: extra);
                  return CustomScrollView(
                    controller: controller,
                    slivers: [
                      // On a wide screen the cover still runs to the edges;
                      // what it holds keeps to the sheet's column.
                      SliverToBoxAdapter(
                        child: ColoredBox(
                          color: background,
                          child: Padding(padding: side, child: band),
                        ),
                      ),
                      for (final sliver in slivers)
                        if (sliver is SheetBleed)
                          sliver
                        else
                          SliverPadding(padding: side, sliver: sliver),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A sliver of a [CoverPage]'s sheet that runs edge to edge even on a wide
/// screen, such as a row you scroll sideways: it keeps its content to the
/// column with padding of its own, using [Measured]'s margin.
class SheetBleed extends StatelessWidget {
  const new({required this.sliver, super.key});

  final Widget sliver;

  @override
  Widget build(BuildContext context) => sliver;
}

/// The band itself: a block of the cover's colour holding a screen's title
/// and actions. Icon buttons inside take [foreground]; set text colours from
/// it as well.
class CoverBand extends StatelessWidget {
  const new({
    required this.child,
    super.key,
    this.color,
    this.foreground,
    this.padding = const EdgeInsetsDirectional.fromSTEB(
      Insets.screen,
      Insets.xxs,
      Insets.xxs,
      Insets.md,
    ),
  });

  final Widget child;

  /// Explorer orange unless given.
  final Color? color;

  /// Text and icons: the cover's own unless given.
  final Color? foreground;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = foreground ?? colors.onCover;
    return ColoredBox(
      color: color ?? colors.cover,
      child: Padding(
        padding: padding,
        child: IconButtonTheme(
          data: IconButtonThemeData(
            style: IconButton.styleFrom(
              foregroundColor: ink,
              minimumSize: const Size.square(Insets.touch),
            ),
          ),
          child: IconTheme.merge(
            data: IconThemeData(color: ink),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A screen's band with its title: back, when the screen was opened from
/// another, the title and its [actions] on the first line, and [below]
/// under the title in the band's own ink.
class TitleBand extends StatelessWidget {
  const new({
    required this.title,
    super.key,
    this.back = false,
    this.actions = const [],
    this.below = const [],
    this.color,
    this.foreground,
  });

  final String title;

  /// Shows a back button before the title.
  final bool back;
  final List<Widget> actions;
  final List<Widget> below;

  /// Explorer orange unless given, such as a group's ink.
  final Color? color;

  /// Text and icons: the cover's own unless given.
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final ink = foreground ?? context.colors.onCover;
    return CoverBand(
      color: color,
      foreground: ink,
      // With a back button, its glyph sits on the screen margin.
      padding: EdgeInsetsDirectional.fromSTEB(
        back ? Insets.xxs : Insets.screen,
        Insets.xxs,
        Insets.xxs,
        Insets.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Insets.touch),
            child: Row(
              children: [
                if (back) const BackButton(),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: context.textStyles.headlineLarge?.copyWith(color: ink),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                ...actions,
              ],
            ),
          ),
          if (below.isNotEmpty)
            Padding(
              padding: EdgeInsetsDirectional.only(start: back ? Insets.touch : 0, end: Insets.sm),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: ink),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: below),
              ),
            ),
        ],
      ),
    );
  }
}

/// One stop on a route through the tree: a group, or the species itself.
@immutable
class Waypoint {
  const new({required this.id, required this.label, required this.rank, this.italic = false});

  /// The taxon's ID.
  final String id;

  /// The name shown beside the waymark.
  final String label;

  /// Its rank, such as "Family", read out with the name.
  final String rank;

  /// Whether [label] is a scientific name to set in italic.
  final bool italic;
}

/// A species' lineage drawn as a waymarked footpath: a green dashed line
/// from its kingdom to the species, a waymark at each main rank, and the
/// names set above and below the path in turn so that they keep clear of
/// each other. Ground broken for the first time is washed in access-land
/// yellow, and its waymarks are orange.
///
/// Each waymark opens its group with [onOpen]. When the names will not fit
/// along the path, at large text sizes or on a narrow screen, the route
/// turns to run down the page instead.
class RouteLine extends StatelessWidget {
  const new({required this.waypoints, super.key, this.newFrom, this.onOpen});

  /// From the kingdom down to the species.
  final List<Waypoint> waypoints;

  /// The first waypoint on new ground: it and everything after it are new.
  /// Null when the whole route has been walked before.
  final int? newFrom;
  final ValueChanged<Waypoint>? onOpen;

  /// Space kept between two names on one side of the path.
  static const double _gap = 8;

  /// Height of the band the path and its waymarks run through.
  static const double _track = 28;

  /// Distance from a name to the path's band.
  static const double _lead = 2;

  bool _isNew(int i) => newFrom != null && i >= newFrom!;

  @override
  Widget build(BuildContext context) {
    if (waypoints.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = _AlongLayout.fit(
          context,
          waypoints,
          constraints.maxWidth,
          newFrom: newFrom,
          gap: _gap,
        );
        return layout == null ? _down(context) : _along(context, layout, constraints.maxWidth);
      },
    );
  }

  /// The route along the page: names above and below in turn.
  Widget _along(BuildContext context, _AlongLayout layout, double width) {
    final colors = context.colors;
    final trackTop = layout.topHeight + _lead;
    final height = trackTop + _track + _lead + layout.bottomHeight;
    final centre = trackTop + _track / 2;
    final xs = layout.xs;
    // A column to tap for each waymark: halfway to its neighbours, and never
    // narrower than a touch target, even where that means overlapping one.
    final columns = [
      for (var i = 0; i < xs.length; i++)
        () {
          const half = Insets.touch / 2;
          var left = math.min(i == 0 ? 0.0 : (xs[i - 1] + xs[i]) / 2, xs[i] - half);
          var right = math.max(i == xs.length - 1 ? width : (xs[i] + xs[i + 1]) / 2, xs[i] + half);
          left = math.max(0, math.min(left, width - Insets.touch));
          right = math.min(width, math.max(right, left + Insets.touch));
          return (left: left, width: right - left);
        }(),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: SizedBox(
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _RoutePainter(xs: xs, centre: centre, newFrom: newFrom, colors: colors),
              ),
            ),
            for (final label in layout.labels)
              Positioned(
                left: label.left,
                top: label.above ? layout.topHeight - label.height : trackTop + _track + _lead,
                width: label.width,
                child: ExcludeSemantics(child: label.text),
              ),
            for (var i = 0; i < xs.length; i++)
              Positioned(
                left: columns[i].left,
                width: columns[i].width,
                top: 0,
                bottom: 0,
                child: _WaypointButton(waypoint: waypoints[i], isNew: _isNew(i), onOpen: onOpen),
              ),
          ],
        ),
      ),
    );
  }

  /// The route down the page: a waymark and its name on each line.
  Widget _down(BuildContext context) {
    final colors = context.colors;
    final text = context.textStyles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, waypoint) in waypoints.indexed)
          _WaypointButton(
            waypoint: waypoint,
            isNew: _isNew(i),
            onOpen: onOpen,
            child: CustomPaint(
              painter: _DownPainter(
                isNew: _isNew(i),
                first: i == 0,
                last: i == waypoints.length - 1,
                newAbove: _isNew(i) && i > 0 && _isNew(i - 1),
                colors: colors,
                rtl: Directionality.of(context) == TextDirection.rtl,
              ),
              // Whole dashes tall, so the path runs on from row to row.
              child: FootpathRow(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 36, top: 6, bottom: 6, end: 8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: Insets.touch - 12),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${waypoint.rank}  ',
                              style: text.labelSmall?.copyWith(color: colors.muted),
                            ),
                            TextSpan(
                              text: waypoint.label,
                              style: _labelStyle(
                                context,
                                waypoint,
                                last: i == waypoints.length - 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

TextStyle _labelStyle(BuildContext context, Waypoint waypoint, {required bool last}) {
  final colors = context.colors;
  return context.textStyles.mapLabel.copyWith(
    color: last ? colors.ink : colors.ink2,
    fontWeight: last ? FontWeight.w600 : FontWeight.w500,
    fontStyle: waypoint.italic ? FontStyle.italic : FontStyle.normal,
  );
}

/// A waymark to tap: opens its group, and tells a screen reader its rank,
/// its name and whether it is new ground.
class _WaypointButton extends StatelessWidget {
  const new({required this.waypoint, required this.isNew, required this.onOpen, this.child});

  final Waypoint waypoint;
  final bool isNew;
  final ValueChanged<Waypoint>? onOpen;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final onOpen = this.onOpen;
    return Semantics(
      button: onOpen != null,
      label: '${waypoint.rank} ${waypoint.label}${isNew ? ', new ground' : ''}',
      excludeSemantics: true,
      onTap: onOpen == null ? null : () => onOpen(waypoint),
      child: InkWell(
        onTap: onOpen == null ? null : () => onOpen(waypoint),
        borderRadius: BorderRadius.circular(Radii.box),
        child: child ?? const SizedBox.expand(),
      ),
    );
  }
}

/// Where each name goes along the route, or null from [_AlongLayout.fit]
/// when they will not fit.
class _AlongLayout {
  const new({
    required this.xs,
    required this.labels,
    required this.topHeight,
    required this.bottomHeight,
  });

  /// The most lines a waypoint name may wrap to along the path before
  /// the route turns to run down the page instead.
  static const int _lines = 3;

  /// Lays the names out along a route [width] wide: alternately below and
  /// above the path, each centred on its waymark (the first and last flush
  /// with the ends), wrapped across up to [_lines] lines when long, and
  /// nudged apart where neighbours on one side meet. Null if a name would
  /// need more lines or they still collide.
  static _AlongLayout? fit(
    BuildContext context,
    List<Waypoint> waypoints,
    double width, {
    required int? newFrom,
    required double gap,
  }) {
    final n = waypoints.length;
    if (n < 2 || width < 200) return null;
    const inset = 10.0;
    final step = (width - inset * 2) / (n - 1);
    final xs = [for (var i = 0; i < n; i++) inset + step * i];
    // Names on one side sit two steps apart.
    final wrap = step * 2 - gap;
    if (wrap < 64) return null;
    final scaler = MediaQuery.textScalerOf(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final labels = <_Label>[];
    for (final (i, waypoint) in waypoints.indexed) {
      final last = i == n - 1;
      final style = _labelStyle(context, waypoint, last: last);
      // Measured by its longest line, so that the name laid out in that
      // width breaks where it broke here.
      final painter = TextPainter(
        text: TextSpan(text: waypoint.label, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: _lines,
        textWidthBasis: TextWidthBasis.longestLine,
      )..layout(maxWidth: wrap);
      final cut = painter.didExceedMaxLines;
      final w = painter.width.ceilToDouble() + 1;
      final h = painter.height.ceilToDouble();
      painter.dispose();
      if (cut) return null;
      // Counting back from the species, whose name goes above the path.
      final above = (n - 1 - i).isEven;
      final x = rtl ? width - xs[i] : xs[i];
      final left = switch (i) {
        0 => rtl ? width - w : 0.0,
        _ when last => rtl ? 0.0 : width - w,
        _ => (x - w / 2).clamp(0.0, width - w),
      };
      final align = switch (i) {
        0 => rtl ? TextAlign.right : TextAlign.left,
        _ when last => rtl ? TextAlign.left : TextAlign.right,
        _ => TextAlign.center,
      };
      labels.add(
        _Label(
          above: above,
          left: left,
          width: w,
          height: h,
          text: Text(
            waypoint.label,
            style: style,
            textAlign: align,
            textWidthBasis: TextWidthBasis.longestLine,
          ),
        ),
      );
    }

    // Nudge neighbours on each side apart where they meet, keeping each
    // name on the route.
    for (final above in [true, false]) {
      final side = labels.where((l) => l.above == above).toList()
        ..sort((a, b) => a.left.compareTo(b.left));
      for (var pass = 0; pass < 8; pass++) {
        var moved = false;
        for (var j = 1; j < side.length; j++) {
          final a = side[j - 1];
          final b = side[j];
          final overlap = a.left + a.width + gap - b.left;
          if (overlap <= 0.5) continue;
          moved = true;
          a.left = math.max(0, a.left - overlap / 2);
          b.left = math.min(width - b.width, a.left + a.width + gap);
        }
        if (!moved) break;
      }
      for (var j = 1; j < side.length; j++) {
        if (side[j - 1].left + side[j - 1].width + gap - side[j].left > 0.5) return null;
      }
    }

    double tallest(bool above) =>
        labels.where((l) => l.above == above).fold(0, (m, l) => math.max(m, l.height));
    return _AlongLayout(
      xs: rtl ? [for (final x in xs) width - x] : xs,
      labels: labels,
      topHeight: tallest(true),
      bottomHeight: tallest(false),
    );
  }

  /// Each waymark's distance from the left.
  final List<double> xs;
  final List<_Label> labels;
  final double topHeight;
  final double bottomHeight;
}

class _Label {
  new({
    required this.above,
    required this.left,
    required this.width,
    required this.height,
    required this.text,
  });

  final bool above;
  double left;
  final double width;
  final double height;
  final Widget text;
}

/// The path along the page: the new-ground wash, the dashed path, and the
/// waymarks.
class _RoutePainter extends CustomPainter {
  const new({required this.xs, required this.centre, required this.newFrom, required this.colors});

  /// Each waymark's distance from the left, already mirrored for
  /// right-to-left text.
  final List<double> xs;
  final double centre;
  final int? newFrom;
  final LiferColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final newFrom = this.newFrom;
    if (newFrom != null && newFrom < xs.length) {
      const reach = 12.0;
      final start = xs[newFrom];
      final end = xs.last;
      final rect = Rect.fromLTRB(
        math.max(0, math.min(start, end) - reach),
        centre - 11,
        math.min(size.width, math.max(start, end) + reach),
        centre + 11,
      );
      final wash = RRect.fromRectAndRadius(rect, const Radius.circular(11));
      canvas
        ..drawRRect(wash, Paint()..color = colors.access)
        ..drawRRect(
          wash,
          Paint()
            ..color = colors.accessEdge
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
    }
    Footpath.paint(canvas, Offset(xs.first, centre), Offset(xs.last, centre), colors.path);
    for (final (i, x) in xs.indexed) {
      Footpath.mark(canvas, Offset(x, centre), colors, isNew: newFrom != null && i >= newFrom);
    }
  }

  @override
  bool shouldRepaint(_RoutePainter old) =>
      old.xs != xs || old.centre != centre || old.newFrom != newFrom || old.colors != colors;
}

/// One stretch of the path down the page, and its waymark.
class _DownPainter extends CustomPainter {
  const new({
    required this.isNew,
    required this.first,
    required this.last,
    required this.newAbove,
    required this.colors,
    required this.rtl,
  });

  final bool isNew;
  final bool first;
  final bool last;

  /// Whether the wash carries on from the line above.
  final bool newAbove;
  final LiferColors colors;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final x = rtl ? size.width - 16 : 16.0;
    final y = size.height / 2;
    if (isNew) {
      final wash = RRect.fromRectAndCorners(
        Rect.fromLTRB(0, newAbove ? 0 : 2, size.width, last ? size.height - 2 : size.height),
        topLeft: Radius.circular(newAbove ? 0 : 11),
        topRight: Radius.circular(newAbove ? 0 : 11),
        bottomLeft: Radius.circular(last ? 11 : 0),
        bottomRight: Radius.circular(last ? 11 : 0),
      );
      canvas.drawRRect(wash, Paint()..color = colors.access);
    }
    Footpath.down(canvas, x, first ? y : 0, last ? y : size.height, colors.path);
    Footpath.mark(canvas, Offset(x, y), colors, isNew: isNew);
  }

  @override
  bool shouldRepaint(_DownPainter old) =>
      old.isNew != isNew ||
      old.first != first ||
      old.last != last ||
      old.newAbove != newAbove ||
      old.colors != colors ||
      old.rtl != rtl;
}

/// The footpath's marks, on the 4 dp unit: dashes 3 dp thick, 8 long with
/// gaps of 4, as rights of way are drawn on a walker's map, and waymarks
/// 12 across.
abstract final class Footpath {
  static const double width = 3;
  static const double dash = 8;
  static const double gap = 4;

  /// One dash and the gap after it.
  static const double period = dash + gap;

  /// A waymark's radius, to the middle of its ring.
  static const double waymark = 6;

  /// A path from [from] to [to] in green dashes.
  ///
  /// The dashes fall on a grid along the line, a dash starting every
  /// [period]; [start] is where [from] falls on it, 0 being the start of a
  /// dash. Pieces of one path drawn apart, such as down successive rows,
  /// meet in step when they agree on the grid.
  static void paint(Canvas canvas, Offset from, Offset to, Color color, {double start = 0}) {
    final length = (to - from).distance;
    if (length == 0) return;
    final direction = (to - from) / length;
    final pen = Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.butt;
    for (var d = -(start % period); d < length; d += period) {
      final double a = math.max(0, d);
      final b = math.min(length, d + dash);
      if (b > a) canvas.drawLine(from + direction * a, from + direction * b, pen);
    }
  }

  /// A path down a row from [top] to [bottom] at [x], with its dashes
  /// centred on every [period] from the row's top: rows whose heights are
  /// whole periods (see [FootpathRow]) join into one unbroken path.
  static void down(Canvas canvas, double x, double top, double bottom, Color color) =>
      paint(canvas, Offset(x, top), Offset(x, bottom), color, start: top + dash / 2);

  /// A waymark: a white disc ringed in path green where you have walked
  /// before, an orange one ringed in ink on new ground.
  static void mark(Canvas canvas, Offset at, LiferColors colors, {bool isNew = false}) {
    disc(
      canvas,
      at,
      fill: isNew ? colors.action : colors.sheet,
      ring: isNew ? colors.ink : colors.path,
      ringWidth: isNew ? 2 : 2.5,
    );
  }

  /// A waymark in colours of its own, such as a group's.
  static void disc(
    Canvas canvas,
    Offset at, {
    required Color fill,
    required Color ring,
    double ringWidth = 2.5,
  }) {
    canvas
      ..drawCircle(at, waymark, Paint()..color = fill)
      ..drawCircle(
        at,
        waymark,
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = ringWidth,
      );
  }
}

/// A row of a path drawn down the page, such as a line of your tree: as
/// tall as its child, rounded up to whole dashes of the path, so that the
/// path runs on unbroken from one row into the next.
///
/// The child is measured, then laid out at the rounded height, so it should
/// fill it: a [Row] that stretches, say. It must be able to answer for its
/// intrinsic height.
class FootpathRow extends SingleChildRenderObjectWidget {
  const new({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFootpathRow();
}

class _RenderFootpathRow extends RenderProxyBox {
  static double _rounded(double height) =>
      math.max(1, ((height - 0.01) / Footpath.period).ceil()) * Footpath.period;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _rounded(super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _rounded(super.computeMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final width = constraints.maxWidth;
    return constraints.constrain(Size(width, _rounded(child.getMaxIntrinsicHeight(width))));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    final width = constraints.maxWidth;
    final height = constraints.constrainHeight(_rounded(child.getMaxIntrinsicHeight(width)));
    child.layout(BoxConstraints.tightFor(width: width, height: height), parentUsesSize: true);
    size = child.size;
  }
}

/// Your list measured against its milestones, drawn as a map's scale bar:
/// five divisions, alternately ink and blank, the figures beneath them, and
/// an orange marker at your total.
///
/// Decorative: say the numbers in text beside it. It takes no taps, so a
/// touch target above it may reach into its margin.
class ScaleBar extends StatelessWidget {
  const new({required this.from, required this.to, required this.value, super.key});

  /// The last milestone passed, at the left end.
  final int from;

  /// The next milestone, at the right end.
  final int to;

  /// Your total.
  final int value;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final figure = context.textStyles.mapFigure;
    final line = scaler.scale(figure.fontSize! * figure.height!);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: SizedBox(
          height: line * 2 + 9 + 10 + 4,
          width: double.infinity,
          child: CustomPaint(
            painter: _ScalePainter(
              from: from,
              to: math.max(to, from + 1),
              value: value,
              colors: context.colors,
              figure: figure,
              scaler: scaler,
              line: line,
            ),
          ),
        ),
      ),
    );
  }
}

class _ScalePainter extends CustomPainter {
  const new({
    required this.from,
    required this.to,
    required this.value,
    required this.colors,
    required this.figure,
    required this.scaler,
    required this.line,
  });

  final int from;
  final int to;
  final int value;
  final LiferColors colors;
  final TextStyle figure;
  final TextScaler scaler;
  final double line;

  static const int _divisions = 5;
  static const double _bar = 10;

  TextPainter _text(String text, {bool bold = false}) => TextPainter(
    text: TextSpan(
      text: text,
      style: figure.copyWith(
        color: bold ? colors.ink : colors.ink2,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
      ),
    ),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final barTop = line + 9;
    final bar = Rect.fromLTWH(0, barTop, width, _bar);

    // The divisions, ink and blank in turn, inside one ink frame.
    for (var i = 0; i < _divisions; i++) {
      final segment = Rect.fromLTRB(
        width * i / _divisions,
        bar.top,
        width * (i + 1) / _divisions,
        bar.bottom,
      );
      canvas.drawRect(segment, Paint()..color = i.isEven ? colors.ink : colors.sheet);
    }
    canvas.drawRect(
      bar,
      Paint()
        ..color = colors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // The figures under each division: all of them if they fit, else the ends.
    final span = to - from;
    final figures = [
      for (var i = 0; i <= _divisions; i++) _text(Format.count(from + span * i ~/ _divisions)),
    ];
    final widest = figures.fold<double>(0, (m, p) => math.max(m, p.width));
    final all = widest + 6 <= width / _divisions;
    for (final (i, painter) in figures.indexed) {
      if (!all && i != 0 && i != _divisions) continue;
      final x = width * i / _divisions;
      final left = (x - painter.width / 2).clamp(0.0, width - painter.width);
      painter.paint(canvas, Offset(left, bar.bottom + 4));
    }
    for (final painter in figures) {
      painter.dispose();
    }

    // The marker at your total, and its figure above.
    final share = ((value - from) / span).clamp(0.0, 1.0);
    final x = (width * share).clamp(6.0, width - 6);
    final marker = Path()
      ..moveTo(x, barTop - 1)
      ..lineTo(x - 6, barTop - 9)
      ..lineTo(x + 6, barTop - 9)
      ..close();
    canvas
      ..drawPath(marker, Paint()..color = colors.action)
      ..drawPath(
        marker,
        Paint()
          ..color = colors.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round,
      );
    final total = _text(Format.count(value), bold: true);
    total.paint(canvas, Offset((x - total.width / 2).clamp(0.0, width - total.width), 0));
    total.dispose();
  }

  @override
  bool shouldRepaint(_ScalePainter old) =>
      old.from != from ||
      old.to != to ||
      old.value != value ||
      old.colors != colors ||
      old.scaler != scaler ||
      old.line != line;
}

/// One group's tab on the rail: its species on your list.
@immutable
class RailTab {
  const new({required this.group, required this.count});

  final LifeGroup group;
  final int count;
}

/// The tabs' heights, top to bottom: each in proportion to its count, with
/// [gap] between them, within [height]. None is shorter than [least], so it
/// can be found, and none taller than [most], so a short list stays a row of
/// tabs rather than a wall of colour.
List<double> railHeights(
  List<int> counts,
  double height, {
  double gap = TabRail.gap,
  double least = 16,
  double most = 160,
}) {
  final n = counts.length;
  if (n == 0) return const [];
  final room = height - gap * (n - 1);
  final biggest = counts.reduce(math.max);
  if (room <= least * n || biggest <= 0) {
    return List.filled(n, math.max(0, math.min(most, room / n)));
  }
  // The height of one species: as much as fills the room once the smallest
  // tabs are held at the least…
  final held = List<bool>.filled(n, false);
  double unit;
  while (true) {
    var shared = 0;
    var holding = 0;
    for (var i = 0; i < n; i++) {
      if (held[i]) {
        holding += 1;
      } else {
        shared += counts[i];
      }
    }
    unit = (room - least * holding) / shared;
    var changed = false;
    for (var i = 0; i < n; i++) {
      if (!held[i] && counts[i] * unit < least) {
        held[i] = true;
        changed = true;
      }
    }
    if (!changed) break;
  }
  // …and no more than lets the biggest reach the most.
  unit = math.min(unit, most / biggest);
  return [for (final count in counts) math.max(least, count * unit)];
}

/// Your list's groups as tabs down the sheet's right edge, like the thumb
/// index cut into a field guide's fore-edge: one tab per group you have
/// seen, each as tall as its share of your species, and the [current]
/// group's tab pulled out further.
///
/// Tap a tab, or slide a finger along the rail and let go, to open that
/// group with [onOpen]. While a finger is on the rail, a label beside it
/// names the group beneath, so the smallest tabs can be found too.
class TabRail extends StatefulWidget {
  const new({required this.tabs, required this.onOpen, super.key, this.current});

  /// Top to bottom.
  final List<RailTab> tabs;

  /// The group pulled out, such as your latest sighting's.
  final LifeGroup? current;
  final ValueChanged<LifeGroup> onOpen;

  /// The rail's width, which is also the width of the touch strip.
  static const double width = Insets.touch;

  /// How far a tab reaches in from the edge, and the pulled-out tab.
  static const double _tab = 32;
  static const double _out = 40;

  /// The gap between tabs.
  static const double gap = 4;

  @override
  State<TabRail> createState() => _TabRailState();
}

class _TabRailState extends State<TabRail> {
  final _link = LayerLink();
  final _callout = OverlayPortalController();

  /// The tab under the finger.
  int? _held;
  double _heldAt = 0;
  List<double> _tops = const [];
  List<double> _heights = const [];

  int? _tabAt(double y) {
    for (var i = 0; i < _tops.length; i++) {
      if (y < _tops[i] + _heights[i] + TabRail.gap / 2) return i;
    }
    return _tops.isEmpty ? null : _tops.length - 1;
  }

  void _hold(double y, {required bool slide}) {
    final i = _tabAt(y);
    if (i == null) return;
    if (i != _held && _held != null) unawaited(HapticFeedback.selectionClick());
    setState(() {
      _held = i;
      _heldAt = _tops[i] + _heights[i] / 2;
    });
    if (slide && !_callout.isShowing) _callout.show();
  }

  void _release({required bool open}) {
    final held = _held;
    if (_callout.isShowing) _callout.hide();
    setState(() => _held = null);
    if (open && held != null && held < widget.tabs.length) {
      widget.onOpen(widget.tabs[held].group);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tabs = widget.tabs;
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        _heights = railHeights([for (final tab in tabs) tab.count], height);
        _tops = [for (var i = 0, y = 0.0; i < tabs.length; y += _heights[i] + TabRail.gap, i++) y];
        final used = _tops.isEmpty ? 0.0 : _tops.last + _heights.last;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        // The rail is only as tall as its tabs, so the sheet below it still
        // takes touches.
        return Align(
          alignment: AlignmentDirectional.topEnd,
          child: CompositedTransformTarget(
            link: _link,
            child: OverlayPortal(
              controller: _callout,
              overlayChildBuilder: (context) {
                final held = _held;
                if (held == null || held >= tabs.length) return const SizedBox.shrink();
                return CompositedTransformFollower(
                  link: _link,
                  targetAnchor: rtl ? Alignment.topRight : Alignment.topLeft,
                  followerAnchor: rtl ? Alignment.centerLeft : Alignment.centerRight,
                  offset: Offset(rtl ? Insets.xs : -Insets.xs, _heldAt),
                  child: Align(
                    alignment: rtl ? Alignment.centerLeft : Alignment.centerRight,
                    widthFactor: 1,
                    heightFactor: 1,
                    child: _Callout(tab: tabs[held]),
                  ),
                );
              },
              child: Semantics(
                container: true,
                label: 'Your list by group',
                explicitChildNodes: true,
                child: SizedBox(
                  width: TabRail.width,
                  height: used,
                  child: Stack(
                    children: [
                      for (final (i, tab) in tabs.indexed)
                        PositionedDirectional(
                          end: 0,
                          top: _tops[i],
                          height: _heights[i],
                          child: _Tab(
                            tab: tab,
                            out: tab.group == widget.current || i == _held,
                            colors: colors,
                          ),
                        ),
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          excludeFromSemantics: true,
                          onTapDown: (details) => _hold(details.localPosition.dy, slide: false),
                          onTapUp: (_) => _release(open: true),
                          onTapCancel: () => _release(open: false),
                          onVerticalDragStart: (details) =>
                              _hold(details.localPosition.dy, slide: true),
                          onVerticalDragUpdate: (details) =>
                              _hold(details.localPosition.dy, slide: true),
                          onVerticalDragEnd: (_) => _release(open: true),
                          onVerticalDragCancel: () => _release(open: false),
                        ),
                      ),
                      // One button per tab for screen readers.
                      for (final (i, tab) in tabs.indexed)
                        Positioned(
                          left: 0,
                          right: 0,
                          top: _tops[i],
                          height: _heights[i],
                          child: Semantics(
                            button: true,
                            label: '${tab.group.label}, ${_species(tab.count)}',
                            hint: 'Opens ${tab.group.label} in the tree',
                            onTap: () => widget.onOpen(tab.group),
                            child: const SizedBox.expand(),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

String _species(int count) => count == 1 ? '1 species' : '${Format.count(count)} species';

/// One tab: the group's ink, its name and count set up the tab when there
/// is room, the count alone when there is room for that.
class _Tab extends StatelessWidget {
  const new({required this.tab, required this.out, required this.colors});

  final RailTab tab;

  /// Pulled out: the current group, or the one under the finger.
  final bool out;
  final LiferColors colors;

  /// The room across a tab for its label's line.
  static const double _across = TabRail._tab - Insets.xs;

  @override
  Widget build(BuildContext context) {
    final group = tab.group;
    final fill = colors.groupFill(group);
    final ink = colors.onGroupFill(group);
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        final style = context.textStyles.mapLabel.copyWith(color: ink, fontWeight: FontWeight.w600);
        // The label grows with the text size until its line fills the tab's
        // width. Past that, a held tab's callout says it at full size, as a
        // tab bar's large-content viewer does.
        final scaler = MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: _across / (style.fontSize! * style.height!));
        String? fits(String text) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: TextDirection.ltr,
            textScaler: scaler,
            maxLines: 1,
          )..layout();
          final ok = painter.width + 12 <= height;
          painter.dispose();
          return ok ? text : null;
        }

        final label =
            fits('${group.label} ${Format.count(tab.count)}') ?? fits(Format.count(tab.count));
        const radius = Radius.circular(Radii.box);
        // A tab too pale to stand out on the sheet takes an edge of its
        // darker ink.
        final faint = (fill.computeLuminance() - colors.sheet.computeLuminance()).abs() < 0.3;
        return AnimatedContainer(
          duration: Motion.of(context, Motion.micro),
          curve: Motion.easeOut,
          width: out ? TabRail._out : TabRail._tab,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: const BorderRadiusDirectional.horizontal(start: radius)
                .resolve(Directionality.of(context)),
            border: faint ? Border.all(color: colors.groupLine(group)) : null,
          ),
          alignment: Alignment.center,
          child: label == null
              ? null
              : RotatedBox(
                  quarterTurns: 1,
                  child: Text(
                    label,
                    style: style,
                    textScaler: scaler,
                    maxLines: 1,
                    softWrap: false,
                  ),
                ),
        );
      },
    );
  }
}

/// The label beside the rail while a finger is on it.
class _Callout extends StatelessWidget {
  const new({required this.tab});

  final RailTab tab;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.groupFill(tab.group),
      elevation: 3,
      borderRadius: BorderRadius.circular(Radii.box),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Insets.sm, vertical: Insets.xs),
        child: Text(
          '${tab.group.label} · ${_species(tab.count)}',
          style: context.textStyles.labelLarge?.copyWith(
            color: colors.onGroupFill(tab.group),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
