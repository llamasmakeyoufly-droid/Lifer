import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/rendering.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:lifer/app/format.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/shell.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/map.dart';
import 'package:lifer/app/widgets/photos.dart';
import 'package:lifer/app/widgets/taxon_widgets.dart';
import 'package:lifer/data/repositories/life_list_repository.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/domain/milestones.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/features/life_list/life_list_providers.dart';
import 'package:lifer/features/sighting/sighting_story.dart';
import 'package:lifer/features/taxonomy_updates/taxonomy_updates_providers.dart';
import 'package:lifer/features/tree/taxon_route.dart';
import 'package:material_ui/material_ui.dart';

/// Where the app opens, laid out like the cover and first fold of a walker's
/// map: the orange cover with the date, your latest sighting and its route
/// through the tree, your list measured against the next milestone, and
/// the groups you have seen as tabs down the sheet's edge.
class HomeScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider)();
    final summary = ref.watch(lifeListSummaryProvider).value ?? LifeListSummary.empty;
    final latest = ref.watch(latestSightingsProvider).value ?? const [];
    final ordinals = ref.watch(sightingOrdinalsProvider).value ?? const {};
    final reviews = ref.watch(openReviewCountProvider).value ?? 0;
    final unidentified = ref.watch(unidentifiedSightingsProvider).value?.length ?? 0;
    final tabs = latest.isEmpty ? const <RailTab>[] : _tabs(summary);
    final rail = tabs.isNotEmpty;

    final notices = [
      if (reviews > 0)
        _Notice(
          icon: Icons.call_split,
          text: reviews == 1
              ? 'A taxonomy change needs your choice'
              : '$reviews taxonomy changes need your choice',
          onTap: () => unawaited(context.push(Routes.updates)),
        ),
    ];

    final sheet = <Widget>[
      for (final notice in notices) ...[notice, const Divider()],
      const SizedBox(height: Insets.md),
      if (latest.isEmpty)
        const _StartList()
      else ...[
        _LatestSighting(item: latest.first, ordinal: ordinals[latest.first.sighting.id], now: now),
        // With the heading's own touch-height padding, 32 between the route
        // and the heading's text.
        const SizedBox(height: Insets.lg),
        _ListSummary(summary: summary, year: now.year, unidentified: unidentified),
        if (latest.length > 1) ...[
          const SizedBox(height: Insets.xxl),
          const SectionHeader('Earlier sightings'),
          const SizedBox(height: Insets.xs),
        ],
      ],
    ];
    final earlier = latest.length > 1 ? latest.sublist(1) : const <SightingWithTaxon>[];

    Widget page(double extra) {
      // Clear of the rail: on a wide screen the column's own margin gives
      // it room.
      final end = rail ? math.max(Insets.screen, TabRail.width + Insets.sm - extra) : Insets.screen;
      // Clear of the Log sighting button.
      final bottom = LogSightingButton.clearanceOf(context) + Insets.md;
      return CoverPage(
        controller: _scroll,
        band: _HomeBand(now: now),
        slivers: [
          SliverPadding(
            padding: EdgeInsetsDirectional.only(
              start: Insets.screen,
              end: end,
              bottom: earlier.isEmpty ? bottom : 0,
            ),
            sliver: SliverList.list(children: sheet),
          ),
          // The strip runs off the screen's edge, so the tile cut short
          // there says the row goes on.
          if (earlier.isNotEmpty)
            SheetBleed(
              sliver: SliverPadding(
                padding: EdgeInsets.only(bottom: bottom),
                sliver: SliverToBoxAdapter(
                  child: _SightingStrip(
                    items: earlier,
                    ordinals: ordinals,
                    now: now,
                    padding: EdgeInsetsDirectional.only(
                      start: Insets.screen + extra,
                      end: end + extra,
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    }

    // One tree with or without the rail, so the sheet keeps its scroll
    // position when the rail arrives.
    return Scaffold(
      body: Stack(
        children: [
          Measured(builder: (context, extra) => page(extra)),
          // The rail rises with the cover as it scrolls away, and stops short
          // of the Log sighting button.
          if (rail)
            ListenableBuilder(
              listenable: _scroll,
              builder: (context, child) {
                final band = _HomeBand.heightOf(context);
                final offset = _scroll.hasClients ? _scroll.offset : 0.0;
                final top =
                    MediaQuery.paddingOf(context).top + math.max(0, band - offset) + Insets.md;
                return PositionedDirectional(
                  end: 0,
                  top: top,
                  bottom: LogSightingButton.floats(context)
                      ? LogSightingButton.height + LogSightingButton.margin + Insets.xs
                      : Insets.md,
                  child: child!,
                );
              },
              child: TabRail(
                tabs: tabs,
                current: latest.first.taxon?.group,
                onOpen: (group) => context.go(Routes.treeAt(group.taxonId)),
              ),
            ),
        ],
      ),
    );
  }

  /// One tab per group on your list, most species first.
  static List<RailTab> _tabs(LifeListSummary summary) {
    final counts = <LifeGroup, int>{};
    for (final (:group, :count) in summary.topGroups) {
      final life = LifeGroup.of(group);
      counts[life] = (counts[life] ?? 0) + count;
    }
    final tabs = [
      for (final MapEntry(key: group, value: count) in counts.entries)
        RailTab(group: group, count: count),
    ]..sort((a, b) => b.count.compareTo(a.count));
    return tabs;
  }
}

/// The cover: the wordmark, search, and the date.
class _HomeBand extends StatelessWidget {
  const new({required this.now});

  final DateTime now;

  // The band's own padding, from [CoverBand].
  static const double _top = Insets.xxs;
  static const double _bottom = Insets.md;

  /// The band's height at the current text size, for laying the rail below it.
  static double heightOf(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final text = context.textStyles;
    double line(TextStyle? style) => scaler.scale(style!.fontSize!) * style.height!;
    return _top + math.max(Insets.touch, line(text.wordmark)) + line(text.labelLarge) + _bottom;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textStyles;
    return CoverBand(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Insets.touch),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text('Lifer', style: text.wordmark.copyWith(color: colors.coverMark)),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.search),
                  tooltip: 'Search species',
                  onPressed: () => unawaited(context.push(Routes.search)),
                ),
              ],
            ),
          ),
          Text(
            DateFormat('EEEE d MMMM', Format.locale).format(now),
            style: text.labelLarge?.copyWith(color: colors.onCover),
          ),
        ],
      ),
    );
  }
}

/// Your newest sighting: its photo, with a yellow label if it was a lifer;
/// its name and story; and its route through the tree.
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
        PressableSurface(
          radius: Radii.box,
          label: [
            'Photo of ${taxon?.displayName ?? sighting.recordedName}',
            if (lifer && number == null) 'a lifer',
            if (lifer && number != null) 'number $number on your list',
          ].join(', '),
          onTap: () => unawaited(context.push(Routes.sighting(sighting.id))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(Radii.box),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      LargePhoto(photo: photo, group: group),
                      if (lifer)
                        PositionedDirectional(
                          start: Insets.xs,
                          bottom: Insets.xs,
                          child: LiferLabel(number: number),
                        ),
                    ],
                  ),
                ),
              ),
              if (photo == null) const SizedBox(height: Insets.sm),
            ],
          ),
        ),
        // The photo opens the sighting, so its credit is a caption here.
        if (photo != null) PhotoCredit(photo: photo, linked: false),
        PressableSurface(
          radius: Radii.box,
          onTap: () => unawaited(context.push(Routes.sighting(sighting.id))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (taxon == null)
                Wrap(
                  spacing: Insets.xs,
                  runSpacing: Insets.xxs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(sighting.recordedName, style: text.headlineMedium),
                    const Tag('To identify'),
                  ],
                )
              else
                TaxonNameText(
                  taxon: taxon,
                  showRank: !taxon.isSpeciesOrBelow,
                  primaryStyle: text.headlineMedium,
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
        if (taxon != null) ...[
          const SizedBox(height: Insets.md),
          TaxonRoute(taxon: taxon, sightingId: sighting.id),
        ],
      ],
    );
  }
}

/// Your total, this year's lifers and the sightings still to name; then the
/// distance to the next milestone on a scale bar, with its sentence beneath
/// as a map prints a scale's caption.
class _ListSummary extends StatefulWidget {
  const new({required this.summary, required this.year, required this.unidentified});

  final LifeListSummary summary;

  /// The year that [LifeListSummary.thisYear] counts.
  final int year;

  /// Sightings still waiting for a name.
  final int unidentified;

  @override
  State<_ListSummary> createState() => _ListSummaryState();
}

class _ListSummaryState extends State<_ListSummary> {
  late final _identify = TapGestureRecognizer()
    ..onTap = () => unawaited(context.push(Routes.list(group: 'unidentified')));

  @override
  void dispose() {
    _identify.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final summary = widget.summary;
    final unidentified = widget.unidentified;
    final total = summary.total;
    final next = Milestones.next(total);
    final previous = Milestones.previous(total);
    final milestone = switch (total) {
      0 => 'Your first milestone is ${Format.count(next)} species.',
      _ when total == previous =>
        "You've reached ${Format.count(total)} species. Next, ${Format.count(next)}.",
      _ => '${Format.count(next - total)} more to reach ${Format.count(next)} species.',
    };
    final count = total == 1 ? '1 species' : '${Format.count(total)} species';
    final year = summary.thisYear > 0
        ? ' · ${Format.count(summary.thisYear)} new in ${widget.year}'
        : '';
    final lead = '$count$year · ';
    final identify = '${Format.count(unidentified)}\u00A0to\u00A0identify';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          'Your life list',
          action: 'See your list',
          onAction: () => unawaited(context.push(Routes.list())),
        ),
        // The sightings still to name end the count's line as a link set in
        // the text, so they take no row of their own; its touch target reaches
        // into the space beneath to keep the full touch height.
        _ReachBelow(
          link: unidentified > 0
              ? TextRange(start: lead.length, end: lead.length + identify.length)
              : null,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: count, style: text.titleMedium),
                if (year.isNotEmpty) TextSpan(text: year),
                if (unidentified > 0) ...[
                  const TextSpan(text: ' · '),
                  TextSpan(
                    // Kept together when the line wraps.
                    text: identify,
                    semanticsLabel: unidentified == 1
                        ? '1 sighting to identify'
                        : '${Format.count(unidentified)} sightings to identify',
                    style: text.labelLarge?.copyWith(
                      color: colors.link,
                      fontWeight: FontWeight.w600,
                    ),
                    recognizer: _identify,
                  ),
                ],
              ],
            ),
            style: text.bodyLarge?.copyWith(color: colors.ink2),
          ),
        ),
        const SizedBox(height: Insets.sm),
        ScaleBar(from: previous, to: next, value: total),
        const SizedBox(height: Insets.xs),
        Text(milestone, style: text.bodyMedium?.copyWith(color: colors.ink2)),
      ],
    );
  }
}

/// The sightings before the latest, as photos in a row you can scroll.
class _SightingStrip extends ConsumerWidget {
  const new({
    required this.items,
    required this.ordinals,
    required this.now,
    required this.padding,
  });

  final List<SightingWithTaxon> items;
  final Map<String, int> ordinals;
  final DateTime now;

  /// Around the row, inside the scrolling: the row itself runs edge to edge.
  final EdgeInsetsGeometry padding;

  static const double _width = 128;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scientificFirst = ref.watch(settingsProvider.select((s) => s.scientificNamesFirst));
    // At most eight, so laid out at once: the row is as tall as its tallest
    // item at any text size.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Insets.sm,
        children: [
          for (final item in items) _item(context, item, scientificFirst: scientificFirst),
        ],
      ),
    );
  }

  Widget _item(BuildContext context, SightingWithTaxon item, {required bool scientificFirst}) {
    final text = context.textStyles;
    final colors = context.colors;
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
            TaxonThumb(photo: item.photo, group: taxon?.group ?? LifeGroup.other, size: _width),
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
              Format.shortDate(sighting.observedLocal, precision: sighting.precision, now: now),
              style: text.labelMedium?.copyWith(color: colors.muted),
            ),
            if (taxon == null || lifer) ...[
              const SizedBox(height: Insets.xxs),
              if (taxon == null) const Tag('To identify') else const Tag('Lifer', good: true),
            ],
          ],
        ),
      ),
    );
  }
}

/// What a new list says: where to start, and the first milestone on the
/// scale it will be measured against. Log sighting, below, is the way in.
class _StartList extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final first = Milestones.next(0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Insets.lg),
        Semantics(header: true, child: Text('Start your list', style: text.headlineMedium)),
        const SizedBox(height: Insets.xs),
        Text(
          'Log the first thing you see: a bird, a tree, a mushroom. '
          'It saves straight away, even offline, and starts your tree.',
          style: text.bodyLarge?.copyWith(color: colors.ink2),
        ),
        const SizedBox(height: Insets.xxl),
        Text(
          'Your first milestone is ${Format.count(first)} species.',
          style: text.bodyMedium?.copyWith(color: colors.ink2),
        ),
        const SizedBox(height: Insets.sm),
        ScaleBar(from: 0, to: first, value: 0),
      ],
    );
  }
}

/// Something waiting for you: a row that opens it.
class _Notice extends StatelessWidget {
  const new({required this.icon, required this.text, required this.onTap});

  final IconData icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return PressableSurface(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          children: [
            Icon(icon, color: colors.link, size: 20),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Insets.sm),
                child: Text(
                  text,
                  style: context.textStyles.bodyLarge?.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w500,
                  ),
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

/// Extends the touch target of an inline link [link] on the last line of its
/// [child] into the empty space beneath it, up to [Insets.touch] from the
/// line's top.
class _ReachBelow extends SingleChildRenderObjectWidget {
  const new({required this.link, required super.child});

  final TextRange? link;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderReachBelow(link);

  @override
  void updateRenderObject(BuildContext context, _RenderReachBelow renderObject) {
    renderObject.link = link;
  }
}

class _RenderReachBelow extends RenderProxyBox {
  new(this._link);

  TextRange? _link;

  TextRange? get link => _link;
  set link(TextRange? value) {
    if (_link == value) return;
    _link = value;
  }

  static RenderParagraph? _paragraph(RenderObject? node) {
    if (node is RenderParagraph) return node;
    RenderParagraph? found;
    node?.visitChildren((child) {
      found ??= _paragraph(child);
    });
    return found;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (size.contains(position)) return super.hitTest(result, position: position);
    final link = _link;
    if (link == null || position.dy < size.height || position.dx < 0 || position.dx > size.width) {
      return false;
    }
    final paragraph = _paragraph(child);
    if (paragraph == null) return false;
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: link.start, extentOffset: link.end),
      boxHeightStyle: ui.BoxHeightStyle.max,
    );
    for (final box in boxes) {
      final rect = box.toRect();
      if (rect.bottom >= size.height - 1 &&
          position.dx >= rect.left &&
          position.dx <= rect.right &&
          position.dy <= rect.top + Insets.touch) {
        return super.hitTest(result, position: Offset(position.dx, rect.center.dy));
      }
    }
    return false;
  }
}
