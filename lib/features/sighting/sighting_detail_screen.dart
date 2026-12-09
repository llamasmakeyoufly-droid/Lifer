import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifer/app/format.dart';
import 'package:lifer/app/links.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/taxon_widgets.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/features/add_sighting/find_species_screen.dart';
import 'package:lifer/features/life_list/life_list_providers.dart';
import 'package:lifer/features/sighting/sighting_status.dart';
import 'package:lifer/features/species/species_providers.dart';
import 'package:material_ui/material_ui.dart';

/// One sighting, deleted or not, with its taxon and that taxon's photo.
final StreamProviderFamily<SightingWithTaxon?, String> sightingProvider = StreamProvider.autoDispose
    .family<SightingWithTaxon?, String>(
      (ref, id) => ref.watch(sightingRepositoryProvider).watch(id),
    );

/// One sighting in full, to check, edit or delete. A delete can be undone
/// from the message that follows it.
class SightingDetailScreen extends ConsumerStatefulWidget {
  const new({required this.sightingId, super.key});

  final String sightingId;

  @override
  ConsumerState<SightingDetailScreen> createState() => _SightingDetailScreenState();
}

class _SightingDetailScreenState extends ConsumerState<SightingDetailScreen> {
  /// Set once you delete, so the page keeps showing the sighting while it
  /// closes rather than changing to "deleted" on its way out.
  bool _closing = false;
  Widget? _page;

  String get _id => widget.sightingId;

  Future<void> _delete(SightingWithTaxon item) async {
    final sightings = ref.read(sightingRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final name = item.taxon?.displayName ?? item.sighting.recordedName;
    _closing = true;
    try {
      await sightings.delete(_id);
    } on Object catch (error) {
      if (mounted) setState(() => _closing = false);
      messenger.showSnackBar(SnackBar(content: Text("Couldn't delete the sighting: $error")));
      return;
    }
    if (mounted) {
      if (router.canPop()) {
        router.pop();
      } else {
        router.go(Routes.home);
      }
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted your sighting of $name'),
          action: SnackBarAction(label: 'Undo', onPressed: () => unawaited(sightings.restore(_id))),
        ),
      );
  }

  /// Names an unidentified sighting: a species from search, or a better
  /// placeholder name.
  Future<void> _identify(SightingRow sighting) async {
    final pick = await context.push<SpeciesPick>(Routes.pick);
    if (pick == null || !mounted) return;
    final sightings = ref.read(sightingRepositoryProvider);
    final taxa = ref.read(taxonRepositoryProvider);
    final lifeList = ref.read(lifeListRepositoryProvider);
    final rules = ref.read(countingRulesProvider);
    final names = ref.read(namePreferencesProvider);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final taxonId = pick.taxonId;
      if (taxonId == null) {
        await sightings.reidentify(_id, taxonId: null, recordedName: pick.unidentifiedName!);
        return;
      }
      final taxon = await taxa.taxon(taxonId);
      if (taxon == null) return;
      final check = await lifeList.check(taxonId, rules);
      await sightings.reidentify(
        _id,
        taxonId: taxonId,
        recordedName: taxon.scientificName,
        recordedCommonName: taxon.commonName,
        recordedRank: taxon.rank,
      );
      // Photos and the full classification when online; never blocks.
      unawaited(taxa.refreshDetails(taxonId, names: names).catchError((Object _) {}));
      final counts =
          notCountedReason(
            taxon: taxon,
            isWild: sighting.isWild,
            evidence: sighting.evidenceKind,
            rules: rules,
          ) ==
          null;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            check.isLifer && counts
                ? 'Lifer! ${taxon.displayName} is species number ${check.number}.'
                : 'Identified as ${taxon.displayName}',
          ),
        ),
      );
    } on Object catch (error) {
      messenger.showSnackBar(SnackBar(content: Text("Couldn't save the identification: $error")));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_closing && _page != null) return _page!;
    final async = ref.watch(sightingProvider(_id));
    final item = async.value;
    return _page = switch (item) {
      SightingWithTaxon(:final sighting) when sighting.deletedAt == null => _buildSighting(item),
      _ => Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(Insets.screen, Insets.xs, Insets.screen, 0),
                child: ScreenHeader(title: 'Sighting'),
              ),
              Expanded(
                child: Center(
                  child: switch (async) {
                    AsyncValue(hasValue: false, hasError: false) =>
                      const CircularProgressIndicator(),
                    AsyncError(:final error) => MessageView(
                      icon: Icons.error_outline_rounded,
                      title: "Can't open this sighting",
                      message: '$error',
                    ),
                    _ when item == null => const MessageView(
                      icon: Icons.search_off_rounded,
                      title: "This sighting isn't on this phone",
                    ),
                    _ => MessageView(
                      icon: Icons.delete_outline_rounded,
                      title: 'This sighting was deleted',
                      actionLabel: 'Restore it',
                      onAction: () => unawaited(ref.read(sightingRepositoryProvider).restore(_id)),
                    ),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    };
  }

  Widget _buildSighting(SightingWithTaxon item) {
    final text = context.textStyles;
    final colors = context.colors;
    final sighting = item.sighting;
    final taxon = item.taxon;
    final ordinal = ref.watch(sightingOrdinalsProvider).value?[sighting.id];
    final reason = notCountedReason(
      taxon: taxon,
      isWild: sighting.isWild,
      evidence: sighting.evidenceKind,
      rules: ref.watch(countingRulesProvider),
    );
    final number = taxon != null && ordinal == 1 ? _speciesNumber(taxon) : null;
    final status = switch (ordinal) {
      1 => (
        message: number == null
            ? 'Lifer: your first sighting of this species'
            : 'Lifer: species #$number on your list',
        lifer: true,
      ),
      final n? => (message: 'Your ${Format.ordinal(n)} sighting of this species', lifer: false),
      null => reason == null ? null : (message: reason, lifer: false),
    };
    final logged = DateTime.fromMillisecondsSinceEpoch(sighting.createdAt);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.xs, Insets.screen, Insets.xl),
          children: [
            ScreenHeader(
              title: 'Sighting',
              actions: [
                CircleIconButton(
                  icon: Icons.delete_outline_rounded,
                  label: 'Delete sighting',
                  onPressed: () => unawaited(_delete(item)),
                ),
              ],
            ),
            const SizedBox(height: Insets.sm),
            _TaxonCard(
              item: item,
              status: status,
              onIdentify: () => unawaited(_identify(sighting)),
            ),
            const SizedBox(height: Insets.sm),
            _Details(sighting: sighting, taxon: taxon),
            const SizedBox(height: Insets.md),
            Text(
              'Logged on ${Format.date(logged)}',
              style: text.labelSmall?.copyWith(color: colors.ink3),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: FilledButton.icon(
          onPressed: () => unawaited(context.push(Routes.editSighting(_id))),
          icon: const Icon(Icons.edit_rounded, size: 20),
          label: const Text('Edit sighting'),
        ),
      ),
    );
  }

  /// Where the sighting's species sits on your list, by when you first saw
  /// it: 1 is your first species.
  int? _speciesNumber(TaxonRow taxon) {
    final entries = ref.watch(lifeListProvider).value;
    final ancestors = ref.watch(taxonAncestorsProvider(taxon.id)).value;
    if (entries == null || ancestors == null) return null;
    final lineage = {taxon.id, for (final a in ancestors) a.id};
    final index = entries.indexWhere((e) => lineage.contains(e.species.id));
    // Newest lifer first.
    return index < 0 ? null : entries.length - index;
  }
}

class _TaxonCard extends StatelessWidget {
  const new({required this.item, required this.status, required this.onIdentify});

  final SightingWithTaxon item;

  /// The note under the species, and whether it marks a lifer.
  final ({String message, bool lifer})? status;
  final VoidCallback onIdentify;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final taxon = item.taxon;
    final titleStyle = text.titleMedium?.copyWith(fontSize: 17, height: 22 / 17);
    final thumb = TaxonThumb(photo: item.photo, group: taxon?.group ?? LifeGroup.other, size: 60);
    final status = this.status;

    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (taxon == null)
            Padding(
              padding: const EdgeInsets.all(Insets.sm),
              child: Row(
                children: [
                  thumb,
                  const SizedBox(width: Insets.sm),
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(item.sighting.recordedName, style: titleStyle),
                        const LiferBadge('TO IDENTIFY'),
                      ],
                    ),
                  ),
                  TextButton(onPressed: onIdentify, child: const Text('Identify')),
                ],
              ),
            )
          else
            PressableSurface(
              onTap: () => unawaited(context.push(Routes.taxon(taxon.id))),
              child: Padding(
                padding: const EdgeInsets.all(Insets.sm),
                child: Row(
                  children: [
                    thumb,
                    const SizedBox(width: Insets.sm),
                    Expanded(
                      child: TaxonNameText(
                        taxon: taxon,
                        showRank: !taxon.isSpeciesOrBelow,
                        maxLines: 2,
                        primaryStyle: titleStyle,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: colors.ink3),
                  ],
                ),
              ),
            ),
          if (status case (:final message, :final lifer))
            Padding(
              padding: const EdgeInsets.fromLTRB(Insets.sm, 0, Insets.sm, Insets.sm),
              child: StatusNote(message, lifer: lifer),
            ),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const new({required this.sighting, required this.taxon});

  final SightingRow sighting;
  final TaxonRow? taxon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final s = sighting;
    final (latitude, longitude, accuracy) = (s.latitude, s.longitude, s.accuracyM);
    final position = latitude != null && longitude != null
        ? [
            Format.coordinates(latitude, longitude),
            if (accuracy != null) 'Accurate to ${accuracy.round()} m',
          ].join('\n')
        : null;
    final count = s.individualCount;
    final rows = [
      _Detail(
        icon: Icons.event_rounded,
        label: 'When',
        value: Format.longDate(s.observedLocal, s.precision),
      ),
      _Detail(
        icon: Icons.place_outlined,
        label: 'Where',
        value: s.placeLabel ?? (position == null ? 'Not recorded' : 'Location saved'),
        note: position,
        action: latitude != null && longitude != null
            ? TextButton(
                onPressed: () => unawaited(openLink(context, _mapUrl(latitude, longitude))),
                child: const Text('Show on map'),
              )
            : null,
      ),
      _Detail(
        icon: Icons.tag_rounded,
        label: 'How many',
        value: count == null ? 'Not recorded' : Format.count(count),
      ),
      _Detail(
        icon: s.evidenceKind == Evidence.heard ? Icons.hearing_rounded : Icons.visibility_outlined,
        label: 'Recorded by',
        value: evidenceLabel(s.evidenceKind),
      ),
      _Detail(
        icon: Icons.park_outlined,
        label: 'Wild or captive',
        value: s.isWild ? 'Wild' : 'Captive or cultivated',
      ),
      if (s.notes case final notes?)
        _Detail(icon: Icons.notes_rounded, label: 'Notes', value: notes),
      if (_recordedAs(s, taxon) case final name?)
        _Detail(
          icon: Icons.history_rounded,
          label: 'Recorded as',
          value: name,
          note: 'The name has changed since you logged this.',
        ),
    ];

    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: colors.divider),
            row,
          ],
        ],
      ),
    );
  }

  /// The name you recorded, when the taxon goes by another name now.
  static String? _recordedAs(SightingRow s, TaxonRow? taxon) =>
      taxon == null || s.recordedName == taxon.scientificName ? null : s.recordedName;

  static String _mapUrl(double latitude, double longitude) {
    final (lat, lon) = (latitude.toStringAsFixed(5), longitude.toStringAsFixed(5));
    return 'https://www.openstreetmap.org/?mlat=$lat&mlon=$lon#map=16/$lat/$lon';
  }
}

class _Detail extends StatelessWidget {
  const new({required this.icon, required this.label, required this.value, this.note, this.action});

  final IconData icon;
  final String label;
  final String value;

  /// A smaller line under the value.
  final String? note;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Insets.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 20, color: colors.ink3),
          ),
          const SizedBox(width: Insets.sm),
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: text.labelMedium?.copyWith(color: colors.ink3)),
                  const SizedBox(height: 2),
                  Text(value, style: text.bodyLarge),
                  if (note case final note?) ...[
                    const SizedBox(height: 2),
                    Text(note, style: text.bodySmall?.copyWith(color: colors.ink2)),
                  ],
                ],
              ),
            ),
          ),
          if (action case final action?) ...[const SizedBox(width: Insets.xs), action],
        ],
      ),
    );
  }
}
