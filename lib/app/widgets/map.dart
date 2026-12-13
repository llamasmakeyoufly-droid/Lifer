import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/field_guide.dart';
import 'package:material_ui/material_ui.dart';

/// Status-bar icons that read on [background], over a clear status bar.
SystemUiOverlayStyle overlayOn(Color background) =>
    (ThemeData.estimateBrightnessForColor(background) == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark)
        .copyWith(statusBarColor: const Color(0x00000000));

/// A main screen with a scrolling header and one measured content column.
///
/// The header scrolls with the content below the status bar. Wider screens
/// keep both in a single column (see [Insets.measure]).
class CoverPage extends StatelessWidget {
  const new({required this.band, required this.slivers, super.key});

  /// The band at the top, usually a [CoverBand].
  final Widget band;

  /// The sheet: what scrolls beneath the band.
  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) {
    final background = context.colors.sheet;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayOn(background),
      child: SafeArea(
        child: Measured(
          builder: (context, extra) {
            final side = EdgeInsets.symmetric(horizontal: extra);
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(padding: side, child: band),
                ),
                for (final sliver in slivers) SliverPadding(padding: side, sliver: sliver),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The header and its actions share the page background.
class CoverBand extends StatelessWidget {
  const new({
    required this.child,
    super.key,
    this.padding = const EdgeInsetsDirectional.fromSTEB(
      Insets.screen,
      Insets.xxs,
      Insets.xxs,
      Insets.md,
    ),
  });

  final Widget child;

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(padding: padding, child: child);
  }
}

/// A screen's band with its title: back, when the screen was opened from
/// another, the title and its [actions] on the first line, and [below]
/// under the title in the band's own ink.
///
/// When a word of the title would not fit beside the back button and the
/// actions, as with large text, the title takes a line of its own under
/// them rather than breaking mid-word.
class TitleBand extends StatelessWidget {
  const new({
    required this.title,
    super.key,
    this.back = false,
    this.scene,
    this.swift = false,
    this.maxLines = 2,
    this.actions = const [],
    this.below = const [],
  });

  final String title;

  /// Shows a back button before the title.
  final bool back;
  final FieldScene? scene;

  /// Sets the title as the main tabs do, after the swift, for a tab without
  /// a panorama. Android only, like [scene].
  final bool swift;

  /// The most lines the title takes before it is cut short.
  final int maxLines;

  /// Buttons after the title, each a touch target wide.
  final List<Widget> actions;
  final List<Widget> below;

  @override
  Widget build(BuildContext context) {
    final android = context.isAndroid;
    final scene = android ? this.scene : null;
    final tab = scene != null || (android && swift);
    final ink = context.colors.ink;
    final style = !tab
        ? context.textStyles.headlineLarge?.copyWith(color: android ? context.colors.link : ink)
        : context.textStyles.wordmark.copyWith(
            color: context.colors.link,
            fontSize: 29,
            letterSpacing: -0.9,
          );
    return CoverBand(
      // With a back button, its glyph sits on the screen margin.
      padding: EdgeInsetsDirectional.fromSTEB(
        back ? Insets.xxs : Insets.screen,
        tab ? Insets.xs : Insets.xxs,
        scene == null ? Insets.xxs : Insets.screen,
        scene == null ? Insets.md : Insets.xxs,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final buttons = (actions.length + 1) * Insets.touch;
          final ownLine = back && _widestWord(context, style) > constraints.maxWidth - buttons;
          // On a line of its own, the title starts on the screen margin, under
          // the back button's glyph, and what is below it follows.
          const margin = Insets.screen - Insets.xxs;
          final heading = Semantics(
            header: true,
            child: Text(title, style: style, maxLines: maxLines, overflow: TextOverflow.ellipsis),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: Insets.touch),
                child: Row(
                  children: [
                    if (back) const BackButton(),
                    if (tab) ...[const SwiftMark(), const SizedBox(width: Insets.xxs)],
                    if (ownLine) const Spacer() else Expanded(child: heading),
                    ...actions,
                  ],
                ),
              ),
              if (ownLine)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: margin, end: Insets.sm),
                  child: heading,
                ),
              if (scene != null) ...[
                const SizedBox(height: Insets.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(Radii.sheet),
                  child: AspectRatio(aspectRatio: 3, child: FieldLandscape(scene)),
                ),
                if (below.isNotEmpty) const SizedBox(height: Insets.md),
              ],
              if (below.isNotEmpty)
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: !back
                        ? 0
                        : ownLine
                        ? margin
                        : Insets.touch,
                    end: Insets.sm,
                  ),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: ink),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: below),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// The width of the title's longest word, set in [style].
  double _widestWord(BuildContext context, TextStyle? style) {
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );
    final merged = DefaultTextStyle.of(context).style.merge(style);
    var widest = 0.0;
    for (final word in title.split(RegExp(r'\s+'))) {
      painter
        ..text = TextSpan(text: word, style: merged)
        ..layout();
      widest = math.max(widest, painter.width);
    }
    painter.dispose();
    return widest;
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

/// A species' lineage drawn as a fine, continuous branch
/// from its kingdom to the species, a waymark at each main rank, and the
/// names set above and below the path in turn so that they keep clear of
/// each other. New branches use a pale wash and filled nodes.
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

/// The path along the page: the new-branch wash, the line, and the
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
      canvas.drawRRect(wash, Paint()..color = colors.access);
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

/// Fine, continuous branches with small nodes. A filled node distinguishes
/// a new branch without another accent colour or a heavy outline.
abstract final class Footpath {
  static const double width = 1.5;

  /// The vertical rhythm shared by adjacent rows.
  static const double period = 4;
  static const double waymark = 4;

  static void paint(Canvas canvas, Offset from, Offset to, Color color) {
    canvas.drawLine(
      from,
      to,
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  static void down(Canvas canvas, double x, double top, double bottom, Color color) =>
      paint(canvas, Offset(x, top), Offset(x, bottom), color);

  static void mark(Canvas canvas, Offset at, LiferColors colors, {bool isNew = false}) {
    disc(
      canvas,
      at,
      fill: isNew ? colors.action : colors.sheet,
      ring: isNew ? colors.action : colors.path,
    );
  }

  /// A waymark in colours of its own, such as a group's.
  static void disc(
    Canvas canvas,
    Offset at, {
    required Color fill,
    required Color ring,
    double ringWidth = 1.5,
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

/// A tree row as tall as its child, rounded to the shared 4 dp rhythm.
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
