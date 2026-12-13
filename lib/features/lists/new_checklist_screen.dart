import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifer/app/format.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/group_icon.dart';
import 'package:lifer/core/location.dart';
import 'package:lifer/data/repositories/checklist_repository.dart';
import 'package:lifer/data/sources/inaturalist/inat_models.dart';
import 'package:lifer/domain/checklist_groups.dart';
import 'package:lifer/features/lists/checklist_text.dart';
import 'package:lifer/features/lists/lists_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Choose a place and a group, see how many species that makes, and make
/// the checklist. Its species download in the background.
class NewChecklistScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<NewChecklistScreen> createState() => _NewChecklistScreenState();
}

class _NewChecklistScreenState extends ConsumerState<NewChecklistScreen> {
  static const _debounce = Duration(milliseconds: 250);

  /// Lists this long take a minute or so to download.
  static const _large = 2000;

  final _search = TextEditingController();
  final _name = TextEditingController();
  Timer? _timer;
  CancelToken? _cancel;
  String _query = '';
  List<INatPlace>? _results;
  bool _searching = false;
  bool _offline = false;

  List<INatPlace>? _around;
  bool _locating = false;

  INatPlace? _place;
  ChecklistGroup? _group;

  /// Whether you have typed a name, which is then kept as the choices change.
  bool _named = false;

  /// Counts the species for the current choices; a newer count wins.
  int _count = 0;
  int? _total;
  bool _counting = false;
  bool _countFailed = false;

  bool _creating = false;
  String? _problem;

  @override
  void dispose() {
    _timer?.cancel();
    _cancel?.cancel();
    _search.dispose();
    _name.dispose();
    super.dispose();
  }

  void _onQuery(String value) {
    _timer?.cancel();
    _cancel?.cancel();
    final query = value.trim();
    setState(() {
      _query = query;
      _offline = false;
      if (query.length < 2) {
        _results = null;
        _searching = false;
      }
    });
    if (query.length >= 2) _timer = Timer(_debounce, () => unawaited(_searchPlaces(query)));
  }

  Future<void> _searchPlaces(String query) async {
    final cancel = _cancel = CancelToken();
    setState(() => _searching = true);
    try {
      final places = await ref
          .read(checklistRepositoryProvider)
          .searchPlaces(
            query,
            nearPlaceId: ref.read(settingsProvider).regionPlaceId,
            cancelToken: cancel,
          );
      if (!mounted || query != _query) return;
      setState(() => _results = places);
    } on DioException catch (error) {
      if (CancelToken.isCancel(error) || !mounted || query != _query) return;
      setState(() => _offline = true);
    } finally {
      if (mounted && query == _query) setState(() => _searching = false);
    }
  }

  Future<void> _nearMe() async {
    final messenger = ScaffoldMessenger.of(context);
    void say(String message) => messenger.showSnackBar(SnackBar(content: Text(message)));
    setState(() => _locating = true);
    try {
      final fix = await ref.read(locatorProvider).current();
      final places = await ref
          .read(checklistRepositoryProvider)
          .placesAround(fix.latitude, fix.longitude);
      if (!mounted) return;
      setState(() => _around = places);
      if (places.isEmpty) say('Nothing has been recorded near you yet. Try searching for a place.');
    } on LocationUnavailable catch (problem) {
      say('${problem.message} You can search for a place instead.');
    } on DioException {
      say("Couldn't reach iNaturalist. Check your connection and try again.");
    } on Object {
      say("Couldn't find your location. You can search for a place instead.");
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _choosePlace(INatPlace? place) {
    FocusScope.of(context).unfocus();
    setState(() {
      _place = place;
      _choicesChanged();
    });
  }

  void _chooseGroup(ChecklistGroup group) {
    setState(() {
      _group = group;
      _choicesChanged();
    });
  }

  /// Names the list after the choices, unless you have named it, and counts
  /// its species. Call inside setState.
  void _choicesChanged() {
    final place = _place;
    final group = _group;
    if (!_named) {
      _name.text = place == null || group == null
          ? ''
          : ChecklistRepository.defaultName(group, place);
    }
    _problem = null;
    _total = null;
    _countFailed = false;
    final count = ++_count;
    _counting = place != null && group != null;
    if (place == null || group == null) return;
    unawaited(
      ref
          .read(checklistRepositoryProvider)
          .previewTotal(place, group)
          .then(
            (total) {
              if (!mounted || count != _count) return;
              setState(() {
                _total = total;
                _counting = false;
              });
            },
            onError: (Object _) {
              if (!mounted || count != _count) return;
              setState(() {
                _countFailed = true;
                _counting = false;
              });
            },
          ),
    );
  }

  Future<void> _create() async {
    final place = _place;
    final group = _group;
    if (place == null || group == null || _creating) return;
    setState(() {
      _creating = true;
      _problem = null;
    });
    try {
      final id = await ref
          .read(checklistDownloadsProvider.notifier)
          .create(place: place, group: group, name: _name.text);
      if (mounted) context.go(Routes.checklist(id));
    } on Object {
      if (!mounted) return;
      setState(() {
        _creating = false;
        _problem = "Couldn't reach iNaturalist. Check your connection and try again.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final place = _place;
    final group = _group;
    final ready = place != null && group != null && _total != 0 && !_creating;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Measured(
          builder: (context, extra) => ListView(
            padding: EdgeInsets.fromLTRB(extra, 0, extra, Insets.xl),
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(Insets.screen, Insets.xs, Insets.xs, 0),
                child: ScreenHeader(title: 'New checklist', close: true),
              ),
              const _Heading('Where'),
              if (place != null)
                _ChosenPlace(place: place, onChange: () => _choosePlace(null))
              else
                ..._placeChoice(context),
              const _Heading('What'),
              for (final (kingdom, groups) in ChecklistGroups.byKingdom)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Insets.screen,
                    Insets.xs,
                    Insets.screen,
                    Insets.xs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(kingdom.label, style: text.labelMedium?.copyWith(color: colors.muted)),
                      const SizedBox(height: Insets.xxs),
                      Wrap(
                        spacing: Insets.xs,
                        runSpacing: Insets.xxs,
                        children: [
                          for (final choice in groups)
                            ChoiceChip(
                              avatar: context.isAndroid
                                  ? GroupIcon(choice.lifeGroup, size: 18)
                                  : null,
                              label: Text(choice.label),
                              selected: choice == group,
                              showCheckmark: false,
                              onSelected: (_) => _chooseGroup(choice),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              if (place != null && group != null) ...[
                const _Heading('Your checklist'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Insets.screen),
                  child: TextField(
                    controller: _name,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Name'),
                    onChanged: (value) => _named = value.trim().isNotEmpty,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.sm, Insets.screen, 0),
                  child: Text(
                    'Made from research-grade records on iNaturalist. '
                    '${(_total ?? 0) > _large ? 'A list this long takes a minute or two to '
                              'download. ' : ''}'
                    'You can carry on while it downloads.',
                    style: text.bodyMedium?.copyWith(color: colors.muted),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_problem case final problem?)
              Text(problem, style: text.bodyMedium?.copyWith(color: colors.error))
            else
              _Count(
                place: place,
                group: group,
                total: _total,
                counting: _counting,
                failed: _countFailed,
              ),
            const SizedBox(height: Insets.xs),
            FilledButton(
              onPressed: ready ? _create : null,
              child: _creating
                  ? const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: Insets.sm),
                        Text('Making checklist'),
                      ],
                    )
                  : const Text('Make checklist'),
            ),
          ],
        ),
      ),
    );
  }

  /// Near me, then a search, then whichever places came back.
  List<Widget> _placeChoice(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final results = _query.length >= 2 ? _results : _around;
    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Insets.screen),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: _locating ? null : _nearMe,
            icon: _locating
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location, size: 18),
            label: const Text('Places around me'),
          ),
        ),
      ),
      const SizedBox(height: Insets.sm),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Insets.screen),
        child: TextField(
          controller: _search,
          onChanged: _onQuery,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search for a county, country or reserve',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searching
                ? const Padding(
                    padding: EdgeInsets.all(Insets.sm),
                    child: SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
          ),
        ),
      ),
      if (_offline)
        Padding(
          padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.sm, Insets.screen, 0),
          child: Text(
            "Couldn't reach iNaturalist. Check your connection and try again.",
            style: text.bodyMedium?.copyWith(color: colors.muted),
          ),
        )
      else if (results != null && results.isEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.sm, Insets.screen, 0),
          child: Text(
            _query.length >= 2 ? 'No places called “$_query”.' : 'No places found around you.',
            style: text.bodyMedium?.copyWith(color: colors.muted),
          ),
        )
      else if (results != null) ...[
        const SizedBox(height: Insets.xs),
        RuledList(
          children: [
            for (final place in results) _PlaceRow(place: place, onTap: () => _choosePlace(place)),
          ],
        ),
      ],
    ];
  }
}

/// A section of the form: "Where", "What".
class _Heading extends StatelessWidget {
  const new(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.xl, Insets.screen, Insets.sm),
      child: Semantics(header: true, child: Text(title, style: context.textStyles.titleLarge)),
    );
  }
}

/// "County · Norfolk, England, GB", or just the kind when the place's full
/// name adds nothing.
String _describe(INatPlace place) {
  final kind = ChecklistText.placeKind(place);
  return place.displayName == place.name ? kind : '$kind · ${place.displayName}';
}

/// A place to choose.
class _PlaceRow extends StatelessWidget {
  const new({required this.place, required this.onTap});

  final INatPlace place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textStyles;
    return PressableSurface(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Insets.screen, vertical: Insets.sm),
        child: Row(
          children: [
            Icon(
              place.isCommunity ? Icons.draw_outlined : Icons.place_outlined,
              color: colors.muted,
            ),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place.name, style: text.titleMedium),
                  Text(
                    _describe(place),
                    style: text.bodySmall?.copyWith(color: colors.muted),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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

/// The place you chose, with a way to choose again.
class _ChosenPlace extends StatelessWidget {
  const new({required this.place, required this.onChange});

  final INatPlace place;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textStyles;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: Insets.screen, end: Insets.xs),
      child: Row(
        children: [
          Icon(Icons.place, color: colors.link),
          const SizedBox(width: Insets.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(place.name, style: text.titleMedium),
                Text(_describe(place), style: text.bodySmall?.copyWith(color: colors.muted)),
              ],
            ),
          ),
          TextButton(onPressed: onChange, child: const Text('Change')),
        ],
      ),
    );
  }
}

/// How many species the checklist will hold, over the button that makes
/// it, or what is still to choose.
class _Count extends StatelessWidget {
  const new({
    required this.place,
    required this.group,
    required this.total,
    required this.counting,
    required this.failed,
  });

  final INatPlace? place;
  final ChecklistGroup? group;
  final int? total;
  final bool counting;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final muted = text.bodyMedium?.copyWith(color: colors.muted);
    final place = this.place;
    final group = this.group;
    final total = this.total;
    return Semantics(
      liveRegion: true,
      child: switch ((place, group)) {
        (null, null) => Text('Choose a place and what to list.', style: muted),
        (null, _) => Text('Now choose a place.', style: muted),
        (_, null) => Text('Now choose what to list.', style: muted),
        _ when counting => Row(
          children: [
            const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: Insets.sm),
            Expanded(child: Text('Counting species', style: muted)),
          ],
        ),
        (final place?, final group?) => switch (total) {
          _ when failed => Text("Couldn't count the species. You can still try.", style: muted),
          null => Text("Couldn't count the species. You can still try.", style: muted),
          0 => Text(
            'Nobody has recorded ${group.label.toLowerCase()} in ${place.name} on iNaturalist '
            'yet. Try a larger place.',
            style: text.bodyMedium?.copyWith(color: colors.ink2),
          ),
          final total => Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: total == 1 ? '1 species' : '${Format.count(total)} species',
                  style: text.titleMedium,
                ),
                TextSpan(text: ' recorded in ${place.name}', style: muted),
              ],
            ),
          ),
        },
      },
    );
  }
}
