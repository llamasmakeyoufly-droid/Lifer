import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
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

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.xs, Insets.screen, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ScreenHeader(title: title, close: widget.mode != FindMode.browse),
                  const SizedBox(height: 14),
                  if (widget.mode != FindMode.browse) ...[
                    Text('What did you see?', style: text.titleSmall?.copyWith(color: colors.ink2)),
                    const SizedBox(height: 6),
                  ],
                  _SearchField(controller: _controller, onChanged: _onChanged),
                  const SizedBox(height: Insets.sm),
                  SizedBox(
                    height: 36,
                    child: ListView(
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
                            selected: _group == group,
                            onSelected: () =>
                                setState(() => _group = _group == group ? null : group),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 3,
              child: _searching ? const LinearProgressIndicator(minHeight: 3) : null,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  Insets.screen,
                  Insets.xs,
                  Insets.screen,
                  Insets.xl,
                ),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  if (_query.isEmpty)
                    ..._recentSpecies()
                  else ...[
                    if (_offline)
                      Padding(
                        padding: const EdgeInsets.only(bottom: Insets.sm),
                        child: Text(
                          "Can't reach iNaturalist right now, so these are the species saved on this phone.",
                          style: text.bodySmall?.copyWith(color: colors.ink2),
                        ),
                      ),
                    if (results.isNotEmpty) ...[
                      const Overline('Matches'),
                      const SizedBox(height: Insets.xs),
                      SurfaceCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (var i = 0; i < results.length; i++) ...[
                              if (i > 0) const Divider(indent: 72),
                              _ResultRow(
                                result: results[i],
                                newForYou:
                                    hasList &&
                                    !results[i].seen &&
                                    results[i].taxon.isSpeciesOrBelow,
                                onTap: () => _choose(results[i]),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ] else if (!_searching)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: Insets.md),
                        child: Text(
                          _offline || _query.length < 2
                              ? 'No saved species match “$_query”.'
                              : 'Nothing matches “$_query”. Try a shorter or different name.',
                          style: text.bodyMedium?.copyWith(color: colors.ink2),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    if (widget.mode != FindMode.browse) ...[
                      const SizedBox(height: Insets.md),
                      OutlinedButton(
                        onPressed: _saveUnidentified,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: colors.ink2),
                          padding: const EdgeInsets.symmetric(
                            horizontal: Insets.md,
                            vertical: Insets.sm,
                          ),
                        ),
                        child: Text(
                          'Not sure? Save “$_unidentifiedName” and identify later',
                          textAlign: TextAlign.center,
                          style: text.titleSmall,
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: Insets.sm),
                  Text(
                    'Species you have seen are listed first. Names you have searched before work offline.',
                    style: text.labelSmall?.copyWith(color: colors.ink3),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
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
    if (taxa.isEmpty) return const [];
    return [
      const Overline('Seen recently'),
      const SizedBox(height: Insets.xs),
      SurfaceCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (var i = 0; i < taxa.length; i++) ...[
              if (i > 0) const Divider(indent: 72),
              _ResultRow(
                result: SearchResult(taxon: taxa[i].$1, photo: taxa[i].$2, seen: true),
                newForYou: false,
                onTap: () => _choose(SearchResult(taxon: taxa[i].$1)),
              ),
            ],
          ],
        ),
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
    final colors = context.colors;
    final pill = OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: colors.line),
    );
    return TextField(
      controller: controller,
      autofocus: true,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      autocorrect: false,
      style: context.textStyles.bodyLarge,
      decoration: InputDecoration(
        hintText: 'Common or scientific name',
        prefixIcon: Icon(Icons.search_rounded, color: colors.ink2),
        suffixIcon: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => controller.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Clear search',
                  icon: Icon(Icons.close_rounded, color: colors.ink2),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
        ),
        border: pill,
        enabledBorder: pill,
        focusedBorder: pill.copyWith(borderSide: BorderSide(color: colors.accent, width: 2)),
      ),
    );
  }
}

class _GroupChip extends StatelessWidget {
  const new({required this.label, required this.selected, required this.onSelected});

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onSelected(),
        labelStyle: context.textStyles.labelMedium?.copyWith(
          color: selected ? context.colors.accent : context.colors.ink,
        ),
        side: selected ? BorderSide.none : null,
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const new({required this.result, required this.newForYou, required this.onTap});

  final SearchResult result;
  final bool newForYou;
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
        padding: const EdgeInsets.symmetric(horizontal: Insets.sm, vertical: 10),
        child: Row(
          children: [
            TaxonThumb(photo: result.photo, group: taxon.group, size: 48),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TaxonNameText(
                    taxon: taxon,
                    trailing: result.seen
                        ? const SeenMark()
                        : newForYou
                        ? const LiferBadge('NEW FOR YOU')
                        : null,
                  ),
                  if (note != null)
                    Text(
                      note,
                      style: context.textStyles.labelSmall?.copyWith(color: colors.ink3),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: colors.ink3),
          ],
        ),
      ),
    );
  }
}
