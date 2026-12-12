import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/group_icon.dart';
import 'package:lifer/app/widgets/taxon_widgets.dart';
import 'package:lifer/data/repositories/search_repository.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/features/life_list/life_list_providers.dart';
import 'package:material_ui/material_ui.dart';

/// What choosing a result does.
enum FindMode {
  /// Log a sighting of it.
  log,

  /// Open its species page.
  browse,

  /// Hand it back to the screen that asked (re-identifying a sighting).
  pick;

  static FindMode parse(String? value) =>
      FindMode.values.firstWhere((m) => m.name == value, orElse: () => FindMode.log);
}

/// What [FindMode.pick] returns: a taxon, or a name to identify later.
class SpeciesPick {
  const new taxon(String this.taxonId) : unidentifiedName = null;

  const new unidentified(String this.unidentifiedName) : taxonId = null;

  final String? taxonId;
  final String? unidentifiedName;
}

/// Find a species: names on this phone answer at once, iNaturalist joins in
/// a moment later, and both are ranked together.
class FindSpeciesScreen extends ConsumerStatefulWidget {
  const new({super.key, this.mode = FindMode.log});

  final FindMode mode;

  @override
  ConsumerState<FindSpeciesScreen> createState() => _FindSpeciesScreenState();
}

class _FindSpeciesScreenState extends ConsumerState<FindSpeciesScreen> {
  static const _debounce = Duration(milliseconds: 250);
  static const List<LifeGroup> _quickGroups = [
    LifeGroup.birds,
    LifeGroup.insects,
    LifeGroup.plants,
    LifeGroup.fungi,
    LifeGroup.mammals,
  ];

  final _controller = TextEditingController();
  Timer? _timer;
  CancelToken? _cancel;
  String _query = '';
  List<SearchResult> _local = const [];
  List<SearchResult> _remote = const [];
  bool _searching = false;
  bool _offline = false;
  LifeGroup? _group;

  @override
  void dispose() {
    _timer?.cancel();
    _cancel?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    final query = text.trim();
    if (query == _query) return;
    setState(() {
      _query = query;
      if (query.isEmpty) {
        _local = const [];
        _remote = const [];
        _offline = false;
      }
    });
    _timer?.cancel();
    _cancel?.cancel();
    if (query.isEmpty) {
      setState(() => _searching = false);
      return;
    }
    unawaited(_searchLocal(query));
    if (query.length >= 2) _timer = Timer(_debounce, () => unawaited(_searchRemote(query)));
  }

  Future<void> _searchLocal(String query) async {
    final results = await ref.read(searchRepositoryProvider).searchLocal(query);
    if (mounted && query == _query) setState(() => _local = results);
  }

  Future<void> _searchRemote(String query) async {
    final cancel = _cancel = CancelToken();
    setState(() => _searching = true);
    try {
      final results = await ref
          .read(searchRepositoryProvider)
          .searchRemote(query, names: ref.read(namePreferencesProvider), cancelToken: cancel);
      if (!mounted || query != _query) return;
      setState(() {
        _remote = results;
        _offline = false;
      });
      // Names that came back are now on the phone: refresh the local half.
      await _searchLocal(query);
    } on DioException catch (error) {
      if (CancelToken.isCancel(error) || !mounted || query != _query) return;
      setState(() => _offline = true);
    } finally {
      if (mounted && query == _query) setState(() => _searching = false);
    }
  }

  void _choose(SearchResult result) {
    final id = result.taxon.id;
    switch (widget.mode) {
      case FindMode.log:
        unawaited(context.push(Routes.log(taxonId: id)));
      case FindMode.browse:
        unawaited(context.push(Routes.taxon(id)));
      case FindMode.pick:
        context.pop(SpeciesPick.taxon(id));
    }
  }

  void _saveUnidentified() {
    final name = _unidentifiedName;
    if (widget.mode == FindMode.pick) {
      context.pop(SpeciesPick.unidentified(name));
    } else {
      unawaited(context.push(Routes.log(unidentifiedName: name)));
    }
  }

  String get _unidentifiedName {
    final lower = _query.toLowerCase();
    return lower.endsWith(' sp.') || lower.endsWith(' sp') ? _query : '$_query sp.';
  }

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final lifeList = ref.watch(lifeListProvider).value ?? const [];
    final hasList = lifeList.isNotEmpty;

    final ranked = _query.isEmpty
        ? const <SearchResult>[]
        : SearchRepository.merge(_query, _local, _remote);
    final results = [
      for (final result in ranked)
        if (_group == null || result.taxon.group == _group) result,
    ];
    final title = switch (widget.mode) {
      FindMode.log => 'Add a sighting',
      FindMode.browse => 'Search species',
      FindMode.pick => 'Choose a species',
    };

    const margin = EdgeInsets.symmetric(horizontal: Insets.screen);
    return Scaffold(
      body: SafeArea(
        child: Measured(
          builder: (context, extra) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  Insets.screen + extra,
                  Insets.xxs,
                  Insets.screen + extra,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ScreenHeader(title: title, close: widget.mode != FindMode.browse),
                    const SizedBox(height: Insets.xs),
                    if (widget.mode != FindMode.browse) ...[
                      const GroupLabel('What did you see?'),
                      const SizedBox(height: Insets.xs),
                    ],
                    _SearchField(controller: _controller, onChanged: _onChanged),
                  ],
                ),
              ),
              const SizedBox(height: Insets.sm),
              SizedBox(
                height: 48,
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: Insets.screen + extra),
                  scrollDirection: Axis.horizontal,
                  children: [
                    _GroupChip(
                      label: 'All life',
                      selected: _group == null,
                      onSelected: () => setState(() => _group = null),
                    ),
                    for (final group in _quickGroups)
                      _GroupChip(
                        label: group.label,
                        group: group,
                        selected: _group == group,
                        onSelected: () => setState(() => _group = _group == group ? null : group),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: extra),
                child: SizedBox(
                  height: 2,
                  child: _searching ? const LinearProgressIndicator(minHeight: 2) : null,
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(extra, Insets.sm, extra, Insets.xl),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  children: [
                    if (_query.isEmpty)
                      ..._recentSpecies()
                    else ...[
                      if (_offline)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            Insets.screen,
                            0,
                            Insets.screen,
                            Insets.sm,
                          ),
                          child: Text(
                            "Can't reach iNaturalist right now, so these are the species saved on this phone.",
                            style: text.bodyMedium?.copyWith(color: colors.ink2),
                          ),
                        ),
                      if (results.isNotEmpty) ...[
                        const Padding(padding: margin, child: GroupLabel('Matches')),
                        const SizedBox(height: Insets.xs),
                        RuledList(
                          top: true,
                          bottom: true,
                          children: [
                            for (final result in results)
                              _ResultRow(result: result, onTap: () => _choose(result)),
                          ],
                        ),
                      ] else if (!_searching)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Insets.screen,
                            vertical: Insets.md,
                          ),
                          child: Text(
                            _offline || _query.length < 2
                                ? 'No saved species match “$_query”.'
                                : 'Nothing matches “$_query”. Try a shorter or different name.',
                            style: text.bodyLarge?.copyWith(color: colors.ink2),
                          ),
                        ),
                      if (widget.mode != FindMode.browse) ...[
                        const SizedBox(height: Insets.lg),
                        Padding(
                          padding: margin,
                          child: OutlinedButton(
                            onPressed: _saveUnidentified,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: Insets.md,
                                vertical: Insets.sm,
                              ),
                            ),
                            child: Text(
                              'Not sure? Save “$_unidentifiedName” and identify later',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ],
                    if (hasList || _query.isNotEmpty) ...[
                      const SizedBox(height: Insets.md),
                      Padding(
                        padding: margin,
                        child: Text(
                          'Species you have seen come first, with a tick. '
                          'Names you have searched before work offline.',
                          style: text.bodySmall?.copyWith(color: colors.muted),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// With nothing typed yet: the species you saw most recently, for a quick
  /// repeat sighting.
  List<Widget> _recentSpecies() {
    final recent = ref.watch(recentSightingsProvider).value ?? const [];
    final seen = <String>{};
    final taxa = [
      for (final item in recent)
        if (item.taxon case final taxon? when seen.add(taxon.id)) (taxon, item.photo),
    ];
    if (taxa.isEmpty) {
      if (!context.isAndroid) return const [];
      return [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Insets.screen, vertical: Insets.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.tips_and_updates_outlined, color: context.colors.link, size: 20),
              const SizedBox(width: Insets.sm),
              Expanded(
                child: Text(
                  widget.mode == FindMode.browse
                      ? 'Try a name like “blackbird” or “water mint”. You can search for it offline next time.'
                      : 'Unsure of the species? Type a description like “small brown bird” and save it to identify later.',
                  style: context.textStyles.bodyMedium?.copyWith(color: context.colors.ink2),
                ),
              ),
            ],
          ),
        ),
      ];
    }
    return [
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: Insets.screen),
        child: GroupLabel('Seen recently'),
      ),
      const SizedBox(height: Insets.xs),
      RuledList(
        top: true,
        bottom: true,
        children: [
          for (final (taxon, photo) in taxa)
            _ResultRow(
              result: SearchResult(taxon: taxon, photo: photo, seen: true),
              onTap: () => _choose(SearchResult(taxon: taxon)),
            ),
        ],
      ),
    ];
  }
}

class _SearchField extends StatelessWidget {
  const new({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: true,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      autocorrect: false,
      style: context.textStyles.bodyLarge,
      decoration: InputDecoration(
        hintText: 'Common or scientific name',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => controller.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
        ),
      ),
    );
  }
}

class _GroupChip extends StatelessWidget {
  const new({required this.label, required this.selected, required this.onSelected, this.group});

  final LifeGroup? group;
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: Insets.xs),
      child: ChoiceChip(
        avatar: context.isAndroid && group != null ? GroupIcon(group!, size: 18) : null,
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onSelected(),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}

/// A species in the results: ticked if it is already on your list.
class _ResultRow extends StatelessWidget {
  const new({required this.result, required this.onTap});

  final SearchResult result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final taxon = result.taxon;
    final colors = context.colors;
    final note = !taxon.isActive
        ? 'No longer in use by iNaturalist'
        : result.matchedName == null
        ? null
        : 'Matches “${result.matchedName}”';
    return PressableSurface(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Insets.screen, vertical: Insets.sm),
        child: Row(
          children: [
            TaxonThumb(photo: result.photo, group: taxon.group, size: 48),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TaxonNameText(taxon: taxon),
                  if (note != null)
                    Text(
                      note,
                      style: context.textStyles.bodySmall?.copyWith(color: colors.muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (result.seen) ...[const SizedBox(width: Insets.sm), const SeenMark()],
          ],
        ),
      ),
    );
  }
}
