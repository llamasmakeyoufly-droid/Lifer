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
                            icon: Icons.cloud_off,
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
    final heroHeight = 300 + MediaQuery.paddingOf(context).top * 0.5;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _Hero(taxon: taxon, photos: photos, height: heroHeight),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.md, Insets.screen, Insets.xxl),
            sliver: SliverList.list(
              children: [
                _TitleBlock(taxon: taxon, sightingCount: sightings.length),
                if (!taxon.isActive) ...[
                  const SizedBox(height: Insets.lg),
                  _InactiveNotice(taxon: taxon),
                ],
                _YourSightings(taxon: taxon, sightings: sightings),
                _Classification(taxon: taxon),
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

/// A part of the page: a rule, a title, then what it holds.
class _Section extends StatelessWidget {
  const new({required this.title, required this.children, this.subtitle, this.action});

  final String title;
  final String? subtitle;

  /// Set at the end of the title line, such as "Log sighting".
  final Widget? action;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    return Padding(
      padding: const EdgeInsets.only(top: Insets.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(),
          const SizedBox(height: Insets.lg),
          Row(
            children: [
              Expanded(
                child: Semantics(header: true, child: Text(title, style: text.titleLarge)),
              ),
              ?action,
            ],
          ),
          if (subtitle case final subtitle?) ...[
            const SizedBox(height: Insets.xxs),
            Text(subtitle, style: text.bodySmall?.copyWith(color: context.colors.muted)),
          ],
          const SizedBox(height: Insets.sm),
          ...children,
        ],
      ),
    );
  }
}

/// The photos, full width, with the credit for the one showing set under
/// them as a caption.
class _Hero extends StatefulWidget {
  const new({required this.taxon, required this.photos, required this.height});

  final TaxonRow taxon;
  final List<TaxonPhotoRow> photos;
  final double height;

  @override
  State<_Hero> createState() => _HeroState();
}

class _HeroState extends State<_Hero> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textStyles;
    final photos = widget.photos;
    final group = widget.taxon.group;
    final topInset = MediaQuery.paddingOf(context).top;
    final current = photos.isEmpty ? null : photos[_page.clamp(0, photos.length - 1)];
    final credit = current == null
        ? null
        : Credits.photo(attribution: current.attribution, license: current.license);
    Widget blank({double? icon}) => ColoredBox(
      color: colors.paper2,
      child: icon == null ? null : Center(child: GroupIcon(group, size: icon)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: widget.height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (photos.isEmpty)
                blank(icon: 72)
              else
                Semantics(
                  label: 'Photo ${_page + 1} of ${photos.length} of ${widget.taxon.displayName}',
                  image: true,
                  child: PageView.builder(
                    itemCount: photos.length,
                    onPageChanged: (page) => setState(() => _page = page),
                    itemBuilder: (context, i) => RemotePhoto(
                      url: photos[i].urlMedium ?? photos[i].urlSquare ?? '',
                      fadeIn: Motion.long,
                      placeholder: blank(),
                      error: blank(icon: 56),
                    ),
                  ),
                ),
              PositionedDirectional(
                top: topInset + Insets.xs,
                start: Insets.sm,
                child: HeaderIconButton(
                  icon: Icons.arrow_back,
                  label: 'Back',
                  overPhoto: true,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
              PositionedDirectional(
                top: topInset + Insets.xs,
                end: Insets.sm,
                child: Builder(
                  builder: (buttonContext) => HeaderIconButton(
                    icon: Icons.ios_share,
                    label: 'Share',
                    overPhoto: true,
                    onPressed: () => unawaited(_share(buttonContext)),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (current != null && credit != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.screen),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    container: true,
                    link: current.sourceUrl != null,
                    label: 'Photo credit: $credit',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: current.sourceUrl == null
                          ? null
                          : () => unawaited(openLink(context, current.sourceUrl!)),
                      child: ExcludeSemantics(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: Insets.touch),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              credit,
                              style: text.bodySmall?.copyWith(color: colors.muted),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (photos.length > 1) ...[
                  const SizedBox(width: Insets.sm),
                  // The photo itself says which one it is.
                  ExcludeSemantics(
                    child: Text(
                      '${_page + 1} of ${photos.length}',
                      style: text.labelMedium?.copyWith(color: colors.muted),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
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

/// The names, whether you have seen it, and a few facts in two columns.
class _TitleBlock extends ConsumerWidget {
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

    final seen = taxon.isSpeciesOrBelow ? sightingCount > 0 : seenBeneath > 0;
    final status = switch (taxon.isSpeciesOrBelow) {
      true when sightingCount == 1 => 'Seen once',
      true when sightingCount > 1 => 'Seen $sightingCount times',
      true => 'Not seen yet',
      false when taxon.speciesTotal == null => '$seenBeneath species seen',
      false => '$seenBeneath of ${Format.count(taxon.speciesTotal!)} species seen',
    };
    final facts = [
      if (!taxon.isSpeciesOrBelow) ('Rank', rankLabel(taxon.rank)),
      if (iucn != null) ('IUCN status', iucn),
      if (establishment != null) ('Origin', establishment),
      if (alsoCalled.isNotEmpty) ('Also called', alsoCalled.join(', ')),
      if (infraspecific > 0) ('Includes', '$infraspecific ${_infraLabel(children)}'),
    ];

    final secondary = names.secondary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            names.primary,
            style: text.headlineLarge?.copyWith(
              fontStyle: names.primaryItalic ? FontStyle.italic : null,
            ),
          ),
        ),
        if (secondary != null || taxon.authority != null) ...[
          const SizedBox(height: Insets.xxs),
          Text.rich(
            TextSpan(
              children: [
                if (secondary != null)
                  TextSpan(
                    text: secondary,
                    style: names.secondaryScientific
                        ? text.scientific.copyWith(
                            fontSize: 18,
                            height: 24 / 18,
                            fontStyle: names.secondaryItalic ? FontStyle.italic : FontStyle.normal,
                          )
                        : text.bodyLarge,
                  ),
                if (taxon.authority case final authority?)
                  TextSpan(
                    text: '${secondary == null ? '' : '  '}$authority',
                    style: text.bodySmall?.copyWith(color: colors.muted),
                  ),
              ],
            ),
            style: text.bodyLarge?.copyWith(color: colors.ink2),
          ),
        ],
        const SizedBox(height: Insets.md),
        Row(
          children: [
            if (seen) ...[
              Icon(Icons.check, size: 20, color: colors.accent),
              const SizedBox(width: Insets.xxs),
            ],
            Flexible(
              child: Text(
                status,
                style: text.labelLarge?.copyWith(
                  color: seen ? colors.accent : colors.muted,
                  fontWeight: seen ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            if (taxon.extinct) ...[const SizedBox(width: Insets.sm), const Tag('Extinct')],
          ],
        ),
        if (facts.isNotEmpty) ...[
          const SizedBox(height: Insets.sm),
          for (final (label, value) in facts) _Fact(label: label, value: value),
        ],
      ],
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

/// A label and its value, in the same two columns as a sighting's record.
class _Fact extends StatelessWidget {
  const new({required this.label, required this.value});

  static const double labelWidth = 116;

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            SizedBox(
              width: labelWidth,
              child: Text(label, style: text.bodyMedium?.copyWith(color: context.colors.muted)),
            ),
            Expanded(child: Text(value, style: text.bodyMedium)),
          ],
        ),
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
    return Well(
      padding: const EdgeInsets.fromLTRB(Insets.md, Insets.md, Insets.md, Insets.xs),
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
                return InlineLink(
                  label: successor?.displayName ?? id,
                  onPressed: () => context.push(Routes.taxon(id)),
                );
              },
            ),
          if (successors.isEmpty) const SizedBox(height: Insets.xs),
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

    return _Section(
      title: 'Your sightings',
      action: FilledButton.icon(
        onPressed: () => context.push(Routes.log(taxonId: widget.taxon.id)),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Log sighting'),
        style: FilledButton.styleFrom(
          minimumSize: const Size(Insets.touch, 40),
          padding: const EdgeInsets.symmetric(horizontal: 14),
        ),
      ),
      children: [
        if (sightings.isEmpty)
          Text(
            widget.taxon.isSpeciesOrBelow
                ? "You haven't logged this yet."
                : "You haven't logged anything in this group yet.",
            style: text.bodyMedium?.copyWith(color: colors.ink2),
          )
        else ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Stat(label: 'First seen', value: day(oldest!)),
              _Stat(label: 'Last seen', value: day(newest!)),
              _Stat(label: 'Places', value: Format.count(places.length)),
            ],
          ),
          if (latestNote != null) ...[
            const SizedBox(height: Insets.md),
            Well(
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Latest note', style: text.labelMedium?.copyWith(color: colors.muted)),
                    const SizedBox(height: Insets.xxs),
                    Text(latestNote, style: text.bodyMedium),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: Insets.md),
          const Divider(),
          for (final item in shown) ...[
            _SightingLine(
              item: item,
              date: day(item.sighting),
              showName: !widget.taxon.isSpeciesOrBelow,
            ),
            const Divider(),
          ],
          if (sightings.length > _collapsed)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: InlineLink(
                label: _showAll ? 'Show fewer' : 'Show all ${sightings.length}',
                onPressed: () => setState(() => _showAll = !_showAll),
              ),
            ),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    return Expanded(
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: text.labelMedium?.copyWith(color: context.colors.muted)),
            const SizedBox(height: 2),
            Text(value, style: text.titleMedium),
          ],
        ),
      ),
    );
  }
}

/// One sighting as a line: the date in the first column, then where and how.
class _SightingLine extends StatelessWidget {
  const new({required this.item, required this.date, required this.showName});

  final SightingWithTaxon item;
  final String date;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final s = item.sighting;
    final details = capitaliseFirst(
      [
        if (showName) item.taxon?.displayName ?? s.recordedName,
        ?s.placeLabel,
        if (s.individualCount case final count? when count > 1) '×$count',
        if (s.evidenceKind == Evidence.heard) 'heard',
        if (!s.isWild) 'captive',
      ].join(', '),
    );
    return PressableSurface(
      onTap: () => context.push(Routes.sighting(s.id)),
      radius: Radii.box,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Insets.touch),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Insets.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              SizedBox(
                width: _Fact.labelWidth,
                child: Text(date, style: text.titleSmall),
              ),
              Expanded(
                child: Text(details, style: text.bodyMedium?.copyWith(color: context.colors.muted)),
              ),
            ],
          ),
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
    final count = text.labelMedium?.copyWith(color: colors.muted);

    return _Section(
      title: 'Where it sits in the tree',
      subtitle: "How many species you've seen at each level",
      children: [
        if (ancestors.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: Insets.xs),
            child: Text(
              'The classification appears once Lifer has been online.',
              style: text.bodySmall?.copyWith(color: colors.muted),
            ),
          ),
        const Divider(),
        for (final ancestor in visible) ...[
          _LevelRow(
            taxon: ancestor,
            trailing: Text('${seen[ancestor.id] ?? 0}', style: count),
            onTap: () => context.push(Routes.taxon(ancestor.id)),
          ),
          const Divider(),
        ],
        _LevelRow(
          taxon: widget.taxon,
          current: true,
          trailing: Text(
            'This one',
            style: text.labelMedium?.copyWith(color: colors.accent, fontWeight: FontWeight.w600),
          ),
        ),
        const Divider(),
        if (hidden > 0 || _allLevels)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: InlineLink(
              label: _allLevels ? 'Show main levels only' : 'Show all levels',
              onPressed: () => setState(() => _allLevels = !_allLevels),
            ),
          ),
        if (!widget.taxon.isSpeciesOrBelow)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: InlineLink(
              label: 'Browse this group in the tree',
              icon: const Icon(Icons.account_tree_outlined, size: 18),
              onPressed: () => context.go(Routes.treeAt(widget.taxon.id)),
            ),
          ),
      ],
    );
  }
}

/// One level of the classification: its rank in the first column, then its
/// names, then how many species you have seen in it.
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
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: Insets.touch),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Insets.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            SizedBox(
              width: _Fact.labelWidth,
              child: Text(
                rankLabel(taxon.rank),
                style: text.bodyMedium?.copyWith(
                  color: current ? colors.accent : colors.muted,
                  fontWeight: current ? FontWeight.w600 : null,
                ),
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
                        style: text.scientific.copyWith(
                          fontSize: 14,
                          color: colors.muted,
                          fontStyle: taxon.isItalic ? FontStyle.italic : FontStyle.normal,
                        ),
                      ),
                    ] else
                      TextSpan(
                        text: taxon.scientificName,
                        style: TextStyle(
                          fontStyle: taxon.isItalic ? FontStyle.italic : FontStyle.normal,
                        ),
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
        ),
      ),
    );
    return MergeSemantics(
      child: onTap == null
          ? row
          : InkWell(onTap: onTap, borderRadius: BorderRadius.circular(Radii.box), child: row),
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
    return _Section(
      title: 'About',
      children: [
        RichSummary(summary.body, style: text.bodyLarge),
        const SizedBox(height: Insets.xs),
        Wrap(
          spacing: Insets.md,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'From Wikipedia, ${summary.license}',
              style: text.bodySmall?.copyWith(color: colors.muted),
            ),
            if (link != null)
              InlineLink(label: 'Read more', onPressed: () => unawaited(openLink(context, link))),
          ],
        ),
      ],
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
    final checked = Format.relativeDay(
      DateTime.fromMillisecondsSinceEpoch(taxon.detailsFetchedAt ?? taxon.fetchedAt),
      now: ref.watch(clockProvider)(),
    );
    final colNote = col == null
        ? null
        : col.value.isEmpty
        ? 'Not found in the Catalogue of Life.'
        : col.acceptedName != null
        ? 'The Catalogue of Life uses ${col.acceptedName}.'
        : 'The Catalogue of Life agrees on ${taxon.scientificName}.';
    return _Section(
      title: 'Names and sources',
      children: [
        Text(
          ['Reference taxonomy: iNaturalist, checked $checked.', ?colNote].join(' '),
          style: text.bodyMedium?.copyWith(color: colors.ink2),
        ),
        Wrap(
          spacing: Insets.lg,
          children: [
            if (taxon.inatId case final inatId?)
              InlineLink(
                label: 'iNaturalist $inatId',
                onPressed: () =>
                    unawaited(openLink(context, 'https://www.inaturalist.org/taxa/$inatId')),
              ),
            if (col != null && col.value.isNotEmpty)
              InlineLink(
                label: 'Catalogue of Life ${col.value}',
                onPressed: () => unawaited(
                  openLink(context, 'https://www.catalogueoflife.org/data/taxon/${col.value}'),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
