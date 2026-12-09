import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifer/app/format.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/taxon_widgets.dart';
import 'package:lifer/data/repositories/life_list_repository.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/domain/search_ranking.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/features/life_list/life_list_providers.dart';
import 'package:lifer/features/sighting/sighting_tile.dart';
import 'package:material_ui/material_ui.dart';

enum _Sort {
  newest('Newest lifers first'),
  oldest('Oldest lifers first'),
  name('A to Z'),
  mostSeen('Most seen');

  new(this.label);

  final String label;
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

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.xs, Insets.xs, 0),
              child: ScreenHeader(
                title: 'Life list · ${Format.count(entries.length)}',
                actions: [
                  IconButton(
                    tooltip: _grid ? 'Show as a list' : 'Show as a grid',
                    onPressed: () => setState(() => _grid = !_grid),
                    icon: Icon(_grid ? Icons.view_list_rounded : Icons.grid_view_rounded),
                  ),
                  PopupMenuButton<_Sort>(
                    tooltip: 'Sort',
                    icon: const Icon(Icons.sort_rounded),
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
              padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.sm, Insets.screen, 0),
              child: TextField(
                onChanged: (value) => setState(() => _filter = value),
                decoration: InputDecoration(
                  hintText: 'Filter your list',
                  prefixIcon: Icon(Icons.search_rounded, color: colors.ink2),
                ),
              ),
            ),
            const SizedBox(height: Insets.xs),
            SizedBox(
              height: 48,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: Insets.screen),
                scrollDirection: Axis.horizontal,
                children: [
                  _FilterChip(
                    label: 'All',
                    selected: _group == null,
                    onSelected: () => setState(() => _group = null),
                  ),
                  for (final MapEntry(key: group, value: count) in orderedGroups)
                    _FilterChip(
                      label: '${LifeGroup.of(group).label} · $count',
                      selected: _group == group,
                      onSelected: () => setState(() => _group = group),
                    ),
                  if (unidentified.isNotEmpty)
                    _FilterChip(
                      label: 'To identify · ${unidentified.length}',
                      selected: showingUnidentified,
                      onSelected: () => setState(() => _group = _unidentified),
                    ),
                ],
              ),
            ),
            Expanded(
              child: showingUnidentified
                  ? ListView(
                      padding: const EdgeInsets.fromLTRB(
                        Insets.screen,
                        Insets.xs,
                        Insets.screen,
                        Insets.xl,
                      ),
                      children: [
                        SurfaceCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              for (var i = 0; i < unidentified.length; i++) ...[
                                if (i > 0) const Divider(indent: 76),
                                SightingTile(item: unidentified[i], ordinal: null),
                              ],
                            ],
                          ),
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
                      padding: const EdgeInsets.fromLTRB(
                        Insets.screen,
                        Insets.xs,
                        Insets.screen,
                        Insets.xl,
                      ),
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 140,
                        mainAxisSpacing: Insets.sm,
                        crossAxisSpacing: Insets.sm,
                        childAspectRatio: 0.72,
                      ),
                      itemCount: shown.length,
                      itemBuilder: (context, i) => _GridTile(entry: shown[i]),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        Insets.screen,
                        Insets.xs,
                        Insets.screen,
                        Insets.xl,
                      ),
                      itemCount: shown.length,
                      separatorBuilder: (context, i) => const SizedBox(height: 6),
                      itemBuilder: (context, i) => _ListTile(entry: shown[i]),
                    ),
            ),
            if (!showingUnidentified && shown.isNotEmpty && shown.length != entries.length)
              Padding(
                padding: const EdgeInsets.only(bottom: Insets.xs),
                child: Text(
                  'Showing ${shown.length} of ${entries.length}',
                  textAlign: TextAlign.center,
                  style: text.labelSmall?.copyWith(color: colors.ink3),
                ),
              ),
          ],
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

class _FilterChip extends StatelessWidget {
  const new({required this.label, required this.selected, required this.onSelected});

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Center(
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          showCheckmark: false,
          onSelected: (_) => onSelected(),
          side: selected ? BorderSide.none : null,
          labelStyle: context.textStyles.labelMedium?.copyWith(
            color: selected ? context.colors.accent : context.colors.ink,
          ),
        ),
      ),
    );
  }
}

class _ListTile extends StatelessWidget {
  const new({required this.entry});

  final LifeListEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final seen = entry.sightingCount == 1 ? '1 sighting' : '${entry.sightingCount} sightings';
    return PressableSurface(
      color: colors.surface,
      radius: Radii.tile,
      onTap: () => context.push(Routes.taxon(entry.species.id)),
      child: Padding(
        padding: const EdgeInsets.all(Insets.xs),
        child: Row(
          children: [
            TaxonThumb(photo: entry.photo, group: entry.species.group, size: 48),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TaxonNameText(taxon: entry.species, showRank: false),
                  Text(
                    'First seen ${Format.date(entry.firstSeen)} · $seen',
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

class _GridTile extends StatelessWidget {
  const new({required this.entry});

  final LifeListEntry entry;

  @override
  Widget build(BuildContext context) {
    final species = entry.species;
    return PressableSurface(
      onTap: () => context.push(Routes.taxon(species.id)),
      radius: Radii.tile,
      label: species.hasCommonName
          ? '${species.displayName}, ${species.scientificName}'
          : species.scientificName,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: LayoutBuilder(
              builder: (context, constraints) => TaxonThumb(
                photo: entry.photo,
                group: species.group,
                size: constraints.maxWidth,
                radius: Radii.tile,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            species.displayName,
            style: context.textStyles.labelMedium?.copyWith(
              fontStyle: species.hasCommonName || !species.isItalic ? null : FontStyle.italic,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
