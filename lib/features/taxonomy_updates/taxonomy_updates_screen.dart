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
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/domain/taxonomy_changes.dart';
import 'package:lifer/features/species/species_providers.dart';
import 'package:lifer/features/taxonomy_updates/taxonomy_updates_providers.dart';
import 'package:material_ui/material_ui.dart';

/// What happened to the names on your list: renames and merges, applied for
/// you, and splits and retirements, which wait for your choice.
class TaxonomyUpdatesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.textStyles;
    final colors = context.colors;
    final changes = ref.watch(taxonomyChangesProvider).value ?? const <TaxonomyChangeRow>[];
    final waiting = [
      for (final c in changes)
        if (ChangeStatus.parse(c.status) == ChangeStatus.needsReview) c,
    ];
    final past = [
      for (final c in changes)
        if (ChangeStatus.parse(c.status) != ChangeStatus.needsReview) c,
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Measured(
          builder: (context, extra) => ListView(
            padding: EdgeInsets.fromLTRB(extra, Insets.xs, extra, Insets.xl),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Insets.screen),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const ScreenHeader(title: 'Taxonomy updates'),
                    const SizedBox(height: Insets.xs),
                    Text(
                      'Scientists rename, split and merge species as they learn more. Lifer '
                      'follows iNaturalist, and always keeps the name you recorded.',
                      style: text.bodyMedium?.copyWith(color: colors.ink2),
                    ),
                    const SizedBox(height: Insets.lg),
                    const Divider(),
                    const _CheckRow(),
                    const Divider(),
                    if (waiting.isNotEmpty) ...[
                      const SizedBox(height: Insets.xl),
                      const SectionHeader('Waiting for you'),
                      for (final change in waiting) ...[
                        const SizedBox(height: Insets.xs),
                        const Divider(),
                        const SizedBox(height: Insets.md),
                        _Review(key: ValueKey(change.id), change: change),
                      ],
                    ],
                    const SizedBox(height: Insets.xl),
                    const SectionHeader('Recent changes'),
                    const SizedBox(height: Insets.xs),
                    if (past.isEmpty)
                      Text(
                        'Nothing has changed on your list yet.',
                        style: text.bodyMedium?.copyWith(color: colors.ink2),
                      ),
                  ],
                ),
              ),
              if (past.isNotEmpty)
                RuledList(
                  top: true,
                  bottom: true,
                  children: [for (final change in past) _ChangeRow(change: change)],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// When the list was last checked, and a button to check now.
class _CheckRow extends ConsumerWidget {
  const new();

  Future<void> _check(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final state = await ref.read(taxonomySyncProvider.notifier).run();
    final report = state.report;
    final message = switch (report) {
      _ when state.error != null => "Couldn't reach iNaturalist. Try again later.",
      null => null,
      _ when report.applied == 0 && report.needsReview == 0 => 'Checked: nothing has changed.',
      _ => [
        if (report.applied > 0)
          '${report.applied} ${report.applied == 1 ? 'change' : 'changes'} applied',
        if (report.needsReview > 0) '${report.needsReview} waiting for you',
      ].join(', '),
    };
    if (message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.textStyles;
    final colors = context.colors;
    final sync = ref.watch(taxonomySyncProvider);
    final last = ref.watch(lastTaxonomyCheckProvider).value;
    final now = ref.watch(clockProvider)();
    final title = sync.running
        ? 'Checking your list…'
        : last == null
        ? 'Not checked yet'
        : 'Checked ${Format.relativeDay(last, now: now)}';

    final status = Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleMedium),
          Text(
            'Lifer checks your list once a week.',
            style: text.bodySmall?.copyWith(color: colors.muted),
          ),
        ],
      ),
    );
    final action = sync.running
        ? const Padding(
            padding: EdgeInsets.all(Insets.sm),
            child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
          )
        : OutlinedButton(
            onPressed: () => unawaited(_check(context, ref)),
            child: const Text('Check now'),
          );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Insets.sm),
      child: context.isAndroid
          ? Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: Insets.xs,
              runSpacing: Insets.xs,
              children: [status, action],
            )
          : Row(
              children: [
                Expanded(child: status),
                const SizedBox(width: Insets.xs),
                action,
              ],
            ),
    );
  }
}

/// A split or a retired name, with your sightings of it.
class _Review extends ConsumerStatefulWidget {
  const new({required this.change, super.key});

  final TaxonomyChangeRow change;

  @override
  ConsumerState<_Review> createState() => _ReviewState();
}

class _ReviewState extends ConsumerState<_Review> {
  /// Sighting ID → the taxon you chose for it.
  final _choices = <String, String>{};
  bool _saving = false;

  TaxonomyChangeRow get _change => widget.change;

  Future<void> _save() async {
    final refresher = ref.read(taxonomyRefresherProvider);
    final messenger = ScaffoldMessenger.of(context);
    final count = _choices.length;
    setState(() => _saving = true);
    try {
      await refresher.resolve(_change.id, Map.of(_choices));
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(count == 1 ? 'Moved 1 sighting.' : 'Moved $count sightings.')),
        );
    } on Object {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text("Couldn't save your choices. Please try again.")),
        );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
          _choices.clear();
        });
      }
    }
  }

  Future<void> _keep() async {
    final refresher = ref.read(taxonomyRefresherProvider);
    final messenger = ScaffoldMessenger.of(context);
    var message = 'Kept the old name. You can still change each sighting from its page.';
    try {
      await refresher.dismiss(_change.id);
    } on Object {
      message = "Couldn't save that. Please try again.";
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final split = ChangeKind.parse(_change.kind) == ChangeKind.split;
    final old = ref.watch(taxonProvider(_change.oldTaxonId)).value;
    final photo = ref.watch(defaultPhotoProvider(_change.oldTaxonId)).value;
    final candidateIds = decodeIdList(_change.newTaxonIds);
    final candidates = [for (final id in candidateIds) ?ref.watch(taxonProvider(id)).value];
    final sightings = ref.watch(sightingsOnTaxonProvider(_change.oldTaxonId)).value ?? const [];
    final today = ref.watch(clockProvider)();
    final name = old?.displayName ?? _change.oldTaxonId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            TaxonThumb(photo: photo, group: old?.group ?? LifeGroup.other, size: 52),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    split ? '$name has been split' : '$name is no longer used',
                    style: text.titleMedium,
                  ),
                  if (old != null)
                    Text(
                      old.scientificName,
                      style: text.scientific.copyWith(
                        color: colors.muted,
                        fontStyle: old.isItalic ? FontStyle.italic : FontStyle.normal,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: Insets.sm),
        Text(
          split
              ? 'iNaturalist now treats it as ${candidateIds.length} species. Choose which '
                    'one each of your sightings was. Any you leave keep the old name and '
                    'still count.'
              : 'iNaturalist retired this name without a replacement. Your sightings keep '
                    'it, and still count, until you identify them again from their pages.',
          style: text.bodyMedium?.copyWith(color: colors.ink2),
        ),
        if (split) ...[
          const SizedBox(height: Insets.sm),
          for (final candidate in candidates) _Candidate(taxon: candidate),
          if (sightings.length > 1) ...[
            const SizedBox(height: Insets.xs),
            Wrap(
              spacing: Insets.xs,
              children: [
                for (final candidate in candidates)
                  ActionChip(
                    label: Text('All: ${candidate.displayName}'),
                    onPressed: () => setState(() {
                      for (final s in sightings) {
                        _choices[s.id] = candidate.id;
                      }
                    }),
                  ),
              ],
            ),
          ],
        ],
        const SizedBox(height: Insets.sm),
        const Divider(),
        for (final sighting in sightings)
          if (split)
            _SightingChoice(
              sighting: sighting,
              today: today,
              candidates: candidates,
              choice: _choices[sighting.id],
              onChanged: (id) => setState(() => _choices[sighting.id] = id),
            )
          else
            _SightingLink(sighting: sighting, today: today),
        const SizedBox(height: Insets.sm),
        Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: Insets.md,
          children: [
            InlineLink(
              label: 'Keep the old name',
              onPressed: _saving ? null : () => unawaited(_keep()),
            ),
            if (split)
              FilledButton(
                onPressed: _saving || _choices.isEmpty ? null : () => unawaited(_save()),
                child: const Text('Save choices'),
              ),
          ],
        ),
      ],
    );
  }
}

/// One of the species a split produced, to compare; opens its page.
class _Candidate extends ConsumerWidget {
  const new({required this.taxon});

  final TaxonRow taxon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = ref.watch(defaultPhotoProvider(taxon.id)).value;
    return PressableSurface(
      onTap: () => unawaited(context.push(Routes.taxon(taxon.id))),
      radius: Radii.box,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Insets.xxs),
        child: Row(
          children: [
            TaxonThumb(photo: photo, group: taxon.group, size: 44),
            const SizedBox(width: Insets.sm),
            Expanded(child: TaxonNameText(taxon: taxon, maxLines: 2)),
            Icon(Icons.chevron_right, color: context.colors.muted),
          ],
        ),
      ),
    );
  }
}

/// "14 Mar 2026, Garden".
String _when(SightingRow s, DateTime today) => [
  Format.shortDate(s.observedLocal, precision: s.precision, now: today),
  ?s.placeLabel,
].join(', ');

class _SightingChoice extends StatelessWidget {
  const new({
    required this.sighting,
    required this.today,
    required this.candidates,
    required this.choice,
    required this.onChanged,
  });

  final SightingRow sighting;
  final DateTime today;
  final List<TaxonRow> candidates;
  final String? choice;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final label = _when(sighting, today);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Insets.xxs),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(label, style: text.titleSmall)),
          const SizedBox(width: Insets.xs),
          Expanded(
            flex: 3,
            child: Semantics(
              label: 'Species for your sighting on $label',
              // A menu drawn as a field: the same box as the text fields.
              child: InputDecorator(
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: Insets.sm, vertical: 2),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: choice,
                    isExpanded: true,
                    hint: Text('Choose', style: text.bodyLarge?.copyWith(color: colors.muted)),
                    style: text.bodyLarge,
                    icon: Icon(Icons.arrow_drop_down, color: colors.muted),
                    dropdownColor: colors.sheet,
                    borderRadius: BorderRadius.circular(Radii.box),
                    items: [
                      for (final c in candidates)
                        DropdownMenuItem(
                          value: c.id,
                          child: Text(
                            c.hasCommonName
                                ? '${c.displayName} (${c.scientificName})'
                                : c.scientificName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (id) {
                      if (id != null) onChanged(id);
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SightingLink extends StatelessWidget {
  const new({required this.sighting, required this.today});

  final SightingRow sighting;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    return PressableSurface(
      onTap: () => unawaited(context.push(Routes.sighting(sighting.id))),
      radius: Radii.box,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Insets.touch),
        child: Row(
          children: [
            Expanded(child: Text(_when(sighting, today), style: context.textStyles.titleSmall)),
            Icon(Icons.chevron_right, color: context.colors.muted),
          ],
        ),
      ),
    );
  }
}

/// A change already made: what happened, to how many sightings, and when.
class _ChangeRow extends ConsumerWidget {
  const new({required this.change});

  final TaxonomyChangeRow change;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kind = ChangeKind.parse(change.kind);
    final status = ChangeStatus.parse(change.status);
    final old = ref.watch(taxonProvider(change.oldTaxonId)).value;
    final ids = decodeIdList(change.newTaxonIds);
    final successor = ids.length == 1 ? ref.watch(taxonProvider(ids.single)).value : null;
    final today = ref.watch(clockProvider)();

    InlineSpan sci(TaxonRow? taxon, String fallback) => TextSpan(
      text: taxon?.scientificName ?? fallback,
      style: TextStyle(fontStyle: (taxon?.isItalic ?? true) ? FontStyle.italic : null),
    );
    final before = sci(old, change.oldTaxonId);
    final after = ids.isEmpty ? null : sci(successor, ids.first);
    final title = <InlineSpan>[
      ...switch ((kind, status)) {
        (_, ChangeStatus.dismissed) => [before, const TextSpan(text: ' kept as it was')],
        (ChangeKind.split, _) => [
          before,
          const TextSpan(text: ' split: you chose for each sighting'),
        ],
        (ChangeKind.swap, _) => [before, const TextSpan(text: ' is now '), ?after],
        (ChangeKind.merge, _) => [before, const TextSpan(text: ' merged into '), ?after],
        (ChangeKind.reclassified, _) => [before, const TextSpan(text: ' moved in the tree')],
        (ChangeKind.deactivated, _) => [before, const TextSpan(text: ' is no longer used')],
      },
    ];
    final affected = change.sightingsAffected;
    final detail = [
      if (kind == ChangeKind.reclassified)
        'Your counts by group may shift'
      else
        '$affected ${affected == 1 ? 'sighting' : 'sightings'}',
      Format.shortDate(DateTime.fromMillisecondsSinceEpoch(change.detectedAt), now: today),
    ].join(', ');
    final target = successor ?? old;

    return ListTile(
      title: Text.rich(TextSpan(children: title)),
      subtitle: Text(detail),
      onTap: target == null ? null : () => unawaited(context.push(Routes.taxon(target.id))),
    );
  }
}
