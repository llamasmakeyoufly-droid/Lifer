/// What happened to a taxon your sightings point at.
enum ChangeKind {
  /// Replaced by exactly one taxon: applied automatically.
  swap,

  /// Replaced by several taxa: you choose.
  split,

  /// Several of your taxa now share one successor: applied automatically.
  merge,

  /// Moved to a different place in the tree: counts may shift.
  reclassified,

  /// Retired with no successor: you decide what to do.
  deactivated;

  /// Whether Lifer applies the change without asking.
  bool get isAutomatic => this == swap || this == merge || this == reclassified;

  static ChangeKind parse(String value) =>
      ChangeKind.values.firstWhere((k) => k.name == value, orElse: () => ChangeKind.deactivated);
}

enum ChangeStatus {
  applied,
  needsReview,
  resolved,
  dismissed;

  String get storage => switch (this) {
    applied => 'applied',
    needsReview => 'needs_review',
    resolved => 'resolved',
    dismissed => 'dismissed',
  };

  static ChangeStatus parse(String value) =>
      ChangeStatus.values.firstWhere((s) => s.storage == value, orElse: () => ChangeStatus.applied);
}

/// The refreshed state of one taxon.
class RefreshedTaxon {
  const new({required this.id, required this.isActive, this.successorIds = const []});

  final String id;
  final bool isActive;

  /// `current_synonymous_taxon_ids`, as Lifer IDs.
  final List<String> successorIds;
}

class DetectedChange {
  const new(this.kind, this.oldTaxonId, this.newTaxonIds);

  final ChangeKind kind;
  final String oldTaxonId;
  final List<String> newTaxonIds;

  @override
  String toString() => 'DetectedChange(${kind.name}, $oldTaxonId → $newTaxonIds)';
}

/// Classifies refreshed records (docs/05-data-model.md, "Taxonomy changes").
///
/// [moved] holds active taxa whose ancestry changed.
List<DetectedChange> detectChanges(
  Iterable<RefreshedTaxon> refreshed, {
  Set<String> moved = const {},
}) {
  final changes = <DetectedChange>[];
  final bySuccessor = <String, List<String>>{};
  for (final taxon in refreshed) {
    if (taxon.isActive) {
      if (moved.contains(taxon.id)) {
        changes.add(DetectedChange(ChangeKind.reclassified, taxon.id, const []));
      }
      continue;
    }
    final successors = taxon.successorIds.where((s) => s != taxon.id).toSet().toList();
    switch (successors.length) {
      case 0:
        changes.add(DetectedChange(ChangeKind.deactivated, taxon.id, const []));
      case 1:
        bySuccessor.putIfAbsent(successors.single, () => []).add(taxon.id);
      default:
        changes.add(DetectedChange(ChangeKind.split, taxon.id, successors));
    }
  }
  for (final MapEntry(key: successor, value: olds) in bySuccessor.entries) {
    final kind = olds.length > 1 ? ChangeKind.merge : ChangeKind.swap;
    for (final old in olds) {
      changes.add(DetectedChange(kind, old, [successor]));
    }
  }
  return changes;
}
