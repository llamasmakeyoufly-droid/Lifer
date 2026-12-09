import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:lifer/app/format.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/taxon_widgets.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/life_list_repository.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/domain/settings.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/features/add_sighting/find_species_screen.dart';
import 'package:lifer/features/life_list/life_list_providers.dart';
import 'package:lifer/features/species/species_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Whether a sighting of a taxon would be new for you, before you save it.
final FutureProviderFamily<LiferCheck, String> liferCheckProvider = FutureProvider.autoDispose
    .family<LiferCheck, String>((ref, taxonId) {
      // Check again whenever your list changes.
      ref.watch(lifeListProvider);
      return ref.watch(lifeListRepositoryProvider).check(taxonId, ref.watch(countingRulesProvider));
    });

/// Place labels you have used before, most recent first.
final StreamProvider<List<String>> placeLabelsProvider = StreamProvider.autoDispose<List<String>>(
  (ref) => ref.watch(sightingRepositoryProvider).watchPlaceLabels(),
);

/// Log a new sighting, or edit one ([sightingId]). Saves on the phone at
/// once; nothing here needs the network.
class LogSightingScreen extends ConsumerStatefulWidget {
  const new({super.key, this.taxonId, this.unidentifiedName, this.sightingId});

  final String? taxonId;
  final String? unidentifiedName;
  final String? sightingId;

  @override
  ConsumerState<LogSightingScreen> createState() => _LogSightingScreenState();
}

class _LogSightingScreenState extends ConsumerState<LogSightingScreen> {
  final _place = TextEditingController();
  final _notes = TextEditingController();
  String? _taxonId;
  String? _unidentifiedName;
  late DateTime _observedAt;
  DatePrecision _precision = DatePrecision.minute;
  ({double latitude, double longitude, double? accuracy})? _location;
  bool _locating = false;
  int? _count = 1;
  Evidence _evidence = Evidence.seen;
  bool _isWild = true;
  bool _loaded = false;
  bool _saving = false;

  bool get _editing => widget.sightingId != null;

  DateTime _now() => ref.read(clockProvider)();

  @override
  void initState() {
    super.initState();
    _taxonId = widget.taxonId;
    _unidentifiedName = widget.unidentifiedName;
    _observedAt = _now();
    if (_editing) {
      unawaited(_loadExisting());
    } else {
      _loaded = true;
    }
  }

  Future<void> _loadExisting() async {
    final row = await ref.read(sightingRepositoryProvider).sighting(widget.sightingId!);
    if (!mounted || row == null) return;
    setState(() {
      _taxonId ??= row.taxonId;
      if (_taxonId == null) _unidentifiedName = row.recordedName;
      final local = row.observedLocal;
      _observedAt = DateTime(local.year, local.month, local.day, local.hour, local.minute);
      _precision = row.precision;
      if (row.hasLocation) {
        _location = (latitude: row.latitude!, longitude: row.longitude!, accuracy: row.accuracyM);
      }
      _place.text = row.placeLabel ?? '';
      _notes.text = row.notes ?? '';
      _count = row.individualCount;
      _evidence = row.evidenceKind;
      _isWild = row.isWild;
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _place.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _changeSpecies() async {
    final pick = await context.push<SpeciesPick>(Routes.pick);
    if (pick == null || !mounted) return;
    setState(() {
      _taxonId = pick.taxonId;
      _unidentifiedName = pick.unidentifiedName;
    });
  }

  Future<void> _pickDate() async {
    final now = _now();
    final date = await showDatePicker(
      context: context,
      initialDate: _observedAt.isAfter(now) ? now : _observedAt,
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'When did you see it?',
    );
    if (date == null || !mounted) return;
    setState(() {
      _observedAt = DateTime(date.year, date.month, date.day, _observedAt.hour, _observedAt.minute);
      if (_precision == DatePrecision.month || _precision == DatePrecision.year) {
        _precision = DatePrecision.day;
      }
    });
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_observedAt),
      helpText: 'What time?',
    );
    if (time == null || !mounted) return;
    setState(() {
      _observedAt = DateTime(
        _observedAt.year,
        _observedAt.month,
        _observedAt.day,
        time.hour,
        time.minute,
      );
      _precision = DatePrecision.minute;
    });
  }

  Future<void> _useLocation() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const _LocationUnavailable('Location services are turned off.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw const _LocationUnavailable('Lifer has no permission to use your location.');
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      if (!mounted) return;
      setState(() {
        _location = (
          latitude: position.latitude,
          longitude: position.longitude,
          accuracy: position.accuracy,
        );
      });
    } on _LocationUnavailable catch (problem) {
      messenger.showSnackBar(
        SnackBar(content: Text('${problem.message} You can type a place instead.')),
      );
    } on Object {
      messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't find your location. You can type a place instead.")),
      );
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _save(TaxonRow? taxon, LiferCheck? check) async {
    final recordedName = taxon?.scientificName ?? _unidentifiedName;
    if (recordedName == null || _saving) return;
    setState(() => _saving = true);
    final draft = SightingDraft(
      taxonId: _taxonId,
      recordedName: recordedName,
      recordedCommonName: taxon?.commonName,
      recordedRank: taxon?.rank,
      observedAt: _observedAt,
      datePrecision: _precision,
      latitude: _location?.latitude,
      longitude: _location?.longitude,
      accuracyM: _location?.accuracy,
      placeLabel: _place.text,
      individualCount: _count,
      evidence: _evidence,
      isWild: _isWild,
      notes: _notes.text,
    );
    final sightings = ref.read(sightingRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final String id;
    try {
      if (_editing) {
        await sightings.update(widget.sightingId!, draft);
        router.pop();
        messenger.showSnackBar(const SnackBar(content: Text('Changes saved')));
        return;
      }
      id = await sightings.add(draft);
    } on Object catch (error) {
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text("Couldn't save the sighting: $error")));
      return;
    }
    // Fill in photos and the full classification when online; never blocks.
    if (_taxonId case final taxonId?) {
      unawaited(
        ref
            .read(taxonRepositoryProvider)
            .refreshDetails(taxonId, names: ref.read(namePreferencesProvider))
            .catchError((Object _) {}),
      );
    }
    router.go(Routes.home);
    final name = taxon?.displayName ?? recordedName;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          check != null && check.isLifer && _counts(ref.read(countingRulesProvider))
              ? 'Lifer! $name is species number ${check.number}.'
              : 'Saved $name',
        ),
        action: SnackBarAction(label: 'Undo', onPressed: () => unawaited(sightings.delete(id))),
      ),
    );
  }

  /// Whether this sighting counts under your rules.
  bool _counts(CountingRules rules) =>
      (_isWild || rules.countCaptive) && (_evidence != Evidence.heard || rules.countHeardOnly);

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final taxonId = _taxonId;
    final taxon = taxonId == null ? null : ref.watch(taxonProvider(taxonId)).value;
    final photo = taxonId == null ? null : ref.watch(defaultPhotoProvider(taxonId)).value;
    final check = taxonId == null || _editing ? null : ref.watch(liferCheckProvider(taxonId)).value;
    final rules = ref.watch(countingRulesProvider);
    final places = ref.watch(placeLabelsProvider).value ?? const [];

    if (!_loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.xs, Insets.screen, Insets.xl),
          children: [
            ScreenHeader(title: _editing ? 'Edit sighting' : 'New sighting'),
            const SizedBox(height: Insets.sm),
            _SpeciesCard(
              taxon: taxon,
              photo: photo,
              unidentifiedName: _unidentifiedName,
              onChange: _changeSpecies,
              status: _statusFor(taxon, check, rules),
            ),
            const SizedBox(height: Insets.sm),
            SurfaceCard(
              padding: const EdgeInsets.fromLTRB(Insets.md, 14, Insets.md, Insets.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _FieldLabel('When'),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: _PickerButton(
                          icon: Icons.calendar_today_rounded,
                          label: _dateLabel(),
                          semanticLabel:
                              'Date: ${Format.longDate(_observedAt, DatePrecision.day)}. Change date',
                          onPressed: _pickDate,
                        ),
                      ),
                      const SizedBox(width: Insets.xs),
                      Expanded(
                        flex: 2,
                        child: _PickerButton(
                          icon: Icons.schedule_rounded,
                          label: _precision == DatePrecision.minute
                              ? Format.time(_observedAt)
                              : 'Any time',
                          semanticLabel: _precision == DatePrecision.minute
                              ? 'Time: ${Format.time(_observedAt)}. Change time'
                              : 'No time set. Add a time',
                          onPressed: _pickTime,
                        ),
                      ),
                    ],
                  ),
                  if (_precision == DatePrecision.minute)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () => setState(() => _precision = DatePrecision.day),
                        child: const Text("I don't know the time"),
                      ),
                    ),
                  const SizedBox(height: Insets.sm),
                  const _FieldLabel('Where'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _place,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(hintText: 'A place name, such as Garden'),
                  ),
                  if (places.isNotEmpty) ...[
                    const SizedBox(height: Insets.xs),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final place in places)
                          ActionChip(
                            label: Text(place),
                            onPressed: () => setState(() => _place.text = place),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: Insets.xs),
                  if (_location case final location?)
                    _LocationRow(
                      accuracy: location.accuracy,
                      onRemove: () => setState(() => _location = null),
                    )
                  else
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _locating ? null : _useLocation,
                        icon: _locating
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.my_location_rounded, size: 20),
                        label: Text(_locating ? 'Finding you…' : 'Use my location'),
                      ),
                    ),
                  const SizedBox(height: Insets.sm),
                  _CountStepper(
                    count: _count,
                    onChanged: (count) => setState(() => _count = count),
                  ),
                  const SizedBox(height: Insets.sm),
                  const _FieldLabel('Recorded by'),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final evidence in Evidence.values)
                        ChoiceChip(
                          label: Text(_evidenceLabel(evidence)),
                          selected: _evidence == evidence,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _evidence = evidence),
                          materialTapTargetSize: MaterialTapTargetSize.padded,
                        ),
                    ],
                  ),
                  const SizedBox(height: Insets.xs),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _isWild,
                    onChanged: (value) => setState(() => _isWild = value),
                    title: const Text('Wild'),
                    subtitle: const Text(
                      'Turn off for pets, zoo animals and planted or cultivated plants.',
                    ),
                  ),
                  const SizedBox(height: Insets.xs),
                  const _FieldLabel('Notes'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _notes,
                    minLines: 2,
                    maxLines: 6,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Behaviour, habitat, who you were with…',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Insets.md),
            Text(
              "Saved on this phone first. Names and photos refresh when you're online.",
              style: text.labelSmall?.copyWith(color: colors.ink3),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      // Always in reach: most sightings need nothing but the species.
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.line)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.sm, Insets.screen, Insets.sm),
            child: FilledButton(
              onPressed: _saving || (taxon == null && _unidentifiedName == null)
                  ? null
                  : () => _save(taxon, check),
              child: Text(_editing ? 'Save changes' : 'Save sighting'),
            ),
          ),
        ),
      ),
    );
  }

  String _dateLabel() {
    final day = Format.shortDate(_observedAt, precision: _precision, now: _now());
    return day == 'Today' || day == 'Yesterday' ? day : Format.date(_observedAt);
  }

  /// The line under the species: lifer, or why it will not count.
  _Status? _statusFor(TaxonRow? taxon, LiferCheck? check, CountingRules rules) {
    if (taxon == null) {
      return const _Status(
        'Saved as unidentified. It joins your list once you choose a species.',
        lifer: false,
      );
    }
    if (!_isWild && !rules.countCaptive) {
      return const _Status(
        "Captive and planted sightings don't count towards your list.",
        lifer: false,
      );
    }
    if (_evidence == Evidence.heard && !rules.countHeardOnly) {
      return const _Status("Heard-only sightings don't count, as set in Settings.", lifer: false);
    }
    if (!taxon.isSpeciesOrBelow) {
      return _Status(
        'Identified to ${rankLabel(taxon.rank).toLowerCase()}. It adds a species once you choose one.',
        lifer: false,
      );
    }
    if (check != null && check.isLifer) {
      return _Status('New lifer — this will be species #${check.number}', lifer: true);
    }
    return null;
  }

  static String _evidenceLabel(Evidence evidence) => switch (evidence) {
    Evidence.seen => 'Seen',
    Evidence.heard => 'Heard only',
    Evidence.sign => 'Signs',
    Evidence.other => 'Other',
  };
}

class _LocationUnavailable implements Exception {
  const new(this.message);

  final String message;
}

class _Status {
  const new(this.message, {required this.lifer});

  final String message;
  final bool lifer;
}

class _SpeciesCard extends StatelessWidget {
  const new({
    required this.taxon,
    required this.photo,
    required this.unidentifiedName,
    required this.onChange,
    required this.status,
  });

  final TaxonRow? taxon;
  final TaxonPhotoRow? photo;
  final String? unidentifiedName;
  final VoidCallback onChange;
  final _Status? status;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final taxon = this.taxon;
    return SurfaceCard(
      padding: const EdgeInsets.all(Insets.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TaxonThumb(photo: photo, group: taxon?.group ?? LifeGroup.other, size: 60),
              const SizedBox(width: Insets.sm),
              Expanded(
                child: taxon == null
                    ? Text(unidentifiedName ?? '', style: text.titleMedium?.copyWith(fontSize: 17))
                    : TaxonNameText(
                        taxon: taxon,
                        showRank: !taxon.isSpeciesOrBelow,
                        maxLines: 2,
                        primaryStyle: text.titleMedium?.copyWith(fontSize: 17, height: 22 / 17),
                      ),
              ),
              TextButton(onPressed: onChange, child: Text(taxon == null ? 'Identify' : 'Change')),
            ],
          ),
          if (status case final status?) ...[
            const SizedBox(height: 10),
            Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: Insets.sm, vertical: Insets.xs),
                decoration: BoxDecoration(
                  color: status.lifer ? colors.amberSoft : colors.ground,
                  borderRadius: BorderRadius.circular(Radii.thumb),
                ),
                child: Text(
                  status.message,
                  style: (status.lifer ? text.titleSmall : text.bodySmall)?.copyWith(
                    color: status.lifer ? colors.amber : colors.ink2,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: context.textStyles.labelMedium?.copyWith(color: context.colors.ink2));
  }
}

class _PickerButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18, color: colors.ink2),
      // Relabels the text only: the button keeps its own tap action.
      label: Semantics(
        label: semanticLabel,
        excludeSemantics: true,
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.thumb)),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: Insets.sm),
        textStyle: context.textStyles.bodyLarge,
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  const new({required this.accuracy, required this.onRemove});

  final double? accuracy;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = accuracy == null
        ? 'Location saved'
        : 'Location saved · accurate to ${accuracy!.round()} m';
    return Row(
      children: [
        Icon(Icons.place_rounded, size: 20, color: colors.accent),
        const SizedBox(width: Insets.xs),
        Expanded(child: Text(label, style: context.textStyles.bodyMedium)),
        IconButton(
          tooltip: 'Remove location',
          onPressed: onRemove,
          icon: Icon(Icons.close_rounded, color: colors.ink2),
        ),
      ],
    );
  }
}

class _CountStepper extends StatelessWidget {
  const new({required this.count, required this.onChanged});

  /// Null when you did not count them.
  final int? count;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final current = count;
    return Row(
      children: [
        const Expanded(child: _FieldLabel('How many')),
        IconButton.outlined(
          tooltip: 'One fewer',
          onPressed: current == null ? null : () => onChanged(current <= 1 ? null : current - 1),
          icon: const Icon(Icons.remove_rounded),
        ),
        Semantics(
          container: true,
          liveRegion: true,
          label: current == null ? 'How many: not counted' : 'How many: $current',
          excludeSemantics: true,
          child: SizedBox(
            width: 64,
            child: Text(
              current == null ? '–' : '$current',
              textAlign: TextAlign.center,
              style: text.titleMedium?.copyWith(fontSize: 17),
            ),
          ),
        ),
        IconButton.outlined(
          tooltip: 'One more',
          onPressed: () => onChanged((current ?? 0) + 1),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}
