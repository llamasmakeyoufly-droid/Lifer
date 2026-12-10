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
import 'package:lifer/app/widgets/photos.dart';
import 'package:lifer/app/widgets/taxon_widgets.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/features/add_sighting/find_species_screen.dart';
import 'package:lifer/features/life_list/life_list_providers.dart';
import 'package:lifer/features/sighting/sighting_status.dart';
import 'package:lifer/features/sighting/sighting_story.dart';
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
                      icon: Icons.error_outline,
                      title: "Can't open this sighting",
                      message: '$error',
                    ),
                    _ when item == null => const MessageView(
                      icon: Icons.search_off,
                      title: "This sighting isn't on this phone",
                    ),
                    _ => MessageView(
                      icon: Icons.delete_outline,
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
    final group = taxon?.group ?? LifeGroup.other;
    final ordinal = ref.watch(sightingOrdinalsProvider).value?[sighting.id];
    final lifer = ordinal == 1;
    final place = taxon == null ? null : ref.watch(listPlaceProvider(taxon.id));
    final newGroup = lifer ? ref.watch(newGroupProvider(sighting.id)).value : null;
    final reason = notCountedReason(
      taxon: taxon,
      isWild: sighting.isWild,
      evidence: sighting.evidenceKind,
      rules: ref.watch(countingRulesProvider),
    );
    final logged = DateTime.fromMillisecondsSinceEpoch(sighting.createdAt);
    final photo = item.photo;
    void edit() => unawaited(context.push(Routes.editSighting(_id)));

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.only(bottom: Insets.xxl + MediaQuery.paddingOf(context).bottom),
        children: [
          _Plate(
            photo: photo,
            group: group,
            lifer: lifer,
            number: lifer ? place?.number : null,
            onEdit: edit,
            onDelete: () => unawaited(_delete(item)),
          ),
          if (photo != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Insets.screen),
              child: PhotoCredit(photo: photo),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              Insets.screen,
              photo == null ? Insets.lg : Insets.xxs,
              Insets.screen,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Names(item: item),
                const SizedBox(height: Insets.md),
                Text(
                  sightingStory(sighting, group: group, now: ref.watch(clockProvider)()),
                  style: text.titleLarge?.copyWith(
                    fontWeight: FontWeight.w400,
                    height: 28 / 19,
                    color: colors.ink2,
                  ),
                ),
                if (newGroup != null) ...[
                  const SizedBox(height: Insets.sm),
                  StatusNote(_firstOf(newGroup), lifer: true),
                ] else if (ordinal case final n? when n > 1) ...[
                  const SizedBox(height: Insets.sm),
                  Text(
                    [
                      'Your ${Format.ordinal(n)} sighting of this species.',
                      if (place != null) 'The first was on ${Format.date(place.entry.firstSeen)}.',
                    ].join(' '),
                    style: text.bodyLarge?.copyWith(color: colors.ink2),
                  ),
                ] else if (reason != null && ordinal == null) ...[
                  const SizedBox(height: Insets.sm),
                  StatusNote(reason, lifer: false),
                ],
                if (taxon == null) ...[
                  const SizedBox(height: Insets.md),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton(
                      onPressed: () => unawaited(_identify(sighting)),
                      child: const Text('Identify'),
                    ),
                  ),
                ],
                const SizedBox(height: Insets.lg),
                if (sighting.notes case final notes?)
                  _Note(notes)
                else
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: InlineLink(
                      label: 'Add a note',
                      icon: const Icon(Icons.edit_note),
                      onPressed: edit,
                    ),
                  ),
                const SizedBox(height: Insets.lg),
                const Divider(),
                _Details(sighting: sighting, taxon: taxon),
                const SizedBox(height: Insets.md),
                Text(
                  'Logged on ${Format.date(logged)}',
                  style: text.bodySmall?.copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// "A new family on your list: Thrushes (Turdidae)."
  static String _firstOf(TaxonRow group) {
    final name = group.hasCommonName
        ? '${group.displayName} (${group.scientificName})'
        : group.scientificName;
    return 'A new ${rankLabel(group.rank).toLowerCase()} on your list: $name.';
  }
}

/// The photo across the top, with the way back, edit and delete over it.
/// A lifer wears a label with its number on your list.
class _Plate extends StatelessWidget {
  const new({
    required this.photo,
    required this.group,
    required this.lifer,
    required this.number,
    required this.onEdit,
    required this.onDelete,
  });

  final TaxonPhotoRow? photo;
  final LifeGroup group;
  final bool lifer;
  final int? number;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    // Without a photo there's only the glyph to show, so less room for it.
    final height = (photo == null ? 180 : 300) + topInset * 0.5;
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          LargePhoto(photo: photo, group: group, glyphSize: photo == null ? 56 : 72),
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
            child: Row(
              children: [
                HeaderIconButton(
                  icon: Icons.edit_outlined,
                  label: 'Edit sighting',
                  overPhoto: true,
                  onPressed: onEdit,
                ),
                HeaderIconButton(
                  icon: Icons.delete_outline,
                  label: 'Delete sighting',
                  overPhoto: true,
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
          if (lifer)
            PositionedDirectional(
              start: Insets.screen,
              bottom: Insets.md,
              child: LiferLabel(number: number),
            ),
        ],
      ),
    );
  }
}

/// The species as the page's title, which opens its page; or, for a
/// sighting you have not named yet, the name you gave it.
class _Names extends StatelessWidget {
  const new({required this.item});

  final SightingWithTaxon item;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final taxon = item.taxon;
    if (taxon == null) {
      return Wrap(
        spacing: Insets.xs,
        runSpacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Semantics(
            header: true,
            child: Text(item.sighting.recordedName, style: text.headlineLarge),
          ),
          const Tag('To identify'),
        ],
      );
    }
    return PressableSurface(
      radius: Radii.box,
      onTap: () => unawaited(context.push(Routes.taxon(taxon.id))),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: TaxonNameText(
                taxon: taxon,
                showRank: !taxon.isSpeciesOrBelow,
                maxLines: 3,
                primaryStyle: text.headlineLarge,
              ),
            ),
          ),
          const SizedBox(width: Insets.xs),
          Icon(Icons.chevron_right, color: context.colors.muted),
        ],
      ),
    );
  }
}

/// Your note, set like a line copied from a notebook.
class _Note extends StatelessWidget {
  const new(this.notes);

  final String notes;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: 'Notes: $notes',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(start: BorderSide(color: colors.rule2, width: 2)),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: Insets.md, top: 2, bottom: 2),
          child: Text(
            notes,
            style: context.textStyles.titleMedium?.copyWith(
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w400,
              height: 26 / 17,
              color: colors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// The record behind the story: the exact time, the place to the metre and
/// the name you first gave it, as label and value between rules.
class _Details extends StatelessWidget {
  const new({required this.sighting, required this.taxon});

  final SightingRow sighting;
  final TaxonRow? taxon;

  @override
  Widget build(BuildContext context) {
    final s = sighting;
    final (latitude, longitude, accuracy) = (s.latitude, s.longitude, s.accuracyM);
    final position = latitude != null && longitude != null
        ? [
            Format.coordinates(latitude, longitude),
            if (accuracy != null) 'Accurate to ${accuracy.round()} m',
          ].join('\n')
        : null;
    final rows = [
      _Detail(label: 'When', value: Format.longDate(s.observedLocal, s.precision)),
      _Detail(
        label: 'Where',
        value: s.placeLabel ?? (position == null ? 'Not recorded' : 'Location saved'),
        note: position,
        action: latitude != null && longitude != null
            ? InlineLink(
                label: 'Show on map',
                onPressed: () => unawaited(openLink(context, _mapUrl(latitude, longitude))),
              )
            : null,
      ),
      if (_recordedAs(s, taxon) case final name?)
        _Detail(
          label: 'Recorded as',
          value: name,
          note: 'The name has changed since you logged this.',
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in rows) ...[row, const Divider()],
      ],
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
  const new({required this.label, required this.value, this.note, this.action});

  /// Wide enough for "Wild or captive" on one line at the default size.
  static const double _labelWidth = 116;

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
      padding: EdgeInsets.only(top: Insets.sm, bottom: action == null ? Insets.sm : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                SizedBox(
                  width: _labelWidth,
                  child: Text(label, style: text.bodyMedium?.copyWith(color: colors.muted)),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(value, style: text.bodyLarge),
                      if (note case final note?) ...[
                        const SizedBox(height: 2),
                        Text(note, style: text.bodySmall?.copyWith(color: colors.muted)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (action case final action?)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: _labelWidth),
              child: action,
            ),
        ],
      ),
    );
  }
}
