import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/features/life_list/life_list_providers.dart';
import 'package:lifer/features/tree/your_tree.dart';

/// The two trees on the Tree tab.
enum TreeView {
  /// Only what you have seen, as a cladogram.
  yours,

  /// Every group of living things, a level at a time.
  all,
}

class TreeViewNotifier extends Notifier<TreeView> {
  @override
  TreeView build() => TreeView.yours;

  TreeView get view => state;

  set view(TreeView view) => state = view;
}

/// Which tree the Tree tab shows. It stays as you move between tabs.
final treeViewProvider = NotifierProvider<TreeViewNotifier, TreeView>(TreeViewNotifier.new);

/// Your species as a tree, from the classification cached on this phone.
final StreamProvider<YourTree> yourTreeProvider = StreamProvider.autoDispose<YourTree>((ref) {
  final list = ref.watch(lifeListProvider);
  final taxa = ref.watch(taxonRepositoryProvider);
  return switch (list) {
    AsyncError(:final error, :final stackTrace) => Stream.error(error, stackTrace),
    AsyncValue(:final value?) =>
      taxa
          .watchLineages([for (final entry in value) entry.species.id], treeRanks)
          .map((lineages) => YourTree.build(value, lineages)),
    // Stays loading until the list arrives.
    _ => const Stream.empty(),
  };
});

class CollapsedGroupsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void toggle(String key) =>
      state = state.contains(key) ? ({...state}..remove(key)) : {...state, key};
}

/// The groups folded shut in your tree, by [GroupLine.key].
final collapsedGroupsProvider = NotifierProvider<CollapsedGroupsNotifier, Set<String>>(
  CollapsedGroupsNotifier.new,
);

/// How the tree orders a group's members.
enum TreeSort {
  mostSeen('Most seen'),
  alphabetical('A–Z'),
  largest('Largest');

  new(this.label);

  final String label;
}

/// The tree's sort and filter. They stay as you walk between levels.
class TreeOptions {
  const new({this.sort = TreeSort.mostSeen, this.seenOnly = false});

  final TreeSort sort;

  /// Hides members with no species on your list.
  final bool seenOnly;
}

class TreeOptionsNotifier extends Notifier<TreeOptions> {
  @override
  TreeOptions build() => const TreeOptions();

  void sortBy(TreeSort sort) => state = TreeOptions(sort: sort, seenOnly: state.seenOnly);

  void showSeenOnly({required bool seenOnly}) =>
      state = TreeOptions(sort: state.sort, seenOnly: seenOnly);
}

final treeOptionsProvider = NotifierProvider<TreeOptionsNotifier, TreeOptions>(
  TreeOptionsNotifier.new,
);

/// Lists a group's members and the species totals, unless cached recently.
///
/// iNaturalist sends some members' totals with the list. The rest take a
/// request each, so they are fetched one at a time, members you have seen
/// first, and stop when you leave the screen. Totals are a nicety: failing to
/// get one never fails the screen.
final FutureProviderFamily<void, String> refreshTreeLevelProvider = FutureProvider.autoDispose
    .family<void, String>((ref, id) async {
      // A disposed ref throws when used, so check before each use after a wait.
      var active = true;
      ref.onDispose(() => active = false);
      final taxa = ref.read(taxonRepositoryProvider);
      await taxa.refreshChildren(id, names: ref.read(namePreferencesProvider));
      if (!active) return;
      final seen = await ref.read(seenCountsProvider.future);
      final members = await taxa.children(id);
      final missing = [
        for (final member in members)
          if (!member.isSpeciesOrBelow && member.speciesTotal == null) member,
      ];
      for (final taxonId in [
        id,
        for (final m in sortMembers(missing, seen, TreeSort.mostSeen)) m.id,
      ]) {
        if (!active) return;
        try {
          await taxa.refreshSpeciesTotal(taxonId);
        } on DioException catch (error) {
          // No answer at all means no connection: stop asking.
          if (error.response == null) return;
        }
      }
    });

/// Orders a group's members for the tree. Ties go to the larger group, then
/// the name.
List<TaxonRow> sortMembers(
  List<TaxonRow> members,
  Map<String, int> seen,
  TreeSort sort, {
  bool scientificFirst = false,
}) {
  int seenOf(TaxonRow t) => seen[t.id] ?? 0;
  String nameOf(TaxonRow t) => (scientificFirst ? t.scientificName : t.displayName).toLowerCase();
  int byName(TaxonRow a, TaxonRow b) => nameOf(a).compareTo(nameOf(b));
  // Unknown totals count as smallest; popularity breaks ties among them.
  int bySize(TaxonRow a, TaxonRow b) {
    final totals = (b.speciesTotal ?? -1).compareTo(a.speciesTotal ?? -1);
    if (totals != 0) return totals;
    return (b.observationsCount ?? 0).compareTo(a.observationsCount ?? 0);
  }

  int compare(TaxonRow a, TaxonRow b) {
    final order = switch (sort) {
      TreeSort.mostSeen => seenOf(b).compareTo(seenOf(a)),
      TreeSort.alphabetical => byName(a, b),
      TreeSort.largest => bySize(a, b),
    };
    if (order != 0) return order;
    final size = bySize(a, b);
    return size != 0 ? size : byName(a, b);
  }

  return [...members]..sort(compare);
}
