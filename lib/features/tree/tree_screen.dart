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
import 'package:lifer/features/tree/your_tree_view.dart';
import 'package:material_ui/material_ui.dart';

/// The Tree tab. At the top, your own tree or all of life, as you choose;
/// below the top, all of life one group at a time.
class TreeScreen extends ConsumerWidget {
  const new({this.taxonId, super.key});

  /// The group to show. Null shows the root, Life.
  final String? taxonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = taxonId ?? TaxonIds.life;
    if (id == TaxonIds.life && ref.watch(treeViewProvider) == TreeView.yours) {
      return const _YourTreeScreen();
    }
    return _GroupScreen(id: id);
  }
}

/// Your tree: only what you have seen, and how it is related.
class _YourTreeScreen extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(yourTreeProvider).value;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.xs, Insets.screen, 0),
              sliver: SliverToBoxAdapter(child: _RootHeader(intro: yourTreeIntro(tree))),
            ),
            const YourTreeSliver(),
          ],
        ),
      ),
    );
  }
}

/// The tab's title, the switch between the two trees, and a line on what
/// the one showing is.
class _RootHeader extends ConsumerWidget {
  const new({required this.intro});

  final String intro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.textStyles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Insets.md),
        Semantics(header: true, child: Text('Tree of life', style: text.headlineLarge)),
        const SizedBox(height: Insets.md),
        SegmentedButton<TreeView>(
          segments: const [
            ButtonSegment(value: TreeView.yours, label: Text('Your tree')),
            ButtonSegment(value: TreeView.all, label: Text('All life')),
          ],
          selected: {ref.watch(treeViewProvider)},
          showSelectedIcon: false,
          expandedInsets: EdgeInsets.zero,
          onSelectionChanged: (views) => ref.read(treeViewProvider.notifier).view = views.single,
        ),
        const SizedBox(height: Insets.sm),
        Text(intro, style: text.bodyMedium?.copyWith(color: context.colors.ink2)),
      ],
    );
  }
}

/// All of life, one group at a time: its members, and how many of their
/// species you have seen.
class _GroupScreen extends ConsumerWidget {
  const new({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  if (isRoot)
                    const _RootHeader(
                      intro: "Every group of living things, and how much of each you've seen.",
                    )
                  else ...[
                    ScreenHeader(
                      title: node == null ? 'Group' : _title(node, scientificFirst),
                      actions: [
                        if (node != null)
                          HeaderIconButton(
                            icon: Icons.info_outline,
                            label: 'About ${node.displayName}',
                            onPressed: () => context.push(Routes.taxon(node.id)),
                          ),
                      ],
                    ),
                    if (node != null) _RankLine(node: node, scientificFirst: scientificFirst),
                    if (ancestors.isNotEmpty) _Breadcrumbs(ancestors: ancestors),
                  ],
                  SizedBox(height: isRoot ? Insets.lg : Insets.sm),
                  _LevelSummary(node: node, seen: seen[id] ?? 0, isRoot: isRoot),
                  if (members.isNotEmpty) ...[
                    const SizedBox(height: Insets.md),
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
                        style: text.bodySmall?.copyWith(color: colors.muted),
                      ),
                    ),
                  const SizedBox(height: Insets.xs),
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
                    (AsyncError(), true) => MessageView(
                      icon: Icons.cloud_off,
                      title: "Can't load this group",
                      message: 'Its members appear once Lifer can reach iNaturalist.',
                      actionLabel: 'Try again',
                      onAction: retry,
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
                padding: const EdgeInsets.only(bottom: Insets.xl),
                // Ruled rows, with a rule above the first and below the last.
                sliver: SliverList.separated(
                  itemCount: shown.length + 2,
                  itemBuilder: (context, i) => i == 0 || i == shown.length + 1
                      ? const SizedBox.shrink()
                      : _MemberTile(member: shown[i - 1], seen: seen[shown[i - 1].id] ?? 0),
                  separatorBuilder: (context, i) =>
                      const Divider(indent: Insets.screen, endIndent: Insets.screen),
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

/// "Class  Aves" under the title.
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
      padding: const EdgeInsetsDirectional.only(start: Insets.touch + Insets.xs),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: rankLabel(node.rank),
              style: text.labelMedium?.copyWith(color: colors.muted),
            ),
            if (other != null) ...[
              const TextSpan(text: ' '),
              TextSpan(
                text: other,
                style: !scientificFirst
                    ? text.scientific.copyWith(
                        color: colors.ink2,
                        fontStyle: node.isItalic ? FontStyle.italic : FontStyle.normal,
                      )
                    : null,
              ),
            ],
          ],
        ),
        style: text.bodyMedium?.copyWith(color: colors.ink2),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// The way back up: Life › Animals › Chordates.
class _Breadcrumbs extends ConsumerWidget {
  const new({required this.ancestors});

  /// From the root down to the parent.
  final List<TaxonRow> ancestors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final crumbs = [
      for (final (i, ancestor) in ancestors.indexed) ...[
        if (i > 0)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.xxs),
            child: ExcludeSemantics(
              child: Icon(Icons.chevron_right, size: 16, color: colors.muted),
            ),
          ),
        // Flush links: "All life" is wider than a touch target, so the
        // trail starts on the margin.
        InlineLink(
          label: ancestor.id == TaxonIds.life ? 'All life' : ancestor.displayName,
          onPressed: () {
            if (ancestor.id == TaxonIds.life) {
              // Back to the top of all of life, not your own tree.
              ref.read(treeViewProvider.notifier).view = TreeView.all;
              context.go(Routes.tree);
            } else {
              context.go(Routes.treeAt(ancestor.id));
            }
          },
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
    return Column(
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
          const SizedBox(height: Insets.xs),
          ProgressTrack(value: seen / total, height: 4),
        ],
        if (isRoot)
          Padding(
            padding: const EdgeInsets.only(top: Insets.sm),
            child: Text(
              'Totals are the species iNaturalist lists, so they grow as new ones are described.',
              style: text.bodySmall?.copyWith(color: colors.muted),
            ),
          ),
      ],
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
                Icon(Icons.sort, size: 20, color: colors.ink2),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Sort: ${options.sort.label}',
                    style: text.labelMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Icons.arrow_drop_down, color: colors.ink2),
              ],
            ),
          ),
        ),
        FilterChip(
          label: const Text('Seen only'),
          selected: options.seenOnly,
          showCheckmark: false,
          onSelected: (value) => notifier.showSeenOnly(seenOnly: value),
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
      label: label,
      onTap: () =>
          unawaited(context.push(isSpecies ? Routes.taxon(member.id) : Routes.treeAt(member.id))),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Insets.screen, vertical: Insets.sm),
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
                          child: Text(
                            count,
                            style: text.labelMedium?.copyWith(color: colors.muted),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (total != null && total > 0) ...[
                    const SizedBox(height: Insets.xs),
                    ProgressTrack(value: seen / total),
                  ],
                ],
              ),
            ),
            if (!isSpecies) ...[
              const SizedBox(width: Insets.xxs),
              Icon(Icons.chevron_right, color: colors.muted),
            ],
          ],
        ),
      ),
    );
  }
}
