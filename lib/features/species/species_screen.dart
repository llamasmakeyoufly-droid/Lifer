import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifer/app/format.dart';
import 'package:lifer/app/links.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/group_icon.dart';
import 'package:lifer/app/widgets/remote_photo.dart';
import 'package:lifer/app/widgets/rich_summary.dart';
import 'package:lifer/app/widgets/taxon_widgets.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/domain/credits.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/features/life_list/life_list_providers.dart';
import 'package:lifer/features/species/species_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

/// Everything about one taxon: photos, names, your sightings, where it sits
/// in the tree, a summary and its sources. Shows the cache at once and
/// refreshes in the background.
class SpeciesScreen extends ConsumerWidget {
  const new({required this.taxonId, super.key});

  final String taxonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final refresh = ref.watch(refreshTaxonProvider(taxonId));
    final taxon = ref.watch(taxonProvider(taxonId));

    final row = taxon.value;
    if (row == null) {
      final failed = refresh.hasError && !refresh.isLoading;
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(Insets.screen),
            child: Column(
              children: [
                const ScreenHeader(title: ''),
                Expanded(
                  child: Center(
                    child: failed
                        ? MessageView(
                            icon: Icons.cloud_off_rounded,
                            title: "Couldn't load this species",
                            message: 'Check your connection and try again.',
                            actionLabel: 'Try again',
                            onAction: () => ref.invalidate(refreshTaxonProvider(taxonId)),
                          )
                        : const CircularProgressIndicator(),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return _SpeciesPage(taxon: row);
  }
}

class _SpeciesPage extends ConsumerWidget {
  const new({required this.taxon});

  final TaxonRow taxon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = taxon.id;
    final photos = ref.watch(taxonPhotosProvider(id)).value ?? const [];
    final sightings = ref.watch(taxonSightingsProvider(id)).value ?? const [];
    final heroHeight = 280 + MediaQuery.paddingOf(context).top * 0.5;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // One sliver, so that the title sheet can overlap the photo and
          // paint over it: a scroll view paints earlier slivers on top.
          SliverToBoxAdapter(
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                _Hero(taxon: taxon, photos: photos, height: heroHeight),
                Padding(
                  padding: EdgeInsets.only(top: heroHeight - Radii.sheet),
                  child: _TitleSheet(taxon: taxon, sightingCount: sightings.length),
                ),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(Insets.md, Insets.md, Insets.md, Insets.xl),
            sliver: SliverList.list(
              children: [
                if (!taxon.isActive) ...[
                  _InactiveNotice(taxon: taxon),
                  const SizedBox(height: Insets.sm),
                ],
                _YourSightings(taxon: taxon, sightings: sightings),
                const SizedBox(height: Insets.sm),
                _Classification(taxon: taxon),
                const SizedBox(height: Insets.sm),
                _About(taxon: taxon),
                _Sources(taxon: taxon),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatefulWidget {
  const new({required this.taxon, required this.photos, required this.height});

  final TaxonRow taxon;
  final List<TaxonPhotoRow> photos;

  /// Including the strip at the bottom that the title sheet covers.
  final double height;

  @override
  State<_Hero> createState() => _HeroState();
}

class _HeroState extends State<_Hero> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final photos = widget.photos;
    final topInset = MediaQuery.paddingOf(context).top;
    final current = photos.isEmpty ? null : photos[_page.clamp(0, photos.length - 1)];
    return SizedBox(
      height: widget.height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (photos.isEmpty)
            ColoredBox(
              color: groupTint(context, widget.taxon.group),
              child: Center(child: GroupIcon(widget.taxon.group, size: 72)),
            )
          else
            Semantics(
              label: 'Photo ${_page + 1} of ${photos.length} of ${widget.taxon.displayName}',
              image: true,
              child: PageView.builder(
                itemCount: photos.length,
                onPageChanged: (page) => setState(() => _page = page),
                itemBuilder: (context, i) => RemotePhoto(
                  url: photos[i].urlMedium ?? photos[i].urlSquare ?? '',
                  fadeIn: const Duration(milliseconds: 300),
                  placeholder: ColoredBox(color: groupTint(context, widget.taxon.group)),
                  error: ColoredBox(
                    color: groupTint(context, widget.taxon.group),
                    child: Center(child: GroupIcon(widget.taxon.group, size: 56)),
                  ),
                ),
              ),
            ),
          Positioned(
            top: topInset + Insets.xs,
            left: Insets.md,
            child: CircleIconButton(
              icon: Icons.arrow_back_rounded,
              label: 'Back',
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Positioned(
            top: topInset + Insets.xs,
            right: Insets.md,
            child: Builder(
              builder: (buttonContext) => CircleIconButton(
                icon: Icons.ios_share_rounded,
                label: 'Share',
                onPressed: () => unawaited(_share(buttonContext)),
              ),
            ),
          ),
          if (current != null)
            Positioned(
              right: Insets.sm,
              // The pill sits in a 48 px touch target, centred.
              bottom: Radii.sheet - Insets.xxs,
              left: Insets.sm,
              child: Align(
                alignment: Alignment.centerRight,
                child: Semantics(
                  container: true,
                  link: current.sourceUrl != null,
                  label:
                      'Photo credit: ${Credits.photo(attribution: current.attribution, license: current.license)}',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: current.sourceUrl == null
                        ? null
                        : () => unawaited(openLink(context, current.sourceUrl!)),
                    child: ExcludeSemantics(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: Insets.touch),
                        child: Center(
                          widthFactor: 1,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: Insets.xs, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0x9E000000),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              Credits.photo(
                                attribution: current.attribution,
                                license: current.license,
                              ),
                              style: context.textStyles.labelSmall?.copyWith(
                                color: const Color(0xFFFFFFFF),
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (photos.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: Radii.sheet + 40,
              child: ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < photos.length; i++)
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == _page
                              ? colors.surface
                              : colors.surface.withValues(alpha: 0.5),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _share(BuildContext buttonContext) async {
    final taxon = widget.taxon;
    final box = buttonContext.findRenderObject() as RenderBox?;
    final link = taxon.inatId == null ? '' : ' https://www.inaturalist.org/taxa/${taxon.inatId}';
    final name = taxon.hasCommonName
        ? '${taxon.displayName} (${taxon.scientificName})'
        : taxon.scientificName;
    await SharePlus.instance.share(
      ShareParams(
        text: '$name$link',
        subject: taxon.displayName,
        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }
}

class _TitleSheet extends ConsumerWidget {
  const new({required this.taxon, required this.sightingCount});

  final TaxonRow taxon;
  final int sightingCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.textStyles;
    final colors = context.colors;
    final scientificFirst = ref.watch(settingsProvider.select((s) => s.scientificNamesFirst));
    final regionName = ref.watch(settingsProvider.select((s) => s.region.name));
    final names = NamesForDisplay.of(taxon, scientificFirst: scientificFirst);
    final seenBeneath = ref.watch(seenCountsProvider).value?[taxon.id] ?? 0;
    final otherNames = ref.watch(taxonNamesProvider(taxon.id)).value ?? const [];
    final children = ref.watch(taxonChildrenProvider(taxon.id)).value ?? const [];

    final shown = (taxon.commonName ?? '').toLowerCase();
    final alsoCalled = {
      for (final name in otherNames)
        if (name.kind == 'common' && name.name.toLowerCase() != shown) capitaliseFirst(name.name),
    };
    final infraspecific = taxon.isSpeciesOrBelow
        ? children.where((c) => c.rankLevel < 10).length
        : 0;
    final iucn = Credits.iucnLabel(taxon.iucnStatus);
    final establishment = Credits.establishment(taxon.establishmentMeans, regionName);

    final chips = <Widget>[
      if (taxon.isSpeciesOrBelow && sightingCount > 0)
        _Chip(
          icon: Icons.check_rounded,
          label: sightingCount == 1 ? 'Seen once' : 'Seen $sightingCount times',
          highlighted: true,
        )
      else if (taxon.isSpeciesOrBelow)
        const _Chip(label: 'Not seen yet')
      else
        _Chip(
          icon: seenBeneath > 0 ? Icons.check_rounded : null,
          label: taxon.speciesTotal == null
              ? '$seenBeneath species seen'
              : '$seenBeneath of ${Format.count(taxon.speciesTotal!)} species seen',
          highlighted: seenBeneath > 0,
        ),
      if (iucn != null) _Chip(label: 'IUCN: $iucn'),
      if (establishment != null) _Chip(label: establishment),
      if (taxon.extinct) const _Chip(label: 'Extinct'),
    ];
    final extra = [
      if (alsoCalled.isNotEmpty) 'Also called ${alsoCalled.join(', ')}',
      if (infraspecific > 0) '$infraspecific ${_infraLabel(children)}',
      if (!taxon.isSpeciesOrBelow) rankLabel(taxon.rank),
    ];

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
      ),
      padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              names.primary,
              style: text.headlineMedium?.copyWith(
                fontStyle: names.primaryItalic ? FontStyle.italic : null,
              ),
            ),
          ),
          if (names.secondary != null || taxon.authority != null) ...[
            const SizedBox(height: Insets.xxs),
            Text.rich(
              TextSpan(
                children: [
                  if (names.secondary != null)
                    TextSpan(
                      text: names.secondary,
                      style: TextStyle(fontStyle: names.secondaryItalic ? FontStyle.italic : null),
                    ),
                  if (taxon.authority != null)
                    TextSpan(
                      text: '${names.secondary == null ? '' : ' '}${taxon.authority}',
                      style: text.bodyMedium?.copyWith(color: colors.ink3),
                    ),
                ],
              ),
              style: text.bodyLarge,
            ),
          ],
          if (chips.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 6, children: chips),
          ],
          if (extra.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(extra.join(' · '), style: text.bodySmall?.copyWith(color: colors.ink2)),
          ],
        ],
      ),
    );
  }

  static String _infraLabel(List<TaxonRow> children) {
    final ranks = {for (final c in children.where((c) => c.rankLevel < 10)) c.rank};
    if (ranks.length == 1) {
      return switch (ranks.single) {
        'subspecies' => 'subspecies',
        'variety' => 'varieties',
        'form' => 'forms',
        final other => other,
      };
    }
    return 'subspecies and varieties';
  }
}

class _Chip extends StatelessWidget {
  const new({required this.label, this.icon, this.highlighted = false});

  final String label;
  final IconData? icon;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = highlighted ? colors.accent : colors.ink;
    return Container(
      constraints: const BoxConstraints(minHeight: 28),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: highlighted ? colors.accentSoft : colors.ground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: foreground), const SizedBox(width: 5)],
          Flexible(
            child: Text(
              label,
              style: (highlighted ? context.textStyles.labelMedium : context.textStyles.bodySmall)
                  ?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class _InactiveNotice extends ConsumerWidget {
  const new({required this.taxon});

  final TaxonRow taxon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final successors = taxon.successors;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('No longer in use', style: context.textStyles.titleMedium),
          const SizedBox(height: Insets.xxs),
          Text(
            successors.isEmpty
                ? 'iNaturalist has retired this name.'
                : 'iNaturalist now treats this as ${successors.length == 1 ? 'a different taxon' : '${successors.length} taxa'}:',
            style: context.textStyles.bodyMedium?.copyWith(color: colors.ink2),
          ),
          for (final id in successors)
            Consumer(
              builder: (context, ref, _) {
                final successor = ref.watch(taxonProvider(id)).value;
                return TextButton(
                  onPressed: () => context.push(Routes.taxon(id)),
                  child: Text(successor?.displayName ?? id),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _YourSightings extends ConsumerStatefulWidget {
  const new({required this.taxon, required this.sightings});

  final TaxonRow taxon;
  final List<SightingWithTaxon> sightings;

  @override
  ConsumerState<_YourSightings> createState() => _YourSightingsState();
}

class _YourSightingsState extends ConsumerState<_YourSightings> {
  static const _collapsed = 5;
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final sightings = widget.sightings;
    final places = {for (final s in sightings) ?s.sighting.placeLabel};
    final oldest = sightings.isEmpty ? null : sightings.last.sighting;
    final newest = sightings.isEmpty ? null : sightings.first.sighting;
    final latestNote = sightings.map((s) => s.sighting.notes).whereType<String>().firstOrNull;
    final shown = _showAll ? sightings : sightings.take(_collapsed).toList();
    final today = ref.watch(clockProvider)();
    String day(SightingRow s) =>
        Format.shortDate(s.observedLocal, precision: s.precision, now: today);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text('Your sightings', style: text.titleLarge),
                ),
              ),
              FilledButton.icon(
                onPressed: () => context.push(Routes.log(taxonId: widget.taxon.id)),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Log sighting'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(Insets.touch, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  textStyle: text.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: Insets.sm),
          if (sightings.isEmpty)
            Text(
              widget.taxon.isSpeciesOrBelow
                  ? "You haven't logged this yet."
                  : "You haven't logged anything in this group yet.",
              style: text.bodyMedium?.copyWith(color: colors.ink2),
            )
          else ...[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Stat(label: 'First seen', value: day(oldest!)),
                  const SizedBox(width: Insets.xs),
                  _Stat(label: 'Last seen', value: day(newest!)),
                  const SizedBox(width: Insets.xs),
                  _Stat(label: 'Places', value: '${places.length}'),
                ],
              ),
            ),
            if (latestNote != null) ...[
              const SizedBox(height: Insets.sm),
              Text('Latest note: $latestNote', style: text.bodySmall?.copyWith(color: colors.ink2)),
            ],
            const SizedBox(height: Insets.xs),
            for (final item in shown)
              _SightingLine(
                item: item,
                date: day(item.sighting),
                showName: !widget.taxon.isSpeciesOrBelow,
              ),
            if (sightings.length > _collapsed)
              TextButton(
                onPressed: () => setState(() => _showAll = !_showAll),
                child: Text(_showAll ? 'Show fewer' : 'Show all ${sightings.length}'),
              ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Expanded(
      child: MergeSemantics(
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colors.ground,
            borderRadius: BorderRadius.circular(Radii.thumb),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: context.textStyles.labelSmall?.copyWith(color: colors.ink3)),
              const SizedBox(height: 2),
              Text(value, style: context.textStyles.titleSmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _SightingLine extends StatelessWidget {
  const new({required this.item, required this.date, required this.showName});

  final SightingWithTaxon item;
  final String date;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final s = item.sighting;
    final details = [
      if (showName) item.taxon?.displayName ?? s.recordedName,
      ?s.placeLabel,
      if (s.individualCount case final count? when count > 1) '× $count',
      if (s.evidenceKind == Evidence.heard) 'Heard',
      if (!s.isWild) 'Captive',
    ].join(' · ');
    return PressableSurface(
      onTap: () => context.push(Routes.sighting(s.id)),
      radius: Radii.chip,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Insets.touch),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(date, style: context.textStyles.titleSmall),
                  if (details.isNotEmpty)
                    Text(
                      details,
                      style: context.textStyles.bodySmall?.copyWith(color: context.colors.ink2),
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: context.colors.ink3),
          ],
        ),
      ),
    );
  }
}

class _Classification extends ConsumerStatefulWidget {
  const new({required this.taxon});

  final TaxonRow taxon;

  @override
  ConsumerState<_Classification> createState() => _ClassificationState();
}

class _ClassificationState extends ConsumerState<_Classification> {
  bool _allLevels = false;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final ancestors = ref.watch(taxonAncestorsProvider(widget.taxon.id)).value ?? const [];
    final seen = ref.watch(seenCountsProvider).value ?? const {};
    final visible = [
      for (final a in ancestors)
        if (a.id != TaxonIds.life && (_allLevels || mainRanks.contains(a.rank))) a,
    ];
    final hidden = ancestors.where((a) => a.id != TaxonIds.life).length - visible.length;

    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(Insets.md, Insets.md, Insets.md, Insets.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text('Where it sits in the tree', style: text.titleLarge)),
          const SizedBox(height: Insets.xxs),
          Text(
            "How many species you've seen at each level",
            style: text.bodySmall?.copyWith(color: colors.ink2),
          ),
          const SizedBox(height: Insets.xs),
          if (ancestors.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Insets.xs),
              child: Text(
                'The classification appears once Lifer has been online.',
                style: text.bodySmall?.copyWith(color: colors.ink3),
              ),
            ),
          for (final ancestor in visible)
            _LevelRow(
              taxon: ancestor,
              trailing: Text(
                '${seen[ancestor.id] ?? 0}',
                style: text.bodySmall?.copyWith(color: colors.ink2),
              ),
              onTap: () => context.push(Routes.taxon(ancestor.id)),
            ),
          _LevelRow(
            taxon: widget.taxon,
            current: true,
            trailing: Text(
              'This one',
              style: text.labelMedium?.copyWith(color: colors.accent, fontSize: 12),
            ),
          ),
          if (hidden > 0 || _allLevels)
            TextButton(
              onPressed: () => setState(() => _allLevels = !_allLevels),
              child: Text(_allLevels ? 'Show main levels only' : 'Show all levels'),
            ),
          if (!widget.taxon.isSpeciesOrBelow)
            TextButton.icon(
              onPressed: () => context.go(Routes.treeAt(widget.taxon.id)),
              icon: const Icon(Icons.account_tree_rounded, size: 18),
              label: const Text('Browse this group in the tree'),
            ),
        ],
      ),
    );
  }
}

class _LevelRow extends StatelessWidget {
  const new({required this.taxon, required this.trailing, this.onTap, this.current = false});

  final TaxonRow taxon;
  final Widget trailing;
  final VoidCallback? onTap;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final row = Row(
      children: [
        SizedBox(
          width: 86,
          child: Text(
            rankLabel(taxon.rank).toUpperCase(),
            style: text.overline.copyWith(color: current ? colors.accent : colors.ink3),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                if (taxon.hasCommonName) ...[
                  TextSpan(text: taxon.displayName),
                  const TextSpan(text: ' '),
                  TextSpan(
                    text: taxon.scientificName,
                    style: text.bodySmall?.copyWith(
                      color: colors.ink2,
                      fontStyle: taxon.isItalic ? FontStyle.italic : null,
                    ),
                  ),
                ] else
                  TextSpan(
                    text: taxon.scientificName,
                    style: TextStyle(fontStyle: taxon.isItalic ? FontStyle.italic : null),
                  ),
              ],
            ),
            style: text.titleMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: Insets.xs),
        trailing,
      ],
    );
    return Container(
      constraints: const BoxConstraints(minHeight: Insets.touch),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: current
          ? BoxDecoration(color: colors.accentSoft, borderRadius: BorderRadius.circular(Radii.chip))
          : null,
      alignment: Alignment.centerLeft,
      child: MergeSemantics(
        child: onTap == null ? row : InkWell(onTap: onTap, child: row),
      ),
    );
  }
}

class _About extends ConsumerWidget {
  const new({required this.taxon});

  final TaxonRow taxon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(taxonSummaryProvider(taxon.id)).value;
    if (summary == null) return const SizedBox.shrink();
    final text = context.textStyles;
    final colors = context.colors;
    final link = summary.sourceUrl ?? taxon.wikipediaUrl;
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.sm),
      child: SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(header: true, child: Text('About', style: text.titleLarge)),
            const SizedBox(height: Insets.xs),
            RichSummary(summary.body, style: text.bodyMedium?.copyWith(height: 21 / 14)),
            const SizedBox(height: Insets.xs),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'From Wikipedia, ${summary.license}',
                  style: text.labelSmall?.copyWith(color: colors.ink3),
                ),
                if (link != null)
                  TextButton(
                    onPressed: () => unawaited(openLink(context, link)),
                    child: const Text('Read more'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Sources extends ConsumerWidget {
  const new({required this.taxon});

  final TaxonRow taxon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.textStyles;
    final colors = context.colors;
    final ids = ref.watch(taxonExternalIdsProvider(taxon.id)).value ?? const [];
    final col = ids.where((e) => e.system == 'col').firstOrNull;
    final checkedOn = Format.shortDate(
      DateTime.fromMillisecondsSinceEpoch(taxon.detailsFetchedAt ?? taxon.fetchedAt),
      now: ref.watch(clockProvider)(),
    );
    final checked = checkedOn == 'Today' || checkedOn == 'Yesterday'
        ? checkedOn.toLowerCase()
        : 'on $checkedOn';
    final colNote = col == null
        ? null
        : col.value.isEmpty
        ? 'Not found in the Catalogue of Life.'
        : col.acceptedName != null
        ? 'The Catalogue of Life uses ${col.acceptedName}.'
        : 'The Catalogue of Life agrees on ${taxon.scientificName}.';
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text('Names & sources', style: text.titleLarge)),
          const SizedBox(height: Insets.xs),
          Text(
            ['Reference taxonomy: iNaturalist, checked $checked.', ?colNote].join(' '),
            style: text.bodySmall?.copyWith(color: colors.ink2, height: 19 / 13),
          ),
          const SizedBox(height: Insets.xs),
          Wrap(
            spacing: Insets.xs,
            children: [
              if (taxon.inatId case final inatId?)
                TextButton(
                  onPressed: () =>
                      unawaited(openLink(context, 'https://www.inaturalist.org/taxa/$inatId')),
                  child: Text('iNaturalist $inatId'),
                ),
              if (col != null && col.value.isNotEmpty)
                TextButton(
                  onPressed: () => unawaited(
                    openLink(context, 'https://www.catalogueoflife.org/data/taxon/${col.value}'),
                  ),
                  child: Text('Catalogue of Life ${col.value}'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
