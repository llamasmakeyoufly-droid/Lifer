import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/rendering.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:lifer/app/format.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/group_icon.dart';
import 'package:lifer/app/widgets/map.dart';
import 'package:lifer/app/widgets/photos.dart';
import 'package:lifer/app/widgets/taxon_widgets.dart';
import 'package:lifer/data/repositories/life_list_repository.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/domain/milestones.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/features/home/android_home.dart';
import 'package:lifer/features/life_list/life_list_providers.dart';
import 'package:lifer/features/sighting/sighting_story.dart';
import 'package:lifer/features/taxonomy_updates/taxonomy_updates_providers.dart';
import 'package:lifer/features/tree/taxon_route.dart';
import 'package:material_ui/material_ui.dart';

/// A personal record: the latest sighting, its place in the tree, and the
/// life list. Group links stay in the reading flow, leaving the whole
/// screen width for names and photographs.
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
    final groups = _groups(summary);
    final android = Theme.of(context).platform == TargetPlatform.android;
    return Scaffold(
      body: CoverPage(
        band: android ? AndroidHomeHeader(now: now) : _HomeBand(now: now),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              Insets.screen,
              android ? Insets.xxs : Insets.md,
              Insets.screen,
              Insets.xl,
            ),
            sliver: SliverList.list(
              children: [
                if (reviews > 0) ...[
                  _Notice(
                    icon: Icons.call_split,
                    text: reviews == 1
                        ? 'A taxonomy change needs your choice'
                        : '$reviews taxonomy changes need your choice',
                    onTap: () => unawaited(context.push(Routes.updates)),
                  ),
                  const SizedBox(height: Insets.md),
                ],
                if (latest.isEmpty) ...[
                  if (android) const AndroidWelcome() else const _StartList(),
                ] else ...[
                  _LatestSighting(
                    item: latest.first,
                    ordinal: ordinals[latest.first.sighting.id],
                    now: now,
                  ),
                  SizedBox(height: android ? Insets.md : Insets.xl),
                  const Divider(),
                  SizedBox(height: android ? Insets.xxs : Insets.md),
                  _ListSummary(summary: summary, year: now.year, unidentified: unidentified),
                  if (android && groups.length > 1) GroupBreakdown(groups: groups),
                  if (groups.isNotEmpty) _GroupLinks(groups: groups),
                  if (latest.length > 1) ...[
                    SizedBox(height: android ? Insets.md : Insets.xl),
                    const SectionHeader('Earlier sightings'),
                    const SizedBox(height: Insets.xs),
                    for (final item in latest.skip(1))
                      _EarlierSighting(
                        item: item,
                        lifer: ordinals[item.sighting.id] == 1,
                        now: now,
                      ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static List<({LifeGroup group, int count})> _groups(LifeListSummary summary) {
    final counts = <LifeGroup, int>{};
    for (final (:group, :count) in summary.topGroups) {
      final life = LifeGroup.of(group);
      counts[life] = (counts[life] ?? 0) + count;
    }
    return [
      for (final MapEntry(key: group, value: count) in counts.entries) (group: group, count: count),
    ]..sort((a, b) => b.count.compareTo(a.count));
  }
}

/// Compact, full-height links to the groups on the list. Horizontal scroll
/// leaves labels at the person's chosen text size, even with many groups.
class _GroupLinks extends StatelessWidget {
  const new({required this.groups});

  final List<({LifeGroup group, int count})> groups;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Your list by group',
      explicitChildNodes: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: Insets.lg,
          children: [
            for (final (:group, :count) in groups)
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () => context.go(Routes.treeAt(group.taxonId)),
                child: Semantics(
                  label: '${group.label}, ${Format.count(count)} species',
                  child: ExcludeSemantics(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: Insets.xs,
                      children: [
                        GroupIcon(group, size: 18),
                        Text(group.label, style: context.textStyles.labelMedium),
                        Text(
                          Format.count(count),
                          style: context.textStyles.labelMedium?.copyWith(
                            color: context.colors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HomeBand extends StatelessWidget {
  const new({required this.now});

  final DateTime now;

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
                    child: Text('Lifer', style: text.wordmark.copyWith(color: colors.link)),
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
            style: text.bodyMedium?.copyWith(color: colors.muted),
          ),
        ],
      ),
    );
  }
}

/// A credited species photo takes priority. Android can also show a local
/// landscape when a photo is missing or the network is unavailable.
class _LatestSighting extends ConsumerWidget {
  const new({required this.item, required this.ordinal, required this.now});

  final SightingWithTaxon item;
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
    final android = Theme.of(context).platform == TargetPlatform.android;
    void open() => unawaited(context.push(Routes.sighting(sighting.id)));

    final name = taxon == null
        ? Wrap(
            spacing: Insets.xs,
            runSpacing: Insets.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(sighting.recordedName, style: text.headlineMedium),
              const Tag('To identify'),
            ],
          )
        : TaxonNameText(
            taxon: taxon,
            showRank: !taxon.isSpeciesOrBelow,
            primaryStyle: android ? text.headlineLarge : text.headlineMedium,
            maxLines: 2,
          );

    final label = Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: Insets.sm,
      runSpacing: Insets.xs,
      children: [
        Text(
          'Latest sighting',
          style: text.labelMedium?.copyWith(color: android ? colors.link : colors.muted),
        ),
        if (lifer) LiferLabel(number: number),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (android) ...[
          AndroidSightingMedia(
            photo: photo,
            name: taxon?.displayName ?? sighting.recordedName,
            onTap: open,
          ),
          label,
          const SizedBox(height: Insets.xxs),
        ] else ...[
          label,
          const SizedBox(height: Insets.md),
          if (photo != null) ...[
            PressableSurface(
              radius: Radii.box,
              label: 'Photo of ${taxon?.displayName ?? sighting.recordedName}',
              onTap: open,
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: LargePhoto(photo: photo, group: group),
              ),
            ),
            PhotoCredit(photo: photo, linked: false),
          ],
        ],
        PressableSurface(
          radius: Radii.box,
          onTap: open,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: name),
                  if (android)
                    Padding(
                      padding: const EdgeInsets.only(top: Insets.md),
                      child: Icon(Icons.chevron_right, color: colors.muted),
                    )
                  else if (photo == null) ...[
                    const SizedBox(width: Insets.md),
                    ExcludeSemantics(child: GroupIcon(group, size: 48)),
                  ],
                ],
              ),
              SizedBox(height: android ? Insets.xs : Insets.sm),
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
          SizedBox(height: android ? Insets.sm : Insets.lg),
          TaxonRoute(taxon: taxon, sightingId: sighting.id),
        ],
      ],
    );
  }
}

/// Your total, this year's lifers, the sightings still to name and the next milestone.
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
        const SizedBox(height: Insets.xs),
        IgnorePointer(
          child: Text(milestone, style: text.bodyMedium?.copyWith(color: colors.muted)),
        ),
        const SizedBox(height: Insets.xs),
      ],
    );
  }
}

/// Entries share a left margin, even when only some have photographs.
class _EarlierSighting extends ConsumerWidget {
  const new({required this.item, required this.lifer, required this.now});

  final SightingWithTaxon item;
  final bool lifer;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scientificFirst = ref.watch(settingsProvider.select((s) => s.scientificNamesFirst));
    final text = context.textStyles;
    final taxon = item.taxon;
    final sighting = item.sighting;
    final names = taxon == null
        ? null
        : NamesForDisplay.of(taxon, scientificFirst: scientificFirst);
    final date = Format.shortDate(sighting.observedLocal, precision: sighting.precision, now: now);
    final place = sighting.placeLabel;
    return PressableSurface(
      radius: Radii.box,
      onTap: () => unawaited(context.push(Routes.sighting(sighting.id))),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Insets.sm),
        child: Row(
          children: [
            TaxonThumb(photo: item.photo, group: taxon?.group ?? LifeGroup.other, size: 44),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: Insets.xs,
                    runSpacing: Insets.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        names?.primary ?? sighting.recordedName,
                        style: text.titleMedium?.copyWith(
                          fontStyle: names?.primaryItalic ?? false ? FontStyle.italic : null,
                        ),
                      ),
                      if (taxon == null)
                        const Tag('To identify')
                      else if (lifer)
                        const Tag('Lifer', good: true),
                    ],
                  ),
                  Text(
                    place == null ? date : '$date · $place',
                    style: text.bodyMedium?.copyWith(color: context.colors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Show where to start and the first milestone before there are entries.
class _StartList extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final first = Milestones.next(0);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          children: [
            const SizedBox(height: Insets.xxl),
            ExcludeSemantics(
              child: CustomPaint(
                painter: _FirstBranches(colors.path),
                child: const SizedBox(
                  width: 216,
                  height: 126,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    textDirection: TextDirection.ltr,
                    children: [
                      GroupIcon(LifeGroup.birds, size: 40),
                      GroupIcon(LifeGroup.fungi, size: 40),
                      GroupIcon(LifeGroup.plants, size: 40),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: Insets.xl),
            Semantics(
              header: true,
              child: Text(
                'Start your list',
                style: text.headlineMedium,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: Insets.sm),
            Text(
              'Log a bird, a mushroom or a plant to start your tree. '
              'Each sighting saves straight away, even offline.',
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(color: colors.ink2),
            ),
            const SizedBox(height: Insets.lg),
            Text(
              'Your first milestone is ${Format.count(first)} species.',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: colors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// The three groups above a common root. Animals and fungi share a
/// more recent ancestor with each other than with plants.
class _FirstBranches extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final left = size.width / 6;
    final centre = size.width / 2;
    final right = size.width - left;
    final fork = (left + centre) / 2;
    final line = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final branches = Path()
      ..moveTo(left, 50)
      ..cubicTo(left, 72, fork, 58, fork, 79)
      ..moveTo(centre, 50)
      ..cubicTo(centre, 72, fork, 58, fork, 79)
      ..cubicTo(fork, 98, centre, 86, centre, 106)
      ..moveTo(right, 50)
      ..cubicTo(right, 94, centre, 75, centre, 106)
      ..lineTo(centre, 120);
    canvas.drawPath(branches, line);
    final dot = Paint()..color = color;
    for (final x in [left, centre, right]) {
      canvas.drawCircle(Offset(x, 50), 3, dot);
    }
    canvas.drawCircle(Offset(centre, 120), 4, dot);
  }

  @override
  bool shouldRepaint(_FirstBranches oldDelegate) => oldDelegate.color != color;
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
