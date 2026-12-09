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
    const margin = EdgeInsets.symmetric(horizontal: Insets.screen);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(top: Insets.xxs, bottom: Insets.xxl),
          children: [
            const Padding(padding: margin, child: _Header()),
            const SizedBox(height: Insets.sm),
            Padding(
              padding: margin,
              child: Semantics(
                header: true,
                child: Text('Your life list', style: text.headlineLarge),
              ),
            ),
            const SizedBox(height: Insets.md),
            Padding(
              padding: margin,
              child: _Tally(summary: summary, year: ref.watch(clockProvider)().year),
            ),
            if (reviews > 0) ...[
              const SizedBox(height: Insets.lg),
              Padding(
                padding: margin,
                child: _Notice(
                  icon: Icons.call_split,
                  text: reviews == 1
                      ? 'A taxonomy change needs your choice'
                      : '$reviews taxonomy changes need your choice',
                  onTap: () => context.push(Routes.updates),
                ),
              ),
            ],
            if (summary.total == 0 && recent.isEmpty) ...[
              const SizedBox(height: Insets.xl),
              Padding(
                padding: margin,
                child: _StartList(onLog: () => context.push(Routes.add)),
              ),
            ],
            if (summary.topGroups.isNotEmpty) ...[
              const SizedBox(height: Insets.xl),
              Padding(
                padding: margin,
                child: SectionHeader(
                  'Top groups',
                  action: 'Browse the tree',
                  onAction: () => context.go(Routes.tree),
                ),
              ),
              const SizedBox(height: Insets.xxs),
              _TopGroups(groups: summary.topGroups.take(4).toList()),
            ],
            if (recent.isNotEmpty) ...[
              const SizedBox(height: Insets.xl),
              Padding(
                padding: margin,
                child: SectionHeader(
                  'Recent sightings',
                  action: 'See all',
                  onAction: () => context.push(Routes.list()),
                ),
              ),
              const SizedBox(height: Insets.xxs),
              RuledList(
                top: true,
                bottom: true,
                children: [
                  for (final item in recent)
                    SightingTile(item: item, ordinal: ordinals[item.sighting.id]),
                ],
              ),
            ],
            if (unidentified > 0) ...[
              const SizedBox(height: Insets.lg),
              Padding(
                padding: margin,
                child: _Notice(
                  icon: Icons.help_outline,
                  text: unidentified == 1
                      ? '1 sighting is waiting for a name'
                      : '$unidentified sightings are waiting for a name',
                  onTap: () => context.push(Routes.list(group: 'unidentified')),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The wordmark and search.
class _Header extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Icon(Icons.eco, color: colors.accent, size: 22),
        const SizedBox(width: 6),
        Semantics(
          header: true,
          label: 'Lifer',
          excludeSemantics: true,
          child: Text(
            'lifer',
            style: context.textStyles.headlineSmall?.copyWith(fontSize: 26, height: 1),
          ),
        ),
        const Spacer(),
        Transform.translate(
          // Lines the glyph up with the screen margin; the touch target
          // reaches in from there.
          offset: Offset(Directionality.of(context) == TextDirection.rtl ? -12 : 12, 0),
          child: HeaderIconButton(
            icon: Icons.search,
            label: 'Search species',
            onPressed: () => context.push(Routes.search),
          ),
        ),
      ],
    );
  }
}

/// The count of species, in old-style figures, and how it splits across the
/// kingdoms of the tree.
class _Tally extends StatelessWidget {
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(Format.count(summary.total), style: text.displayLarge),
                ),
              ),
              const SizedBox(width: Insets.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('species seen', style: text.bodyLarge?.copyWith(color: colors.ink2)),
                  if (summary.thisYear > 0)
                    Text(
                      '${Format.count(summary.thisYear)} '
                      '${summary.thisYear == 1 ? 'lifer' : 'lifers'} in $year',
                      style: text.labelMedium?.copyWith(
                        color: colors.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (kingdoms.isNotEmpty) ...[
          const SizedBox(height: Insets.md),
          KingdomBar(counts: summary.kingdoms),
          const SizedBox(height: Insets.sm),
          LayoutBuilder(
            builder: (context, constraints) {
              final columnWidth = (constraints.maxWidth - Insets.xl) / 2;
              return Wrap(
                spacing: Insets.xl,
                runSpacing: Insets.xs,
                children: [
                  for (final kingdom in kingdoms)
                    SizedBox(
                      width: columnWidth,
                      child: MergeSemantics(
                        child: Row(
                          children: [
                            SizedBox.square(
                              dimension: 8,
                              child: ColoredBox(color: colors.kingdom(kingdom)),
                            ),
                            const SizedBox(width: Insets.xs),
                            Expanded(child: Text(kingdom.label, style: text.bodyMedium)),
                            Text(Format.count(summary.kingdoms[kingdom]!), style: text.labelMedium),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: Insets.sm),
          Text(
            '${_plural(summary.orders, 'order')} and '
            '${_plural(summary.families, 'family', 'families')}',
            style: text.bodyMedium?.copyWith(color: colors.muted),
          ),
        ],
      ],
    );
  }

  static String _plural(int n, String one, [String? many]) =>
      '${Format.count(n)} ${n == 1 ? one : (many ?? '${one}s')}';
}

/// What an empty list says: where to start.
class _StartList extends StatelessWidget {
  const new({required this.onLog});

  final VoidCallback onLog;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text('Start your list', style: text.titleLarge)),
        const SizedBox(height: Insets.xs),
        Text(
          'Log the first thing you see: a bird, a tree, a mushroom. '
          'It saves straight away, even offline.',
          style: text.bodyLarge?.copyWith(color: context.colors.ink2),
        ),
        const SizedBox(height: Insets.md),
        FilledButton(onPressed: onLog, child: const Text('Log a sighting')),
      ],
    );
  }
}

/// Your biggest everyday groups, as rows that open the list at that group.
class _TopGroups extends StatelessWidget {
  const new({required this.groups});

  final List<({String group, int count})> groups;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    return RuledList(
      top: true,
      bottom: true,
      children: [
        for (final entry in groups)
          PressableSurface(
            onTap: () => context.push(Routes.list(group: entry.group)),
            label: '${LifeGroup.of(entry.group).label}: ${entry.count} species',
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Insets.screen, vertical: Insets.sm),
              child: Row(
                children: [
                  GroupIcon(LifeGroup.of(entry.group), size: 22),
                  const SizedBox(width: Insets.sm),
                  Expanded(child: Text(LifeGroup.of(entry.group).label, style: text.bodyLarge)),
                  Text(Format.count(entry.count), style: text.number),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Something waiting for you, in a well that opens it.
class _Notice extends StatelessWidget {
  const new({required this.icon, required this.text, required this.onTap});

  final IconData icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return PressableSurface(
      color: colors.paper2,
      radius: Radii.box,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: colors.accent, size: 20),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: Text(
                text,
                style: context.textStyles.bodyLarge?.copyWith(
                  color: colors.ink,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: colors.muted),
          ],
        ),
      ),
    );
  }
}
