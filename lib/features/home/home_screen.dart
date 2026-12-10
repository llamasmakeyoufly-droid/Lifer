import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:lifer/app/format.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/group_icon.dart';
import 'package:lifer/app/widgets/photos.dart';
import 'package:lifer/app/widgets/taxon_widgets.dart';
import 'package:lifer/data/repositories/life_list_repository.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/domain/kingdom.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/domain/milestones.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/features/life_list/life_list_providers.dart';
import 'package:lifer/features/sighting/sighting_story.dart';
import 'package:lifer/features/taxonomy_updates/taxonomy_updates_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Where the app opens: your latest sighting as large as the screen allows,
/// your list so far, and the sightings before.
class HomeScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final summary = ref.watch(lifeListSummaryProvider).value ?? LifeListSummary.empty;
    final latest = ref.watch(latestSightingsProvider).value ?? const [];
    final ordinals = ref.watch(sightingOrdinalsProvider).value ?? const {};
    final reviews = ref.watch(openReviewCountProvider).value ?? 0;
    final unidentified = ref.watch(unidentifiedSightingsProvider).value?.length ?? 0;
    const margin = EdgeInsets.symmetric(horizontal: Insets.screen);

    final notices = [
      if (reviews > 0)
        _Notice(
          icon: Icons.call_split,
          text: reviews == 1
              ? 'A taxonomy change needs your choice'
              : '$reviews taxonomy changes need your choice',
          onTap: () => unawaited(context.push(Routes.updates)),
        ),
      if (unidentified > 0)
        _Notice(
          icon: Icons.help_outline,
          text: unidentified == 1
              ? '1 sighting is waiting for a name'
              : '$unidentified sightings are waiting for a name',
          onTap: () => unawaited(context.push(Routes.list(group: 'unidentified'))),
        ),
    ];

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
              child: _Greeting(now: now),
            ),
            for (final notice in notices) ...[
              const SizedBox(height: Insets.sm),
              Padding(padding: margin, child: notice),
            ],
            const SizedBox(height: Insets.xl),
            if (latest.isEmpty)
              const Padding(padding: margin, child: _StartList())
            else ...[
              Padding(
                padding: margin,
                child: _LatestSighting(
                  item: latest.first,
                  ordinal: ordinals[latest.first.sighting.id],
                  now: now,
                ),
              ),
              const SizedBox(height: Insets.xxl),
              Padding(
                padding: margin,
                child: _ListSummary(summary: summary, year: now.year),
              ),
              if (latest.length > 1) ...[
                const SizedBox(height: Insets.xxl),
                const Padding(padding: margin, child: SectionHeader('Earlier sightings')),
                const SizedBox(height: Insets.sm),
                _SightingStrip(items: latest.sublist(1), ordinals: ordinals, now: now),
              ],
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
            onPressed: () => unawaited(context.push(Routes.search)),
          ),
        ),
      ],
    );
  }
}

/// "Good morning", and the date.
class _Greeting extends StatelessWidget {
  const new({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final greeting = switch (now.hour) {
      >= 5 && < 12 => 'Good morning',
      >= 12 && < 18 => 'Good afternoon',
      _ => 'Good evening',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(greeting, style: text.headlineLarge)),
        const SizedBox(height: 2),
        Text(
          DateFormat('EEEE d MMMM', Format.locale).format(now),
          style: text.bodyLarge?.copyWith(color: context.colors.muted),
        ),
      ],
    );
  }
}

/// Your newest sighting, told as a note under its photo. A lifer wears a
/// label with its number on your list.
class _LatestSighting extends ConsumerWidget {
  const new({required this.item, required this.ordinal, required this.now});

  final SightingWithTaxon item;

  /// Its place among the sightings of its species: 1 is the lifer.
  final int? ordinal;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.textStyles;
    final colors = context.colors;
    final sighting = item.sighting;
    final taxon = item.taxon;
    final group = taxon?.group ?? LifeGroup.other;
    final ordinal = this.ordinal;
    final lifer = ordinal == 1;
    final number = lifer && taxon != null ? ref.watch(listPlaceProvider(taxon.id))?.number : null;
    final photo = item.photo;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Latest sighting'),
        const SizedBox(height: Insets.sm),
        PressableSurface(
          radius: Radii.box,
          onTap: () => unawaited(context.push(Routes.sighting(sighting.id))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(Radii.box),
                child: AspectRatio(
                  aspectRatio: 3 / 2,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      LargePhoto(photo: photo, group: group),
                      if (lifer)
                        PositionedDirectional(
                          start: Insets.sm,
                          bottom: Insets.sm,
                          child: LiferLabel(number: number),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: Insets.sm),
              if (taxon == null)
                Wrap(
                  spacing: Insets.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(sighting.recordedName, style: text.headlineSmall),
                    const Tag('To identify'),
                  ],
                )
              else
                TaxonNameText(
                  taxon: taxon,
                  showRank: !taxon.isSpeciesOrBelow,
                  primaryStyle: text.headlineSmall,
                  maxLines: 2,
                ),
              const SizedBox(height: Insets.xs),
              Text(
                sightingStory(sighting, group: group, now: now),
                style: text.bodyLarge?.copyWith(color: colors.ink2),
              ),
              if (ordinal != null && !lifer)
                Text(
                  'Your ${Format.ordinal(ordinal)} sighting of this species',
                  style: text.bodyMedium?.copyWith(color: colors.muted),
                ),
            ],
          ),
        ),
        if (photo != null) PhotoCredit(photo: photo),
      ],
    );
  }
}

/// How many species, how they split across the kingdoms, and the next
/// round number to aim for.
class _ListSummary extends StatelessWidget {
  const new({required this.summary, required this.year});

  final LifeListSummary summary;

  /// The year that [LifeListSummary.thisYear] counts.
  final int year;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final total = summary.total;
    final kingdoms = [
      for (final kingdom in Kingdom.values)
        if ((summary.kingdoms[kingdom] ?? 0) > 0) kingdom,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          'Your life list',
          action: 'See your list',
          onAction: () => unawaited(context.push(Routes.list())),
        ),
        MergeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(Format.count(total), style: text.displaySmall),
              const SizedBox(width: Insets.xs),
              Expanded(
                child: Text('species seen', style: text.bodyLarge?.copyWith(color: colors.ink2)),
              ),
            ],
          ),
        ),
        if (summary.thisYear > 0)
          Text(
            '${Format.count(summary.thisYear)} new in $year',
            style: text.labelMedium?.copyWith(color: colors.accent, fontWeight: FontWeight.w600),
          ),
        if (kingdoms.isNotEmpty) ...[
          const SizedBox(height: Insets.md),
          KingdomBar(counts: summary.kingdoms, height: 8),
          const SizedBox(height: Insets.xs),
          Wrap(
            spacing: Insets.md,
            runSpacing: Insets.xxs,
            children: [
              for (final kingdom in kingdoms)
                MergeSemantics(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox.square(
                        dimension: 8,
                        child: ColoredBox(color: colors.kingdom(kingdom)),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${kingdom.label} ${Format.count(summary.kingdoms[kingdom]!)}',
                        style: text.bodyMedium?.copyWith(color: colors.ink2),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: Insets.lg),
        _Milestone(total: total),
      ],
    );
  }
}

/// How far you are from the next round number of species.
class _Milestone extends StatelessWidget {
  const new({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final next = Milestones.next(total);
    final previous = Milestones.previous(total);
    final message = switch (total) {
      0 => 'Your first milestone is ${Format.count(next)} species.',
      _ when total == previous =>
        "You've reached ${Format.count(total)} species. Next, ${Format.count(next)}.",
      _ => '${Format.count(next - total)} more to reach ${Format.count(next)} species.',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(message, style: text.bodyMedium?.copyWith(color: context.colors.ink2)),
        const SizedBox(height: Insets.xs),
        ProgressTrack(value: (total - previous) / (next - previous), height: 4),
      ],
    );
  }
}

/// The sightings before the latest, as photos in a row you can scroll.
class _SightingStrip extends ConsumerWidget {
  const new({required this.items, required this.ordinals, required this.now});

  final List<SightingWithTaxon> items;
  final Map<String, int> ordinals;
  final DateTime now;

  static const double _width = 136;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.textStyles;
    final colors = context.colors;
    final scientificFirst = ref.watch(settingsProvider.select((s) => s.scientificNamesFirst));
    return SizedBox(
      // A photo, two lines of name and two of detail, at any text size the
      // row can hold.
      height: _width + Insets.xs + MediaQuery.textScalerOf(context).scale(84),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Insets.screen),
        itemCount: items.length,
        separatorBuilder: (context, i) => const SizedBox(width: Insets.sm),
        itemBuilder: (context, i) {
          final item = items[i];
          final taxon = item.taxon;
          final sighting = item.sighting;
          final names = taxon == null
              ? null
              : NamesForDisplay.of(taxon, scientificFirst: scientificFirst);
          final lifer = ordinals[sighting.id] == 1;
          return SizedBox(
            width: _width,
            child: PressableSurface(
              radius: Radii.box,
              onTap: () => unawaited(context.push(Routes.sighting(sighting.id))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TaxonThumb(
                    photo: item.photo,
                    group: taxon?.group ?? LifeGroup.other,
                    size: _width,
                  ),
                  const SizedBox(height: Insets.xs),
                  Text(
                    names?.primary ?? sighting.recordedName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium?.copyWith(
                      fontStyle: names?.primaryItalic ?? false ? FontStyle.italic : null,
                    ),
                  ),
                  Text(
                    Format.shortDate(
                      sighting.observedLocal,
                      precision: sighting.precision,
                      now: now,
                    ),
                    style: text.labelMedium?.copyWith(color: colors.muted),
                  ),
                  if (taxon == null)
                    const Tag('To identify')
                  else if (lifer)
                    const Tag('Lifer', good: true),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// What a new list says: where to start.
class _StartList extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    return Well(
      padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.xl, Insets.lg, Insets.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Wrap(
              spacing: Insets.md,
              children: [
                for (final group in const [
                  LifeGroup.birds,
                  LifeGroup.plants,
                  LifeGroup.fungi,
                  LifeGroup.insects,
                  LifeGroup.mammals,
                ])
                  GroupIcon(group, size: 28),
              ],
            ),
          ),
          const SizedBox(height: Insets.md),
          Semantics(header: true, child: Text('Start your list', style: text.titleLarge)),
          const SizedBox(height: Insets.xs),
          Text(
            'Log the first thing you see: a bird, a tree, a mushroom. '
            'It saves straight away, even offline.',
            style: text.bodyLarge?.copyWith(color: context.colors.ink2),
          ),
          const SizedBox(height: Insets.lg),
          FilledButton(
            onPressed: () => unawaited(context.push(Routes.add)),
            child: const Text('Log a sighting'),
          ),
        ],
      ),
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
