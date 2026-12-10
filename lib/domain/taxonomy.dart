import 'dart:convert';
import 'dart:math' as math;

import 'package:lifer/data/db/database.dart';
import 'package:lifer/domain/life_group.dart';

/// Lifer taxon IDs are namespaced by source: `inat:12716`.
abstract final class TaxonIds {
  static const inatPrefix = 'inat:';

  /// The iNaturalist root, "Life".
  static const life = 'inat:48460';

  static String inat(int id) => '$inatPrefix$id';

  /// The iNaturalist ID inside a Lifer taxon ID, or null for other sources.
  static int? inatIdOf(String taxonId) =>
      taxonId.startsWith(inatPrefix) ? int.tryParse(taxonId.substring(inatPrefix.length)) : null;
}

/// Rank levels on iNaturalist's scale.
abstract final class RankLevels {
  static const subspecies = 5.0;
  static const species = 10.0;
  static const genus = 20.0;
  static const family = 30.0;
  static const order = 40.0;
  static const classLevel = 50.0;
  static const phylum = 60.0;
  static const kingdom = 70.0;
}

/// The ranks shown by default on the species page; the rest sit behind
/// "Show all levels".
const mainRanks = {'kingdom', 'phylum', 'class', 'order', 'family', 'genus', 'species'};

/// The levels your own tree branches at, and the groups a lifer can be your
/// first of: the ones people name, such as birds, perching birds, thrushes.
const treeRanks = {'kingdom', 'class', 'order', 'family'};

/// Species seen beneath each taxon of [line], a lineage from its highest
/// rank down, by the counts in [seen]. A rank never shows fewer than a rank
/// beneath it, even while part of a cached classification is out of date.
List<int> seenAlong(List<TaxonRow> line, Map<String, int> seen) {
  final counts = [for (final taxon in line) seen[taxon.id] ?? 0];
  for (var i = counts.length - 2; i >= 0; i--) {
    counts[i] = math.max(counts[i], counts[i + 1]);
  }
  return counts;
}

extension TaxonRowX on TaxonRow {
  /// Scientific names are italic from genus down; family and above stay upright.
  bool get isItalic => rankLevel <= RankLevels.genus;

  /// Species, subspecies and other ranks at or below species.
  bool get isSpeciesOrBelow => rankLevel <= RankLevels.species;

  int? get inatId => TaxonIds.inatIdOf(id);

  /// Replacement taxa when this one is inactive.
  List<String> get successors => decodeIdList(successorIds);

  /// The name to show first: the common name when there is one.
  String get displayName =>
      commonName == null || commonName!.isEmpty ? scientificName : capitaliseFirst(commonName!);

  bool get hasCommonName => commonName != null && commonName!.isNotEmpty;

  /// The everyday group (birds, insects, plants…) from the iconic taxon.
  LifeGroup get group => LifeGroup.of(iconicGroup);
}

/// "subspecies" → "Subspecies", "genushybrid" → "Genus hybrid".
String rankLabel(String rank) => switch (rank) {
  'stateofmatter' => 'Life',
  'genushybrid' => 'Genus hybrid',
  'infrahybrid' => 'Infrahybrid',
  'zoosection' => 'Zoosection',
  'zoosubsection' => 'Zoosubsection',
  _ => capitaliseFirst(rank),
};

/// Encodes taxon IDs for a JSON text column.
String encodeIdList(Iterable<String> ids) => jsonEncode(ids.toList());

List<String> decodeIdList(String? json) {
  if (json == null || json.isEmpty) return const [];
  final decoded = jsonDecode(json);
  return decoded is List ? [for (final id in decoded) '$id'] : const [];
}

/// "protozoans" → "Protozoans". iNaturalist names are sometimes lower case.
String capitaliseFirst(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
