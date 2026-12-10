import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifer/app/format.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/shell.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/taxon_widgets.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/life_list_repository.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/features/tree/tree_providers.dart';
import 'package:lifer/features/tree/your_tree.dart';
import 'package:material_ui/material_ui.dart';

/// Room for each level of the tree, from one branch to the next.
const double _step = 18;

/// The middle of the column where a line at [depth] has its node.
double _column(int depth) => depth * _step + _step / 2;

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
/// a branch for each kingdom, class, order and family you have seen
/// something in, and your species at the tips.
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

    final lines = tree.lines(collapsed: ref.watch(collapsedGroupsProvider));
    return SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(Insets.screen, Insets.md, Insets.xs, 0),
          sliver: SliverList.builder(
            itemCount: lines.length,
            itemBuilder: (context, i) => switch (lines[i]) {
              final GroupLine line => _GroupRow(line: line),
              final SpeciesLine line => _SpeciesRow(
                entry: line.entry,
                depth: line.depth,
                branches: line,
              ),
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
                  const SizedBox(height: 2),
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
        const SliverToBoxAdapter(child: SizedBox(height: LogSightingButton.clearance)),
      ],
    );
  }
}

/// A group, or a run of groups where nothing else branches off: tapping it
/// folds away what is beneath it, or opens it again.
class _GroupRow extends ConsumerWidget {
  const new({required this.line});

  final GroupLine line;

  /// Space above and below the label.
  static const double _padding = 13;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.textStyles;
    final colors = context.colors;
    final scientificFirst = ref.watch(settingsProvider.select((s) => s.scientificNamesFirst));
    String name(TaxonRow taxon) => scientificFirst ? taxon.scientificName : taxon.displayName;

    final chain = line.chain;
    final lowest = chain.lastOrNull;
    final other = lowest == null || !lowest.hasCommonName
        ? null
        : scientificFirst
        ? lowest.displayName
        : lowest.scientificName;
    final nameStyle = text.titleMedium;
    final title = Text.rich(
      TextSpan(
        children: [
          if (lowest == null) const TextSpan(text: 'Life'),
          if (lowest != null)
            for (final taxon in chain.take(chain.length - 1)) ...[
              TextSpan(
                text: name(taxon),
                style: TextStyle(fontWeight: FontWeight.w400, color: colors.muted),
              ),
              TextSpan(
                text: ' › ',
                style: TextStyle(fontWeight: FontWeight.w400, color: colors.muted),
              ),
            ],
          if (lowest != null) TextSpan(text: name(lowest)),
        ],
      ),
      style: nameStyle,
    );
    final rank = lowest == null ? null : rankLabel(lowest.rank);
    final count = Format.count(line.count);
    final label = [
      if (lowest == null) 'Life' else chain.map(name).join(', '),
      ?rank?.toLowerCase(),
      '$count species of yours',
    ].join(', ');

    // The node sits level with the middle of the name's first line.
    final nodeY = _padding + MediaQuery.textScalerOf(context).scale(22) / 2;
    final content = Padding(
      padding: EdgeInsetsDirectional.only(
        start: _column(line.depth) + _dot + 10,
        top: _padding,
        bottom: _padding,
        // Keeps every count in one column, beside the fold buttons.
        end: lowest == null ? _foldButton : 0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                title,
                if (rank != null)
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: rank),
                        if (other != null) ...[
                          const TextSpan(text: ' '),
                          TextSpan(text: other, style: text.scientific.copyWith(fontSize: 14)),
                        ],
                      ],
                    ),
                    style: text.labelMedium?.copyWith(color: colors.muted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          const SizedBox(width: Insets.xs),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(count, style: text.labelMedium?.copyWith(color: colors.ink2)),
          ),
        ],
      ),
    );
    final branches = _Branches(
      line: line,
      nodeY: nodeY,
      reach: _column(line.depth) - _dot,
      colors: colors,
      rtl: Directionality.of(context) == TextDirection.rtl,
    );

    if (lowest == null) {
      return Semantics(
        label: label,
        excludeSemantics: true,
        child: CustomPaint(painter: branches, child: content),
      );
    }
    // The name opens the group in All life, with everything in it you have
    // not seen yet; the chevron folds it away here.
    return CustomPaint(
      painter: branches,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: PressableSurface(
              label: label,
              onTap: () => unawaited(context.push(Routes.treeAt(lowest.id))),
              child: content,
            ),
          ),
          if (line.collapsible)
            Padding(
              padding: EdgeInsets.only(top: nodeY - _foldButton / 2),
              child: Semantics(
                expanded: line.open,
                child: IconButton(
                  onPressed: () => ref.read(collapsedGroupsProvider.notifier).toggle(line.key),
                  tooltip: '${line.open ? 'Collapse' : 'Expand'} ${name(lowest)}',
                  icon: Icon(line.open ? Icons.expand_less : Icons.expand_more, size: 20),
                  color: colors.muted,
                  constraints: const BoxConstraints.tightFor(
                    width: _foldButton,
                    height: _foldButton,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ),
            )
          else
            const SizedBox(width: _foldButton),
        ],
      ),
    );
  }
}

/// The width of the button that folds a group, and the touch target it fills.
const double _foldButton = Insets.touch;

/// Radius of a group's node.
const double _dot = 4.5;

/// A species at a tip of the tree, which opens its page.
class _SpeciesRow extends StatelessWidget {
  const new({required this.entry, required this.depth, this.branches});

  final LifeListEntry entry;
  final int depth;

  /// Where it sits in the tree, to draw the branch to it. Null for a
  /// species shown outside the tree.
  final TreeLine? branches;

  static const double _thumb = 40;
  static const double _padding = 6;

  @override
  Widget build(BuildContext context) {
    final species = entry.species;
    final branches = this.branches;
    final start = branches == null ? 0.0 : _column(depth) - 2;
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
    return PressableSurface(
      label: species.hasCommonName
          ? '${species.displayName}, ${species.scientificName}'
          : species.scientificName,
      onTap: () => unawaited(context.push(Routes.taxon(species.id))),
      child: branches == null
          ? row
          : CustomPaint(
              painter: _Branches(
                line: branches,
                nodeY: _padding + _thumb / 2,
                reach: start,
                colors: context.colors,
                rtl: Directionality.of(context) == TextDirection.rtl,
              ),
              child: row,
            ),
    );
  }
}

/// The branches through one line of the tree, drawn in the margin before
/// it: the lines passing by to later relatives, the branch into this line
/// from its parent, and for a group its node and the line down to what is
/// beneath it.
///
/// Each branch is drawn in the map ink of the group beneath it, such as the
/// lake blue of the birds, where everything beneath belongs to one group;
/// where it holds more than one, as Life and Animals do, it is drawn in the
/// neutral of the controls.
class _Branches extends CustomPainter {
  new({
    required this.line,
    required this.nodeY,
    required this.reach,
    required this.colors,
    required this.rtl,
  });

  final TreeLine line;

  /// How far down the row the node and the branch into it sit.
  final double nodeY;

  /// Where the branch into this line ends: the node's edge, or the photo's.
  final double reach;
  final LiferColors colors;
  final bool rtl;

  /// Radius of the bend where a branch leaves the line above it.
  static const double _bend = 6;

  Color _ink(LifeGroup? group) => group == null ? colors.rule2 : colors.groupLine(group);

  @override
  void paint(Canvas canvas, Size size) {
    double x(double from) => rtl ? size.width - from : from;
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (final (column, carriesOn) in line.trail.indexed) {
      if (!carriesOn) continue;
      pen.color = _ink(line.lineage[column]);
      final at = x(_column(column));
      canvas.drawLine(Offset(at, 0), Offset(at, size.height), pen);
    }

    final depth = line.depth;
    if (depth > 0) {
      final from = _column(depth - 1);
      // The parent's line comes down to this one, and on past it unless
      // this is the last line beneath the parent…
      pen.color = _ink(line.lineage[depth - 1]);
      canvas.drawLine(
        Offset(x(from), 0),
        Offset(x(from), line.last ? nodeY - _bend : size.height),
        pen,
      );
      // …and the branch into this line takes this line's own ink.
      pen.color = _ink(line.group);
      canvas.drawPath(
        Path()
          ..moveTo(x(from), nodeY - _bend)
          ..quadraticBezierTo(x(from), nodeY, x(from + _bend), nodeY)
          ..lineTo(x(reach), nodeY),
        pen,
      );
    }

    if (line case final GroupLine group) {
      final centre = Offset(x(_column(depth)), nodeY);
      final own = group.group;
      final colour = own == null ? colors.ink : colors.groupLine(own);
      if (group.open) {
        pen.color = _ink(own);
        canvas.drawLine(centre, Offset(centre.dx, size.height), pen);
      }
      // A folded group's node is hollow: there is more inside.
      canvas.drawCircle(
        centre,
        _dot,
        Paint()..color = group.collapsible && !group.open ? colors.sheet : colour,
      );
      if (group.collapsible && !group.open) {
        canvas.drawCircle(centre, _dot, pen..color = colour);
      }
    }
  }

  @override
  bool shouldRepaint(_Branches old) =>
      old.line != line ||
      old.nodeY != nodeY ||
      old.reach != reach ||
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
