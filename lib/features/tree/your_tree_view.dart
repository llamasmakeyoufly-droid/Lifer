import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifer/app/format.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/shell.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/map.dart';
import 'package:lifer/app/widgets/taxon_widgets.dart';
import 'package:lifer/data/repositories/life_list_repository.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/features/tree/tree_providers.dart';
import 'package:lifer/features/tree/your_tree.dart';
import 'package:material_ui/material_ui.dart';

/// Room for each level of the tree, from one branch to the next.
const double _step = 20;

/// The middle of the column where a line at [depth] has its waymark.
double _column(int depth) => depth * _step + _step / 2;

/// Space above and below a group's name.
const double _padding = 14;

/// The height of a group's name, one line of it, before text scaling.
const double _nameLine = 20;

/// The line under the Tree tab's title when it shows your tree.
String yourTreeIntro(YourTree? tree) {
  final total = tree == null ? 0 : tree.root.count + tree.unplaced.length;
  if (tree == null || total == 0) return "The species you've seen, and how they're related.";
  final groups = [
    for (final (:rank, :count) in tree.breadth())
      '${Format.count(count)} ${count == 1 ? rank : _plural(rank)}',
  ];
  final species = '${Format.count(total)} species';
  if (groups.isEmpty) return "Your $species, and how they're related.";
  final last = groups.removeLast();
  final list = groups.isEmpty ? last : '${groups.join(', ')} and $last';
  return 'Your $species, and how they branch: $list.';
}

String _plural(String rank) => switch (rank) {
  'class' => 'classes',
  'family' => 'families',
  _ => '${rank}s',
};

/// Your tree, as slivers to go under the Tree tab's title: Life at the root,
/// and from it a waymarked footpath to each species you have seen, through
/// its kingdom, class, order and family. Your latest lifer's new ground is
/// washed in access-land yellow, with orange waymarks, as on its route.
class YourTreeSliver extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(yourTreeProvider);
    final tree = async.value;
    if (tree == null) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(Insets.xl),
          child: Center(
            child: async.hasError
                ? MessageView(
                    icon: Icons.error_outline,
                    title: "Can't draw your tree",
                    message: '${async.error}',
                  )
                : const CircularProgressIndicator(),
          ),
        ),
      );
    }
    if (tree.isEmpty) return const SliverToBoxAdapter(child: _EmptyTree());

    // A row for each group on a line, so each has its own waymark.
    final rows = [
      for (final line in tree.lines(collapsed: ref.watch(collapsedGroupsProvider)))
        if (line case GroupLine(isRoot: false, :final chain))
          for (var i = 0; i < chain.length; i++) (line: line, index: i)
        else
          (line: line, index: 0),
    ];
    bool isNew(int i) => i >= 0 && i < rows.length && rows[i].line.isNew;
    return SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(Insets.screen, Insets.md, Insets.xs, 0),
          sliver: SliverList.builder(
            itemCount: rows.length,
            itemBuilder: (context, i) {
              final (:line, :index) = rows[i];
              final wash = isNew(i) ? (above: isNew(i - 1), below: isNew(i + 1)) : null;
              return switch (line) {
                final GroupLine line when line.isRoot => _LifeRow(line: line),
                final GroupLine line => _GroupRow(line: line, index: index, wash: wash),
                final SpeciesLine line => _SpeciesRow(
                  entry: line.entry,
                  depth: line.depth,
                  line: line,
                  wash: wash,
                ),
              };
            },
          ),
        ),
        if (tree.unplaced.isNotEmpty) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.xl, Insets.screen, Insets.xs),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const GroupLabel('Not in the tree yet'),
                  const SizedBox(height: Insets.xxs),
                  Text(
                    'They take their place once their classification has downloaded, '
                    'the next time Lifer is online.',
                    style: context.textStyles.bodySmall?.copyWith(color: context.colors.muted),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsetsDirectional.only(start: Insets.screen, end: Insets.xs),
            sliver: SliverList.builder(
              itemCount: tree.unplaced.length,
              itemBuilder: (context, i) => _SpeciesRow(entry: tree.unplaced[i], depth: 0),
            ),
          ),
        ],
        // Clear of the Log sighting button.
        SliverToBoxAdapter(child: SizedBox(height: LogSightingButton.clearanceOf(context))),
      ],
    );
  }
}

/// How a new-ground row joins the yellow wash: whether the wash runs on
/// from the row above, and on to the row below.
typedef _Wash = ({bool above, bool below});

/// Where a group's waymark sits down its row: level with the middle of the
/// name's first line.
double _nodeY(BuildContext context) =>
    _padding + MediaQuery.textScalerOf(context).scale(_nameLine) / 2;

/// The name style of the groups on the tree: the map's condensed face, the
/// lowest group on a line set firmer, as the end of a route is.
TextStyle _nameStyle(BuildContext context, {required bool firm}) {
  final colors = context.colors;
  return context.textStyles.mapLabel.copyWith(
    fontSize: 16,
    height: _nameLine / 16,
    fontWeight: firm ? FontWeight.w600 : FontWeight.w500,
    color: firm ? colors.ink : colors.ink2,
  );
}

/// The count of species of yours beneath a line.
Widget _count(BuildContext context, int count) => Text(
  Format.count(count),
  style: context.textStyles.labelMedium?.copyWith(
    color: context.colors.ink2,
    fontFeatures: const [FontFeature.tabularFigures()],
  ),
);

/// The root of the tree, Life, where every path starts.
class _LifeRow extends StatelessWidget {
  const new({required this.line});

  final GroupLine line;

  @override
  Widget build(BuildContext context) {
    final nodeY = _nodeY(context);
    return Semantics(
      label: 'Life, ${Format.count(line.count)} species of yours',
      excludeSemantics: true,
      child: CustomPaint(
        painter: _PathPainter(
          line: line,
          first: true,
          continues: line.open,
          mark: const _Life(),
          nodeY: nodeY,
          reach: 0,
          colors: context.colors,
          rtl: Directionality.of(context) == TextDirection.rtl,
        ),
        child: FootpathRow(
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: _column(0) + Footpath.waymark + Insets.xs,
              top: _padding,
              bottom: _padding,
              end: _foldButton,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text('Life', style: _nameStyle(context, firm: true))),
                const SizedBox(width: Insets.xs),
                Padding(padding: const EdgeInsets.only(top: 1), child: _count(context, line.count)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One group on a line of the tree: its waymark, its name in the map's
/// condensed face and its rank. A line holds a run of groups where nothing
/// else branches off, a row each; the lowest carries the count of species
/// beneath it and the button that folds them away.
///
/// Tapping a group opens it in All life, with everything in it you have not
/// seen yet.
class _GroupRow extends ConsumerWidget {
  const new({required this.line, required this.index, this.wash});

  final GroupLine line;

  /// Which group of the line's [GroupLine.chain] this row is.
  final int index;
  final _Wash? wash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.textStyles;
    final colors = context.colors;
    final scientificFirst = ref.watch(settingsProvider.select((s) => s.scientificNamesFirst));
    final taxon = line.chain[index];
    final lowest = index == line.chain.length - 1;
    final name = scientificFirst ? taxon.scientificName : taxon.displayName;
    final other = !taxon.hasCommonName
        ? null
        : scientificFirst
        ? taxon.displayName
        : taxon.scientificName;
    final rank = rankLabel(taxon.rank);
    final count = Format.count(line.count);
    final label = [
      name,
      [rank.toLowerCase(), ?other].join(' '),
      '$count species of yours',
      if (line.isNew) 'new ground',
    ].join(', ');
    final nodeY = _nodeY(context);
    final group = LifeGroup.values.where((g) => g.taxonId == taxon.id && _marksGroup(g));

    return CustomPaint(
      painter: _PathPainter(
        line: line,
        first: index == 0,
        continues: !lowest || line.open,
        mark: switch (group.firstOrNull) {
          _ when line.isNew => const _NewGround(),
          final group? => _GroupRoot(group),
          null => const _Walked(),
        },
        nodeY: nodeY,
        reach: _column(line.depth) - Footpath.waymark,
        wash: wash,
        colors: colors,
        rtl: Directionality.of(context) == TextDirection.rtl,
      ),
      child: FootpathRow(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: PressableSurface(
                label: label,
                onTap: () => unawaited(context.push(Routes.treeAt(taxon.id))),
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: _column(line.depth) + Footpath.waymark + Insets.xs,
                    top: _padding,
                    bottom: _padding,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: name,
                                style: _nameStyle(context, firm: lowest).copyWith(
                                  fontStyle: taxon.isItalic && (scientificFirst || other == null)
                                      ? FontStyle.italic
                                      : null,
                                ),
                              ),
                              TextSpan(text: '  $rank'),
                              if (other != null)
                                TextSpan(
                                  text: ' $other',
                                  style: TextStyle(
                                    fontStyle: taxon.isItalic && !scientificFirst
                                        ? FontStyle.italic
                                        : null,
                                  ),
                                ),
                            ],
                          ),
                          style: text.labelSmall?.copyWith(color: colors.muted),
                        ),
                      ),
                      if (lowest) ...[
                        const SizedBox(width: Insets.xs),
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: _count(context, line.count),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (lowest && line.collapsible)
              Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.only(top: math.max(0, nodeY - _foldButton / 2)),
                  child: Semantics(
                    expanded: line.open,
                    child: IconButton(
                      onPressed: () => ref.read(collapsedGroupsProvider.notifier).toggle(line.key),
                      tooltip: '${line.open ? 'Collapse' : 'Expand'} $name',
                      icon: Icon(line.open ? Icons.expand_less : Icons.expand_more, size: 20),
                      color: colors.muted,
                      constraints: const BoxConstraints.tightFor(
                        width: _foldButton,
                        height: _foldButton,
                      ),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ),
              )
            else
              const SizedBox(width: _foldButton),
          ],
        ),
      ),
    );
  }
}

/// Whether a group's own waymark takes its colour: the groups with a tab of
/// their own, not the catch-alls.
bool _marksGroup(LifeGroup group) => group != LifeGroup.otherAnimals && group != LifeGroup.other;

/// The width of the button that folds a group, and the touch target it fills.
const double _foldButton = Insets.touch;

/// A species at a tip of the tree, which opens its page.
class _SpeciesRow extends StatelessWidget {
  const new({required this.entry, required this.depth, this.line, this.wash});

  final LifeListEntry entry;
  final int depth;

  /// Where it sits in the tree, to draw the path to it. Null for a species
  /// shown outside the tree.
  final SpeciesLine? line;
  final _Wash? wash;

  static const double _thumb = 40;
  static const double _padding = 4;

  @override
  Widget build(BuildContext context) {
    final species = entry.species;
    final line = this.line;
    final start = line == null ? 0.0 : _column(depth) - 2;
    final row = Padding(
      padding: EdgeInsetsDirectional.only(
        start: start,
        top: _padding,
        bottom: _padding,
        end: Insets.sm,
      ),
      child: Row(
        children: [
          TaxonThumb(photo: entry.photo, group: species.group, size: _thumb),
          const SizedBox(width: Insets.sm),
          Expanded(child: TaxonNameText(taxon: species, showRank: false, maxLines: 2)),
        ],
      ),
    );
    final names = species.hasCommonName
        ? '${species.displayName}, ${species.scientificName}'
        : species.scientificName;
    return PressableSurface(
      label: line?.isNew ?? false ? '$names, your latest lifer' : names,
      onTap: () => unawaited(context.push(Routes.taxon(species.id))),
      child: line == null
          ? row
          : CustomPaint(
              painter: _PathPainter(
                line: line,
                first: true,
                continues: false,
                mark: null,
                nodeY: null,
                reach: start,
                wash: wash,
                colors: context.colors,
                rtl: Directionality.of(context) == TextDirection.rtl,
              ),
              child: FootpathRow(child: row),
            ),
    );
  }
}

/// What marks a group's place on the path.
sealed class _Mark {
  const new();
}

/// Life, where every path starts: a solid disc in ink.
final class _Life extends _Mark {
  const new();
}

/// A group you had walked before your latest lifer: a white waymark.
final class _Walked extends _Mark {
  const new();
}

/// A group your latest lifer was your first of: an orange waymark.
final class _NewGround extends _Mark {
  const new();
}

/// An everyday group's own taxon, such as the birds' class: a waymark in the
/// group's colour, the colour of its tab on Home.
final class _GroupRoot extends _Mark {
  const new(this.group);

  final LifeGroup group;
}

/// The path through one row of the tree, drawn in the margin before it:
/// the paths passing by to later relatives, the path into this row from
/// its parent, and for a group its waymark and the path on down to what
/// is beneath it. A new-ground row lies on the yellow wash.
class _PathPainter extends CustomPainter {
  new({
    required this.line,
    required this.first,
    required this.continues,
    required this.mark,
    required this.nodeY,
    required this.reach,
    required this.colors,
    required this.rtl,
    this.wash,
  });

  final TreeLine line;

  /// Whether this is the line's first row, which the path from the parent
  /// comes into.
  final bool first;

  /// Whether the path goes on down from this row's waymark.
  final bool continues;

  /// This row's waymark; null for a species, whose photo ends the path.
  final _Mark? mark;

  /// How far down the row the waymark, and the path into it, sit; null for
  /// halfway.
  final double? nodeY;

  /// Where the path into this row ends: the waymark's edge, or the photo's.
  final double reach;
  final _Wash? wash;
  final LiferColors colors;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    double x(double from) => rtl ? size.width - from : from;
    final y = nodeY ?? size.height / 2;
    final path = colors.path;
    final depth = line.depth;

    final wash = this.wash;
    if (wash != null) {
      // The wash starts at the new ground's column: this row's, or for the
      // lifer itself, its parent's.
      final column = line is SpeciesLine ? depth - 1 : depth;
      final start = _column(column) - Footpath.waymark - Insets.xs;
      final rect = Rect.fromLTRB(
        rtl ? 2 : start,
        wash.above ? -Insets.md : Insets.xxs,
        rtl ? size.width - start : size.width - 2,
        wash.below ? size.height + Insets.md : size.height - Insets.xxs,
      );
      final shape = RRect.fromRectAndRadius(rect, const Radius.circular(Insets.sm));
      canvas
        ..save()
        ..clipRect(Offset.zero & size)
        ..drawRRect(shape, Paint()..color = colors.access)
        ..drawRRect(
          shape,
          Paint()
            ..color = colors.accessEdge
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        )
        ..restore();
    }

    for (final (column, carriesOn) in line.trail.indexed) {
      if (carriesOn) Footpath.down(canvas, x(_column(column)), 0, size.height, path);
    }

    if (depth > 0) {
      final from = x(_column(depth - 1));
      if (first) {
        // The parent's path comes down to this row and turns into it, and
        // goes on past it unless this is the last row beneath the parent.
        Footpath.down(canvas, from, 0, line.last ? y : size.height, path);
        Footpath.paint(canvas, Offset(from, y), Offset(x(reach), y), path);
        // A square corner, so the turn joins wherever it falls in the dashes.
        canvas.drawRect(
          Rect.fromCenter(center: Offset(from, y), width: Footpath.width, height: Footpath.width),
          Paint()..color = path,
        );
      } else if (!line.last) {
        Footpath.down(canvas, from, 0, size.height, path);
      }
    }

    final mark = this.mark;
    if (mark == null) return;
    final at = Offset(x(_column(depth)), y);
    if (!first) Footpath.down(canvas, at.dx, 0, y, path);
    if (continues) Footpath.down(canvas, at.dx, y, size.height, path);
    switch (mark) {
      case _Life():
        Footpath.disc(canvas, at, fill: colors.ink, ring: colors.ink);
      case _Walked():
        Footpath.mark(canvas, at, colors);
      case _NewGround():
        Footpath.mark(canvas, at, colors, isNew: true);
      case _GroupRoot(:final group):
        Footpath.disc(canvas, at, fill: colors.groupFill(group), ring: colors.groupLine(group));
    }
  }

  @override
  bool shouldRepaint(_PathPainter old) =>
      old.line != line ||
      old.first != first ||
      old.continues != continues ||
      old.mark.runtimeType != mark.runtimeType ||
      old.nodeY != nodeY ||
      old.reach != reach ||
      old.wash != wash ||
      old.colors != colors ||
      old.rtl != rtl;
}

/// What your tree says before you have seen anything.
class _EmptyTree extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.textStyles;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.xl, Insets.screen, Insets.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your tree starts with one species', style: text.titleLarge),
          const SizedBox(height: Insets.xs),
          Text(
            'Each species you log grows a branch to it, through its kingdom, class, order '
            'and family, joined to everything else you have seen.',
            style: text.bodyLarge?.copyWith(color: context.colors.ink2),
          ),
          const SizedBox(height: Insets.lg),
          FilledButton(
            onPressed: () => unawaited(context.push(Routes.add)),
            child: const Text('Log a sighting'),
          ),
          const SizedBox(height: Insets.xs),
          InlineLink(
            label: 'Explore all life',
            onPressed: () => ref.read(treeViewProvider.notifier).view = TreeView.all,
          ),
        ],
      ),
    );
  }
}
