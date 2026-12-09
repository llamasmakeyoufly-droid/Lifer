import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifer/app/format.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/taxon_widgets.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/features/life_list/life_list_providers.dart';
import 'package:lifer/features/species/species_providers.dart';
import 'package:lifer/features/tree/tree_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The tree of life, one group at a time: its members, and how many of their
/// species you have seen.
class TreeScreen extends ConsumerWidget {
  const new({this.taxonId, super.key});

  /// The group to show. Null shows the root, Life.
  final String? taxonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = taxonId ?? TaxonIds.life;
    final isRoot = id == TaxonIds.life;
    final text = context.textStyles;
    final colors = context.colors;
    final refresh = ref.watch(refreshTreeLevelProvider(id));
    final node = ref.watch(taxonProvider(id)).value;
    final members = ref.watch(taxonChildrenProvider(id)).value ?? const [];
    final ancestors = ref.watch(taxonAncestorsProvider(id)).value ?? const [];
    final seen = ref.watch(seenCountsProvider).value ?? const {};
    final options = ref.watch(treeOptionsProvider);
    final scientificFirst = ref.watch(settingsProvider.select((s) => s.scientificNamesFirst));

    final sorted = sortMembers(members, seen, options.sort, scientificFirst: scientificFirst);
    final shown = options.seenOnly
        ? [
            for (final m in sorted)
              if ((seen[m.id] ?? 0) > 0) m,
          ]
        : sorted;
    final hidden = sorted.length - shown.length;
    final groupWord = members.isNotEmpty && members.first.isSpeciesOrBelow ? 'species' : 'groups';

    void retry() => ref.invalidate(refreshTreeLevelProvider(id));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.xs, Insets.screen, 0),
              sliver: SliverList.list(
                children: [
                  if (isRoot) ...[
                    const SizedBox(height: Insets.xs),
                    Semantics(
                      header: true,
                      child: Text('Tree of life', style: text.headlineMedium),
                    ),
                    const SizedBox(height: Insets.xxs),
                    Text(
                      "Every group of living things, and how much of each you've seen.",
                      style: text.bodyMedium?.copyWith(color: colors.ink2),
                    ),
                  ] else ...[
                    ScreenHeader(
                      title: node == null ? 'Group' : _title(node, scientificFirst),
                      actions: [
                        if (node != null)
                          CircleIconButton(
                            icon: Icons.info_outline_rounded,
                            label: 'About ${node.displayName}',
                            onPressed: () => context.push(Routes.taxon(node.id)),
                          ),
                      ],
                    ),
                    if (node != null) _RankLine(node: node, scientificFirst: scientificFirst),
                    if (ancestors.isNotEmpty) _Breadcrumbs(ancestors: ancestors),
                  ],
                  const SizedBox(height: Insets.sm),
                  _LevelSummary(node: node, seen: seen[id] ?? 0, isRoot: isRoot),
                  if (members.isNotEmpty) ...[
                    const SizedBox(height: Insets.sm),
                    _Controls(options: options),
                  ],
                  if (refresh.hasError && members.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: Insets.xs),
                      child: Text(
                        "Can't reach iNaturalist, so this shows the groups saved on this phone.",
                        style: text.bodySmall?.copyWith(color: colors.ink2),
                      ),
                    ),
                  if (options.seenOnly && hidden > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: Insets.xs),
                      child: Text(
                        'Hiding ${Format.count(hidden)} $groupWord with nothing on your list.',
                        style: text.labelSmall?.copyWith(color: colors.ink3),
                      ),
                    ),
                  const SizedBox(height: Insets.sm),
                ],
              ),
            ),
            if (shown.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(Insets.screen, 0, Insets.screen, Insets.xl),
                  child: switch ((refresh, members.isEmpty)) {
                    (AsyncLoading(), true) => const Padding(
                      padding: EdgeInsets.all(Insets.xl),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    (AsyncError(), true) => SurfaceCard(
                      child: MessageView(
                        icon: Icons.cloud_off_rounded,
                        title: "Can't load this group",
                        message: 'Its members appear once Lifer can reach iNaturalist.',
                        actionLabel: 'Try again',
                        onAction: retry,
                      ),
                    ),
                    (_, true) => Text(
                      'Nothing is listed below this level.',
                      style: text.bodyMedium?.copyWith(color: colors.ink2),
                    ),
                    (_, false) => Text(
                      "You haven't seen anything in this group yet.",
                      style: text.bodyMedium?.copyWith(color: colors.ink2),
                    ),
                  },
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(Insets.screen, 0, Insets.screen, Insets.xl),
                sliver: SliverList.separated(
                  itemCount: shown.length,
                  itemBuilder: (context, i) =>
                      _MemberTile(member: shown[i], seen: seen[shown[i].id] ?? 0),
                  separatorBuilder: (context, i) => const SizedBox(height: Insets.xs),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _title(TaxonRow node, bool scientificFirst) =>
      scientificFirst ? node.scientificName : node.displayName;
}

/// "CLASS · Aves" under the title.
class _RankLine extends StatelessWidget {
  const new({required this.node, required this.scientificFirst});

  final TaxonRow node;
  final bool scientificFirst;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    // The title already shows the scientific name when there's no other.
    final other = !node.hasCommonName
        ? null
        : scientificFirst
        ? node.displayName
        : node.scientificName;
    return Padding(
      padding: const EdgeInsets.only(left: Insets.touch + 10),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: rankLabel(node.rank).toUpperCase(),
              style: text.overline.copyWith(color: colors.ink3),
            ),
            if (other != null) ...[
              const TextSpan(text: '  '),
              TextSpan(
                text: other,
                style: TextStyle(
                  fontStyle: !scientificFirst && node.isItalic ? FontStyle.italic : null,
                ),
              ),
            ],
          ],
        ),
        style: text.bodySmall?.copyWith(color: colors.ink2),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// The way back up: Life › Animals › Chordates.
class _Breadcrumbs extends StatelessWidget {
  const new({required this.ancestors});

  /// From the root down to the parent.
  final List<TaxonRow> ancestors;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final crumbs = [
      for (final (i, ancestor) in ancestors.indexed) ...[
        if (i > 0)
          ExcludeSemantics(child: Icon(Icons.chevron_right_rounded, size: 16, color: colors.ink3)),
        TextButton(
          onPressed: () =>
              context.go(ancestor.id == TaxonIds.life ? Routes.tree : Routes.treeAt(ancestor.id)),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: Insets.xs),
            minimumSize: const Size(Insets.touch, Insets.touch),
          ),
          child: Text(ancestor.id == TaxonIds.life ? 'Life' : ancestor.displayName),
        ),
      ],
    ];
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        // Scrolled to the end, so that a long path shows the nearest levels.
        reverse: true,
        child: ConstrainedBox(
          // At least as wide as the screen, so that a short path sits on the left.
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          child: Row(children: crumbs),
        ),
      ),
    );
  }
}

/// Species seen in this group, out of how many there are.
class _LevelSummary extends StatelessWidget {
  const new({required this.node, required this.seen, required this.isRoot});

  final TaxonRow? node;
  final int seen;
  final bool isRoot;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final total = node?.speciesTotal;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(Format.count(seen), style: text.displayMedium),
                const SizedBox(width: Insets.xs),
                Expanded(
                  child: Text(
                    total == null ? 'species seen' : 'of ${Format.count(total)} species seen',
                    style: text.bodyMedium?.copyWith(color: colors.ink2),
                  ),
                ),
              ],
            ),
          ),
          if (total != null && total > 0) ...[
            const SizedBox(height: Insets.sm),
            ProgressTrack(value: seen / total, height: 8),
          ],
          if (isRoot)
            Padding(
              padding: const EdgeInsets.only(top: Insets.sm),
              child: Text(
                'Totals are the species iNaturalist lists, so they grow as new ones are described.',
                style: text.labelSmall?.copyWith(color: colors.ink3),
              ),
            ),
        ],
      ),
    );
  }
}

class _Controls extends ConsumerWidget {
  const new({required this.options});

  final TreeOptions options;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(treeOptionsProvider.notifier);
    final text = context.textStyles;
    final colors = context.colors;
    // A wrap, so that large text moves the chip under the menu.
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        PopupMenuButton<TreeSort>(
          tooltip: 'Sort',
          initialValue: options.sort,
          onSelected: notifier.sortBy,
          itemBuilder: (context) => [
            for (final sort in TreeSort.values)
              CheckedPopupMenuItem(
                value: sort,
                checked: sort == options.sort,
                child: Text(sort.label),
              ),
          ],
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Insets.touch),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sort_rounded, size: 20, color: colors.ink2),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Sort: ${options.sort.label}',
                    style: text.labelMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Icons.arrow_drop_down_rounded, color: colors.ink2),
              ],
            ),
          ),
        ),
        FilterChip(
          label: const Text('Seen only'),
          selected: options.seenOnly,
          showCheckmark: false,
          onSelected: (value) => notifier.showSeenOnly(seenOnly: value),
          side: options.seenOnly ? BorderSide.none : null,
          labelStyle: text.labelMedium?.copyWith(
            color: options.seenOnly ? colors.accent : colors.ink,
          ),
          materialTapTargetSize: MaterialTapTargetSize.padded,
        ),
      ],
    );
  }
}

/// One member of the group: a deeper level of the tree, or a species.
class _MemberTile extends ConsumerWidget {
  const new({required this.member, required this.seen});

  final TaxonRow member;

  /// Species on your list in this member (1 or 0 for a species).
  final int seen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.textStyles;
    final colors = context.colors;
    final photo = ref.watch(defaultPhotoProvider(member.id)).value;
    final isSpecies = member.isSpeciesOrBelow;
    final total = member.speciesTotal;
    final count = switch ((total, seen)) {
      (final int total, _) => '${Format.count(seen)} of ${Format.count(total)}',
      (null, 0) => 'None seen yet',
      (null, _) => '${Format.count(seen)} seen',
    };
    final rank = rankLabel(member.rank).toLowerCase();
    final names = member.hasCommonName
        ? '${member.displayName}, ${member.scientificName}'
        : member.scientificName;
    final label = isSpecies
        ? '$names, $rank. ${seen > 0 ? 'On your list' : 'Not seen yet'}'
        : '$names, $rank. ${total == null ? (seen == 0 ? 'None seen yet' : '$seen species seen') : '$seen of $total species seen'}';

    return PressableSurface(
      color: colors.surface,
      radius: Radii.tile,
      label: label,
      onTap: () =>
          unawaited(context.push(isSpecies ? Routes.taxon(member.id) : Routes.treeAt(member.id))),
      child: Padding(
        padding: const EdgeInsets.all(Insets.xs),
        child: Row(
          children: [
            TaxonThumb(photo: photo, group: member.group, size: 48),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TaxonNameText(
                          taxon: member,
                          maxLines: 2,
                          trailing: isSpecies && seen > 0 ? const SeenMark() : null,
                        ),
                      ),
                      if (!isSpecies) ...[
                        const SizedBox(width: Insets.xs),
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(count, style: text.labelSmall?.copyWith(color: colors.ink2)),
                        ),
                      ],
                    ],
                  ),
                  if (total != null && total > 0) ...[
                    const SizedBox(height: 6),
                    ProgressTrack(value: seen / total),
                  ],
                ],
              ),
            ),
            const SizedBox(width: Insets.xxs),
            Icon(Icons.chevron_right_rounded, color: colors.ink3),
          ],
        ),
      ),
    );
  }
}
