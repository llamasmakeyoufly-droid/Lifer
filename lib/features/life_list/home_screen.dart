import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifer/app/format.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/group_icon.dart';
import 'package:lifer/data/repositories/life_list_repository.dart';
import 'package:lifer/domain/kingdom.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/features/life_list/life_list_providers.dart';
import 'package:lifer/features/sighting/sighting_tile.dart';
import 'package:lifer/features/taxonomy_updates/taxonomy_updates_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The life list home: your total, how it splits across the tree of life,
/// your top groups and recent sightings.
class HomeScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(lifeListSummaryProvider).value ?? LifeListSummary.empty;
    final recent = ref.watch(recentSightingsProvider).value ?? const [];
    final ordinals = ref.watch(sightingOrdinalsProvider).value ?? const {};
    final reviews = ref.watch(openReviewCountProvider).value ?? 0;
    final unidentified = ref.watch(unidentifiedSightingsProvider).value?.length ?? 0;
    final text = context.textStyles;
    final colors = context.colors;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.xs, Insets.screen, Insets.xl),
          children: [
            const _Header(),
            const SizedBox(height: Insets.md),
            Semantics(header: true, child: Text('Your life list', style: text.headlineMedium)),
            const SizedBox(height: Insets.xxs),
            Text(
              "Everything you've seen, across the tree of life.",
              style: text.bodyMedium?.copyWith(color: colors.ink2),
            ),
            const SizedBox(height: Insets.md),
            if (reviews > 0) ...[
              _Notice(
                icon: Icons.call_split_rounded,
                text: reviews == 1
                    ? 'A taxonomy change needs your choice'
                    : '$reviews taxonomy changes need your choice',
                onTap: () => context.push(Routes.updates),
              ),
              const SizedBox(height: Insets.sm),
            ],
            _SummaryCard(summary: summary, year: ref.watch(clockProvider)().year),
            if (summary.total == 0 && recent.isEmpty) ...[
              const SizedBox(height: Insets.md),
              SurfaceCard(
                child: MessageView(
                  icon: Icons.travel_explore_rounded,
                  title: 'Start your list',
                  message: 'Log the first thing you see: a bird, a tree, a mushroom. It saves straight away, even offline.',
                  actionLabel: 'Log a sighting',
                  onAction: () => context.push(Routes.add),
                ),
              ),
            ],
            if (summary.topGroups.isNotEmpty) ...[
              const SizedBox(height: Insets.md),
              SectionHeader(
                'Top groups',
                action: 'Browse the tree',
                onAction: () => context.go(Routes.tree),
              ),
              const SizedBox(height: Insets.xs),
              _TopGroups(groups: summary.topGroups.take(4).toList()),
            ],
            if (recent.isNotEmpty) ...[
              const SizedBox(height: Insets.md),
              SectionHeader(
                'Recent sightings',
                action: 'See all',
                onAction: () => context.push(Routes.list()),
              ),
              const SizedBox(height: Insets.xs),
              SurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < recent.length; i++) ...[
                      if (i > 0) const Divider(indent: 76),
                      SightingTile(item: recent[i], ordinal: ordinals[recent[i].sighting.id]),
                    ],
                  ],
                ),
              ),
            ],
            if (unidentified > 0) ...[
              const SizedBox(height: Insets.sm),
              _Notice(
                icon: Icons.help_outline_rounded,
                text: unidentified == 1
                    ? '1 sighting is waiting for a name'
                    : '$unidentified sightings are waiting for a name',
                onTap: () => context.push(Routes.list(group: 'unidentified')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Icon(Icons.eco_rounded, color: colors.accent, size: 24),
        const SizedBox(width: Insets.xs),
        Semantics(
          header: true,
          label: 'Lifer',
          excludeSemantics: true,
          child: Text(
            'lifer',
            style: context.textStyles.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 23,
              letterSpacing: -0.46,
              color: colors.accent,
            ),
          ),
        ),
        const Spacer(),
        CircleIconButton(
          icon: Icons.search_rounded,
          label: 'Search species',
          onPressed: () => context.push(Routes.search),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const new({required this.summary, required this.year});

  final LifeListSummary summary;

  /// The year that [LifeListSummary.thisYear] counts.
  final int year;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final kingdoms = [
      for (final kingdom in Kingdom.values)
        if ((summary.kingdoms[kingdom] ?? 0) > 0) kingdom,
    ];
    return SurfaceCard(
      radius: Radii.summary,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            runSpacing: Insets.xs,
            children: [
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(Format.count(summary.total), style: text.displayLarge),
                    const SizedBox(height: Insets.xxs),
                    Text('species seen', style: text.bodyMedium?.copyWith(color: colors.ink2)),
                  ],
                ),
              ),
              if (summary.total > 0)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (summary.thisYear > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: colors.amberSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '+${Format.count(summary.thisYear)} ${summary.thisYear == 1 ? 'lifer' : 'lifers'} in $year',
                          style: text.labelMedium?.copyWith(color: colors.amber),
                        ),
                      ),
                    const SizedBox(height: Insets.xs),
                    Text(
                      '${_plural(summary.orders, 'order')} · ${_plural(summary.families, 'family', 'families')}',
                      style: text.labelSmall?.copyWith(color: colors.ink3),
                    ),
                  ],
                ),
            ],
          ),
          if (kingdoms.isNotEmpty) ...[
            const SizedBox(height: 14),
            KingdomBar(counts: summary.kingdoms),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final columnWidth = (constraints.maxWidth - Insets.md) / 2;
                return Wrap(
                  spacing: Insets.md,
                  runSpacing: 6,
                  children: [
                    for (final kingdom in kingdoms)
                      SizedBox(
                        width: columnWidth,
                        child: MergeSemantics(
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: colors.kingdom(kingdom),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              const SizedBox(width: Insets.xs),
                              Expanded(child: Text(kingdom.label, style: text.bodySmall)),
                              Text(
                                Format.count(summary.kingdoms[kingdom]!),
                                style: text.labelMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  static String _plural(int n, String one, [String? many]) =>
      '${Format.count(n)} ${n == 1 ? one : (many ?? '${one}s')}';
}

class _TopGroups extends StatelessWidget {
  const new({required this.groups});

  final List<({String group, int count})> groups;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < 4; i++) ...[
            if (i > 0) const SizedBox(width: Insets.xs),
            Expanded(
              child: i >= groups.length
                  ? const SizedBox.shrink()
                  : PressableSurface(
                      color: colors.surface,
                      radius: Radii.tile,
                      onTap: () => context.push(Routes.list(group: groups[i].group)),
                      label: '${LifeGroup.of(groups[i].group).label}: ${groups[i].count} species',
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 60),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  GroupIcon(LifeGroup.of(groups[i].group), size: 18),
                                  const Spacer(),
                                  Text(Format.count(groups[i].count), style: text.number),
                                ],
                              ),
                              const SizedBox(height: Insets.xxs),
                              Text(
                                LifeGroup.of(groups[i].group).label,
                                style: text.labelSmall?.copyWith(color: colors.ink2),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const new({required this.icon, required this.text, required this.onTap});

  final IconData icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return PressableSurface(
      color: colors.accentSoft,
      radius: Radii.tile,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.sm),
        child: Row(
          children: [
            Icon(icon, color: colors.accent, size: 20),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: Text(
                text,
                style: context.textStyles.titleSmall?.copyWith(color: colors.accent),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: colors.accent),
          ],
        ),
      ),
    );
  }
}
