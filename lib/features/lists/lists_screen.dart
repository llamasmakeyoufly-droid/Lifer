import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifer/app/format.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/map.dart';
import 'package:lifer/app/widgets/taxon_widgets.dart';
import 'package:lifer/data/repositories/checklist_repository.dart';
import 'package:lifer/features/lists/checklist_text.dart';
import 'package:lifer/features/lists/lists_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The Lists tab: your checklists, each holding the species recorded in a
/// place for one group, with how many of them you have seen there.
class ListsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.textStyles;
    final colors = context.colors;
    final summaries = ref.watch(checklistSummariesProvider);
    final downloads = ref.watch(checklistDownloadsProvider);
    final lists = summaries.value ?? const <ChecklistSummary>[];
    return Scaffold(
      body: CoverPage(
        band: TitleBand(
          title: 'Lists',
          swift: true,
          below: [
            Text(
              'Everything recorded in a place, ready to tick off as you see it.',
              style: text.bodyMedium?.copyWith(color: colors.ink2),
            ),
          ],
        ),
        slivers: [
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(Insets.screen, Insets.xxs, Insets.screen, Insets.md),
            sliver: SliverToBoxAdapter(child: _NewChecklistButton()),
          ),
          if (summaries.hasValue && lists.isEmpty)
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(Insets.screen, Insets.xs, Insets.screen, Insets.xl),
              sliver: SliverToBoxAdapter(child: _Introduction()),
            )
          else ...[
            SliverList.separated(
              itemCount: lists.length,
              itemBuilder: (context, i) =>
                  _ChecklistTile(summary: lists[i], download: downloads[lists[i].checklist.id]),
              separatorBuilder: (context, i) =>
                  const Divider(indent: Insets.screen, endIndent: Insets.screen),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: Insets.xl)),
          ],
        ],
      ),
    );
  }
}

/// Opens the new checklist flow: the same tonal row as Home's first prompt.
class _NewChecklistButton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return PressableSurface(
      radius: Radii.sheet,
      color: colors.linkSoft,
      onTap: () => unawaited(context.push(Routes.newChecklist)),
      child: Padding(
        padding: const EdgeInsets.all(Insets.md),
        child: Row(
          children: [
            Icon(Icons.add, color: colors.link),
            const SizedBox(width: Insets.sm),
            Expanded(child: Text('New checklist', style: context.textStyles.titleMedium)),
            Icon(Icons.arrow_forward, size: 20, color: colors.link),
          ],
        ),
      ),
    );
  }
}

/// What a checklist is, before you have one.
class _Introduction extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    Widget step(IconData icon, String words) => Padding(
      padding: const EdgeInsets.only(bottom: Insets.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: colors.path),
          const SizedBox(width: Insets.sm),
          Expanded(
            child: Text(words, style: text.bodyMedium?.copyWith(color: colors.ink2)),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const GroupLabel('How checklists work'),
        const SizedBox(height: Insets.sm),
        step(
          Icons.place_outlined,
          'Choose a place, such as your county, and a group, such as dragonflies.',
        ),
        step(
          Icons.download_outlined,
          'Lifer downloads every species with research-grade records on iNaturalist there, '
          'with photos, how often each is recorded and what is in season.',
        ),
        step(
          Icons.check_box_outlined,
          'Tick off what you see. Each tick logs a sighting, so it joins your life list.',
        ),
      ],
    );
  }
}

/// One checklist: its commonest species' photo, name and place, and how
/// much of it you have seen, or how its download is going.
class _ChecklistTile extends StatelessWidget {
  const new({required this.summary, required this.download});

  final ChecklistSummary summary;
  final ChecklistDownload? download;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final checklist = summary.checklist;
    final muted = text.bodyMedium?.copyWith(color: colors.muted);
    final download = this.download;
    final List<Widget> status;
    if (download != null && download.running) {
      status = [
        Text(ChecklistText.progress(download.progress), style: muted),
        const SizedBox(height: Insets.xs),
        LinearProgressIndicator(
          value: download.progress?.fraction,
          minHeight: 4,
          borderRadius: BorderRadius.circular(2),
        ),
      ];
    } else if (!summary.isBuilt) {
      status = [
        Text(
          download?.error != null
              ? "Couldn't download. Open it to try again."
              : 'Not downloaded yet',
          style: muted,
        ),
      ];
    } else if (summary.total == 0) {
      status = [Text('No species recorded here yet', style: muted)];
    } else {
      final elsewhere = summary.onLifeList > summary.seenHere
          ? ' · ${Format.count(summary.onLifeList)} on your life list'
          : '';
      status = [
        Text('${ChecklistText.seenHere(summary.seenHere, summary.total)}$elsewhere', style: muted),
        const SizedBox(height: Insets.xs),
        SeenBar(seen: summary.seenHere, total: summary.total),
      ];
    }
    return PressableSurface(
      onTap: () => unawaited(context.push(Routes.checklist(checklist.id))),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Insets.screen, vertical: Insets.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TaxonThumb(photo: summary.cover, group: ChecklistText.lifeGroup(checklist), size: 52),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    checklist.name,
                    style: text.titleMedium,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    checklist.placeLabel,
                    style: text.bodySmall?.copyWith(color: colors.muted),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: Insets.xxs),
                  ...status,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// How much of a checklist you have seen, in footpath green: ground you
/// have walked. The words beside it say the same for screen readers.
class SeenBar extends StatelessWidget {
  const new({required this.seen, required this.total, super.key});

  final int seen;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: LinearProgressIndicator(
        value: total == 0 ? 0 : seen / total,
        minHeight: 4,
        borderRadius: BorderRadius.circular(2),
        color: colors.path,
        backgroundColor: colors.rule,
      ),
    );
  }
}
