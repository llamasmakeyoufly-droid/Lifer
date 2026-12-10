import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/life_list_repository.dart';
import 'package:lifer/domain/taxonomy.dart';

/// A group in your tree: a taxon at one of the [treeRanks] with species of
/// yours beneath it, or the root, Life.
class Clade {
  new(this.taxon);

  /// Null for the root.
  final TaxonRow? taxon;

  /// Groups beneath this one, most species first once the tree is built.
  final List<Clade> clades = [];

  /// Species that sit directly beneath this group, by name.
  final List<LifeListEntry> species = [];

  /// Species of yours anywhere beneath it.
  int count = 0;

  final Map<String, Clade> _byId = {};

  Clade _child(TaxonRow taxon) => _byId.putIfAbsent(taxon.id, () {
    final clade = Clade(taxon);
    clades.add(clade);
    return clade;
  });

  void _sort() {
    clades.sort((a, b) {
      final order = b.count.compareTo(a.count);
      return order != 0 ? order : _name(a.taxon!).compareTo(_name(b.taxon!));
    });
    species.sort((a, b) => _name(a.species).compareTo(_name(b.species)));
    for (final clade in clades) {
      clade._sort();
    }
  }

  static String _name(TaxonRow taxon) => taxon.displayName.toLowerCase();
}

/// Your species as a phylogenetic tree: Life, then kingdom, class, order and
/// family, with the species at the tips.
class YourTree {
  const new({required this.root, required this.unplaced, this.latest});

  /// Builds the tree from your list and each species' cached ancestors at
  /// [treeRanks], highest rank first. A species missing a level hangs from
  /// the nearest level above that it has.
  factory build(List<LifeListEntry> entries, Map<String, List<TaxonRow>> lineages) {
    final root = Clade(null);
    final unplaced = <LifeListEntry>[];
    LifeListEntry? latest;
    for (final entry in entries) {
      final lineage = lineages[entry.species.id] ?? const [];
      if (lineage.isEmpty) {
        unplaced.add(entry);
        continue;
      }
      if (latest == null || entry.firstSeen.isAfter(latest.firstSeen)) latest = entry;
      var node = root..count += 1;
      for (final taxon in lineage) {
        node = node._child(taxon)..count += 1;
      }
      node.species.add(entry);
    }
    root._sort();
    unplaced.sort((a, b) => Clade._name(a.species).compareTo(Clade._name(b.species)));
    return YourTree(root: root, unplaced: unplaced, latest: latest);
  }

  /// Life, with every species whose classification is cached beneath it.
  final Clade root;

  /// Species whose classification hasn't downloaded yet, by name.
  final List<LifeListEntry> unplaced;

  /// Your latest lifer in the tree: the species you first saw most recently.
  /// The groups it was the first of are its new ground.
  final LifeListEntry? latest;

  bool get isEmpty => root.count == 0 && unplaced.isEmpty;

  /// How many groups of each rank the tree has, highest rank first, leaving
  /// out ranks with none.
  List<({String rank, int count})> breadth() {
    final counts = {for (final rank in treeRanks) rank: 0};
    void visit(Clade clade) {
      for (final child in clade.clades) {
        final rank = child.taxon!.rank;
        if (counts.containsKey(rank)) counts[rank] = counts[rank]! + 1;
        visit(child);
      }
    }

    visit(root);
    return [
      for (final MapEntry(key: rank, value: count) in counts.entries)
        if (count > 0) (rank: rank, count: count),
    ];
  }

  /// The tree as lines to draw, top to bottom, leaving out what is beneath
  /// the groups in [collapsed] (keyed by [GroupLine.key]).
  ///
  /// A run of groups with nothing else branching off, such as Animals, Birds,
  /// Perching birds and Thrushes when thrushes are all the birds you have
  /// seen, shares one line, as a cladogram leaves out nodes where nothing
  /// splits.
  List<TreeLine> lines({Set<String> collapsed = const {}}) {
    final out = <TreeLine>[];

    final latest = this.latest?.species.id;

    /// Whether [species] is beneath [clade].
    bool holds(Clade clade, String species) =>
        clade.species.any((e) => e.species.id == species) ||
        clade.clades.any((c) => holds(c, species));

    void visit(Clade clade, {required int depth, required List<bool> trail, required bool last}) {
      final chain = <TaxonRow>[];
      var node = clade;
      if (node.taxon case final taxon?) {
        chain.add(taxon);
        while (node.species.isEmpty && node.clades.length == 1) {
          node = node.clades.single;
          chain.add(node.taxon!);
        }
      }
      final key = node.taxon?.id ?? TaxonIds.life;
      final children = node.clades.length + node.species.length;
      final open = children > 0 && !collapsed.contains(key);
      out.add(
        GroupLine(
          depth: depth,
          trail: trail,
          last: last,
          chain: chain,
          count: node.count,
          key: key,
          open: open,
          collapsible: children > 0 && depth > 0,
          // Nothing else of yours is beneath it: the latest lifer was the
          // first of it.
          isNew: depth > 0 && node.count == 1 && latest != null && holds(node, latest),
        ),
      );
      if (!open && depth > 0) return;

      final below = depth == 0 ? const <bool>[] : [...trail, !last];
      var i = 0;
      for (final child in node.clades) {
        i++;
        visit(child, depth: depth + 1, trail: below, last: i == children);
      }
      for (final entry in node.species) {
        i++;
        out.add(
          SpeciesLine(
            depth: depth + 1,
            trail: below,
            last: i == children,
            entry: entry,
            isNew: entry.species.id == latest,
          ),
        );
      }
    }

    if (root.count > 0) visit(root, depth: 0, trail: const [], last: true);
    return out;
  }
}

/// One line of the tree as drawn.
sealed class TreeLine {
  const new({required this.depth, required this.trail, required this.last, required this.isNew});

  /// Steps in from the root, which is 0.
  final int depth;

  /// For each level from the root's children down to this line's
  /// grandparent's children, whether the branch there carries on past this
  /// line: those are the lines drawn straight through it.
  final List<bool> trail;

  /// Whether this is the last line under its parent, where the branch stops.
  final bool last;

  /// Whether it is new ground broken by your latest lifer: the lifer
  /// itself, and the groups it was your first of.
  final bool isNew;
}

/// A group, or a run of groups with nothing else branching off.
final class GroupLine extends TreeLine {
  const new({
    required super.depth,
    required super.trail,
    required super.last,
    required super.isNew,
    required this.chain,
    required this.count,
    required this.key,
    required this.open,
    required this.collapsible,
  });

  /// The groups on this line, highest first. Empty for the root, Life.
  final List<TaxonRow> chain;

  /// Species of yours beneath it.
  final int count;

  /// What to collapse it by: the ID of the lowest group on the line.
  final String key;

  /// Whether the lines beneath it are showing.
  final bool open;

  final bool collapsible;

  bool get isRoot => chain.isEmpty;
}

/// A species at a tip of the tree.
final class SpeciesLine extends TreeLine {
  const new({
    required super.depth,
    required super.trail,
    required super.last,
    required super.isNew,
    required this.entry,
  });

  final LifeListEntry entry;
}
