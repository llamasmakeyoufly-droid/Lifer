import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifer/app/format.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/group_icon.dart';
import 'package:lifer/app/widgets/taxon_widgets.dart';
import 'package:lifer/data/repositories/life_list_repository.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/domain/search_ranking.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/features/life_list/life_list_providers.dart';
import 'package:lifer/features/sighting/sighting_tile.dart';
import 'package:material_ui/material_ui.dart';

enum _Sort {
  newest('Newest lifers first', 'newest lifers first'),
  oldest('Oldest lifers first', 'oldest lifers first'),
  name('A to Z', 'A to Z'),
  mostSeen('Most seen', 'most seen first');

  new(this.label, this.summary);

  /// In the sort menu.
  final String label;

  /// After the count over the list: "12 species, newest lifers first".
  final String summary;
}

/// Every species on your list, filtered by group or name, as a list or a
/// grid of photos.
class FullLifeListScreen extends ConsumerStatefulWidget {
  const new({super.key, this.initialQuery = const {}});

  /// `group`: an iconic group such as `Aves`, or `unidentified`.
  final Map<String, String> initialQuery;

  @override
  ConsumerState<FullLifeListScreen> createState() => _FullLifeListScreenState();
}

class _FullLifeListScreenState extends ConsumerState<FullLifeListScreen> {
  static const _unidentified = 'unidentified';

  late String? _group = widget.initialQuery['group'];
  String _filter = '';
  _Sort _sort = _Sort.newest;
  bool _grid = false;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final entries = ref.watch(lifeListProvider).value ?? const [];
    final unidentified = ref.watch(unidentifiedSightingsProvider).value ?? const [];
    final scientificFirst = ref.watch(settingsProvider.select((s) => s.scientificNamesFirst));

    final groups = <String, int>{};
    for (final entry in entries) {
      final key = entry.species.group.iconicName;
      groups[key] = (groups[key] ?? 0) + 1;
    }
    final orderedGroups = groups.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    final query = normaliseForSearch(_filter.trim());
    final shown = [
      for (final entry in entries)
        if ((_group == null || entry.species.group.iconicName == _group) &&
            (query.isEmpty || _matches(entry, query)))
          entry,
    ]..sort(_comparator(scientificFirst));
    final showingUnidentified = _group == _unidentified;

    final summary = showingUnidentified
        ? (unidentified.length == 1
              ? '1 sighting to identify'
              : '${Format.count(unidentified.length)} sightings to identify')
        : shown.length == entries.length
        ? '${Format.count(entries.length)} species, ${_sort.summary}'
        : 'Showing ${Format.count(shown.length)} of ${Format.count(entries.length)}, '
              '${_sort.summary}';

    return Scaffold(
      body: SafeArea(
        child: Measured(
          builder: (context, extra) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  Insets.screen + extra,
                  Insets.xs,
                  Insets.xs + extra,
                  0,
                ),
                child: ScreenHeader(
                  title: 'Life list',
                  actions: [
                    IconButton(
                      tooltip: _grid ? 'Show as a list' : 'Show as a grid',
                      onPressed: () => setState(() => _grid = !_grid),
                      icon: Icon(_grid ? Icons.view_list_outlined : Icons.grid_view_outlined),
                    ),
                    PopupMenuButton<_Sort>(
                      tooltip: 'Sort',
                      icon: const Icon(Icons.sort),
                      initialValue: _sort,
                      onSelected: (sort) => setState(() => _sort = sort),
                      itemBuilder: (context) => [
                        for (final sort in _Sort.values)
                          PopupMenuItem(value: sort, child: Text(sort.label)),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  Insets.screen + extra,
                  Insets.xs,
                  Insets.screen + extra,
                  0,
                ),
                child: TextField(
                  onChanged: (value) => setState(() => _filter = value),
                  decoration: const InputDecoration(
                    hintText: 'Filter your list',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const SizedBox(height: Insets.xs),
              SizedBox(
                height: 48,
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: Insets.screen + extra),
                  scrollDirection: Axis.horizontal,
                  children: [
                    _FilterChip(
                      label: 'All',
                      selected: _group == null,
                      onSelected: () => setState(() => _group = null),
                    ),
                    for (final MapEntry(key: group, value: count) in orderedGroups)
                      _FilterChip(
                        label: LifeGroup.of(group).label,
                        group: LifeGroup.of(group),
                        count: count,
                        selected: _group == group,
                        onSelected: () => setState(() => _group = group),
                      ),
                    if (unidentified.isNotEmpty)
                      _FilterChip(
                        label: 'To identify',
                        count: unidentified.length,
                        selected: showingUnidentified,
                        onSelected: () => setState(() => _group = _unidentified),
                      ),
                  ],
                ),
              ),
              if (entries.isNotEmpty || showingUnidentified) ...[
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    Insets.screen + extra,
                    Insets.sm,
                    Insets.screen + extra,
                    Insets.xs,
                  ),
                  child: Text(summary, style: text.bodyMedium?.copyWith(color: colors.muted)),
                ),
                Divider(indent: Insets.screen + extra, endIndent: Insets.screen + extra),
              ],
              Expanded(
                child: showingUnidentified
                    ? ListView(
                        padding: EdgeInsets.fromLTRB(extra, 0, extra, Insets.xl),
                        children: [
                          RuledList(
                            bottom: true,
                            children: [
                              for (final item in unidentified)
                                SightingTile(item: item, ordinal: null),
                            ],
                          ),
                        ],
                      )
                    : shown.isEmpty
                    ? Center(
                        child: MessageView(
                          title: entries.isEmpty ? 'Nothing here yet' : 'No matches',
                          message: entries.isEmpty
                              ? 'Species you log appear here.'
                              : 'Try another name or group.',
                        ),
                      )
                    : _grid
                    ? GridView.builder(
                        padding: EdgeInsets.fromLTRB(
                          Insets.screen + extra,
                          Insets.md,
                          Insets.screen + extra,
                          Insets.xl,
                        ),
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 140,
                          mainAxisSpacing: Insets.md,
                          crossAxisSpacing: Insets.sm,
                          // A square photo, then two lines of name.
                          childAspectRatio: 0.66,
                        ),
                        itemCount: shown.length,
                        itemBuilder: (context, i) => _GridTile(entry: shown[i]),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(extra, 0, extra, Insets.xl),
                        itemCount: shown.length,
                        separatorBuilder: (context, i) =>
                            const Divider(indent: Insets.screen, endIndent: Insets.screen),
                        itemBuilder: (context, i) => _Row(entry: shown[i]),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _matches(LifeListEntry entry, String query) {
    final species = entry.species;
    return normaliseForSearch(species.scientificName).contains(query) ||
        normaliseForSearch(species.commonName ?? '').contains(query);
  }

  int Function(LifeListEntry, LifeListEntry) _comparator(bool scientificFirst) => switch (_sort) {
    _Sort.newest => (a, b) => b.firstSeen.compareTo(a.firstSeen),
    _Sort.oldest => (a, b) => a.firstSeen.compareTo(b.firstSeen),
    _Sort.mostSeen => (a, b) => b.sightingCount.compareTo(a.sightingCount),
    _Sort.name => (a, b) {
      String key(LifeListEntry e) =>
          (scientificFirst ? e.species.scientificName : e.species.displayName).toLowerCase();
      return key(a).compareTo(key(b));
    },
  };
}

/// A group to filter by, with how many species it holds set a shade lighter.
class _FilterChip extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.count,
    this.group,
  });

  final LifeGroup? group;
  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final count = this.count;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: Insets.xs),
      child: Center(
        child: ChoiceChip(
          avatar: context.isAndroid && group != null ? GroupIcon(group!, size: 18) : null,
          label: Text.rich(
            TextSpan(
              text: label,
              children: [
                if (count != null)
                  TextSpan(
                    text: ' ${Format.count(count)}',
                    style: TextStyle(color: context.colors.muted),
                  ),
              ],
            ),
          ),
          selected: selected,
          showCheckmark: false,
          onSelected: (_) => onSelected(),
        ),
      ),
    );
  }
}

/// One species in the register: photo, names, and when you first saw it.
class _Row extends StatelessWidget {
  const new({required this.entry});

  final LifeListEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final seen = entry.sightingCount == 1
        ? '1 sighting'
        : '${Format.count(entry.sightingCount)} sightings';
    return PressableSurface(
      onTap: () => context.push(Routes.taxon(entry.species.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Insets.screen, vertical: Insets.sm),
        child: Row(
          children: [
            TaxonThumb(photo: entry.photo, group: entry.species.group, size: 48),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TaxonNameText(taxon: entry.species, showRank: false),
                  const SizedBox(height: 2),
                  Text(
                    'First seen ${Format.date(entry.firstSeen)}, $seen',
                    style: context.textStyles.bodySmall?.copyWith(color: colors.muted),
                    maxLines: 1,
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

class _GridTile extends StatelessWidget {
  const new({required this.entry});

  final LifeListEntry entry;

  @override
  Widget build(BuildContext context) {
    final species = entry.species;
    return PressableSurface(
      onTap: () => context.push(Routes.taxon(species.id)),
      radius: Radii.box,
      label: species.hasCommonName
          ? '${species.displayName}, ${species.scientificName}'
          : species.scientificName,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: LayoutBuilder(
              builder: (context, constraints) =>
                  TaxonThumb(photo: entry.photo, group: species.group, size: constraints.maxWidth),
            ),
          ),
          const SizedBox(height: Insets.xs),
          // Takes what is left, so that large text is cut short, not spilled.
          Expanded(
            child: Text(
              species.displayName,
              style: context.textStyles.titleMedium?.copyWith(
                fontSize: 15,
                height: 20 / 15,
                fontStyle: species.hasCommonName || !species.isItalic ? null : FontStyle.italic,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
