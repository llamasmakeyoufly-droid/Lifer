import 'dart:math' as math;

/// What the ranker needs to know about one search result.
class RankFacts {
  const new({
    required this.scientificName,
    required this.rankLevel,
    this.commonName,
    this.matchedName,
    this.observations,
    this.seen = false,
    this.localRecords,
    this.isActive = true,
  });

  final String scientificName;
  final String? commonName;

  /// The name that matched, which may be a former or other name.
  final String? matchedName;
  final double rankLevel;

  /// iNaturalist observations worldwide: a popularity signal.
  final int? observations;

  /// Already on your list or in your sightings.
  final bool seen;

  /// Records in the places of your checklists.
  final int? localRecords;
  final bool isActive;
}

/// How well a search query matches a name.
enum MatchQuality { none, prefix, word, exact }

/// Lower-cases and strips common diacritics so "Bewick" matches "Béwick".
String normaliseForSearch(String text) {
  const from = 'àáâãäåçèéêëìíîïñòóôõöùúûüýÿæœ';
  const to = 'aaaaaaceeeeiiiinooooouuuuyyæœ';
  final lower = text.toLowerCase();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    final index = from.indexOf(char);
    buffer.write(index < 0 ? char : to[index]);
  }
  return buffer.toString();
}

final _wordSplit = RegExp("[^a-z0-9æœ']+");

MatchQuality matchQuality(String query, String? name) {
  if (name == null || name.isEmpty) return MatchQuality.none;
  final q = normaliseForSearch(query).trim();
  final n = normaliseForSearch(name).trim();
  if (q.isEmpty) return MatchQuality.none;
  if (n == q) return MatchQuality.exact;
  final queryWords = q.split(_wordSplit).where((w) => w.isNotEmpty).toList();
  final nameWords = n.split(_wordSplit).where((w) => w.isNotEmpty).toList();
  if (queryWords.isEmpty) return MatchQuality.none;
  // Every query word must match a word of the name, in any order.
  var allWhole = true;
  for (final word in queryWords) {
    if (nameWords.contains(word)) continue;
    allWhole = false;
    if (!nameWords.any((n) => n.startsWith(word))) return MatchQuality.none;
  }
  return allWhole ? MatchQuality.word : MatchQuality.prefix;
}

/// Orders search results (docs/03-architecture.md, "Search"):
/// exact name first, then species recorded around you, then ones you have
/// seen, then how well the words match, then species rank, then popularity.
List<T> rankSearchResults<T>(String query, Iterable<T> items, RankFacts Function(T item) facts) {
  final scored = [for (final item in items) (item: item, key: _sortKey(query, facts(item)))]
    ..sort((a, b) {
      for (var i = 0; i < a.key.length; i++) {
        final c = b.key[i].compareTo(a.key[i]);
        if (c != 0) return c;
      }
      return 0;
    });
  return [for (final s in scored) s.item];
}

List<num> _sortKey(String query, RankFacts f) {
  final best = [
    matchQuality(query, f.commonName),
    matchQuality(query, f.scientificName),
    matchQuality(query, f.matchedName),
  ].reduce((a, b) => a.index >= b.index ? a : b);
  final exactOnPrimaryName =
      matchQuality(query, f.commonName) == MatchQuality.exact ||
      matchQuality(query, f.scientificName) == MatchQuality.exact;
  return [
    if (f.isActive) 1 else 0,
    if (exactOnPrimaryName) 1 else 0,
    math.log((f.localRecords ?? 0) + 1),
    if (f.seen) 1 else 0,
    best.index,
    if (f.rankLevel <= 10) 1 else 0,
    f.observations ?? 0,
  ];
}
