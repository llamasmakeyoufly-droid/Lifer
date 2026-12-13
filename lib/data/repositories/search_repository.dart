import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/taxon_repository.dart';
import 'package:lifer/data/sources/inaturalist/inat_client.dart';
import 'package:lifer/domain/search_ranking.dart';
import 'package:lifer/domain/taxonomy.dart';

/// One search result, ready to show.
class SearchResult {
  const new({
    required this.taxon,
    this.photo,
    this.matchedName,
    this.seen = false,
    this.localRecords,
  });

  final TaxonRow taxon;
  final TaxonPhotoRow? photo;

  /// The name that matched when it is not the shown one (e.g. a former name).
  final String? matchedName;
  final bool seen;
  final int? localRecords;

  RankFacts get facts => RankFacts(
    scientificName: taxon.scientificName,
    commonName: taxon.commonName,
    matchedName: matchedName,
    rankLevel: taxon.rankLevel,
    observations: taxon.observationsCount,
    seen: seen,
    localRecords: localRecords,
    isActive: taxon.isActive,
  );
}

/// Search: local names first (instant, offline), then iNaturalist.
class SearchRepository {
  new(this._db, this._inat, this._taxa);

  final LiferDatabase _db;
  final INatClient _inat;
  final TaxonRepository _taxa;

  /// Turns typed text into an FTS5 prefix query: `eurasian wre` →
  /// `"eurasian"* "wre"*`. Returns null when there is nothing to search.
  static String? ftsQuery(String text) {
    final words = text
        .split(RegExp(r'\s+'))
        .map((w) => w.replaceAll('"', '').trim())
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return null;
    return words.map((w) => '"$w"*').join(' ');
  }

  /// Searches every name already in the database.
  Future<List<SearchResult>> searchLocal(String text, {int limit = 30}) async {
    final query = ftsQuery(text);
    if (query == null) return const [];
    final hits = await _db.searchNames(query: query, max: 200).get();
    final matchedByTaxon = <String, String>{};
    for (final hit in hits) {
      matchedByTaxon.putIfAbsent(hit.taxonId, () => hit.name);
      if (matchedByTaxon.length >= limit) break;
    }
    return await _results(matchedByTaxon);
  }

  /// Searches iNaturalist, caches what comes back and returns it.
  Future<List<SearchResult>> searchRemote(
    String text, {
    required NamePreferences names,
    CancelToken? cancelToken,
  }) async {
    final remote = await _inat.autocomplete(text.trim(), names: names, cancelToken: cancelToken);
    await _taxa.storeTaxa(remote, names: names);
    return await _results({
      for (final taxon in remote) TaxonIds.inat(taxon.id): taxon.matchedTerm ?? taxon.name,
    });
  }

  /// Merges local and remote results (remote wins for freshness) and ranks
  /// them.
  static List<SearchResult> merge(
    String text,
    List<SearchResult> local,
    List<SearchResult> remote,
  ) {
    final byId = <String, SearchResult>{
      for (final result in local) result.taxon.id: result,
      for (final result in remote) result.taxon.id: result,
    };
    return rankSearchResults(text, byId.values, (r) => r.facts);
  }

  Future<List<SearchResult>> _results(Map<String, String> matchedByTaxon) async {
    if (matchedByTaxon.isEmpty) return const [];
    final ids = matchedByTaxon.keys.toList();
    final taxa = {for (final t in await _taxa.taxaByIds(ids)) t.id: t};
    final photos = {
      for (final p in await (_db.select(
        _db.taxonPhotos,
      )..where((p) => p.taxonId.isIn(ids) & p.position.equals(0))).get())
        p.taxonId: p,
    };
    final seen = await _seenAmong(ids);
    final local = await _localRecords(ids);
    return [
      for (final id in ids)
        if (taxa[id] case final taxon?)
          SearchResult(
            taxon: taxon,
            photo: photos[id],
            matchedName: _matchedIfDifferent(matchedByTaxon[id], taxon),
            seen: seen.contains(id),
            localRecords: local[id],
          ),
    ];
  }

  static String? _matchedIfDifferent(String? matched, TaxonRow taxon) {
    if (matched == null) return null;
    final m = matched.toLowerCase();
    if (m == taxon.scientificName.toLowerCase() || m == (taxon.commonName ?? '').toLowerCase()) {
      return null;
    }
    return matched;
  }

  /// Taxa among [ids] that you have a sighting of, at or beneath them.
  Future<Set<String>> _seenAmong(List<String> ids) async {
    final s = _db.sightings;
    final a = _db.taxonAncestors;
    final query = _db.selectOnly(a, distinct: true)
      ..addColumns([a.ancestorId])
      ..join([innerJoin(s, s.taxonId.equalsExp(a.descendantId), useColumns: false)])
      ..where(a.ancestorId.isIn(ids) & s.deletedAt.isNull());
    return (await query.map((row) => row.read(a.ancestorId)!).get()).toSet();
  }

  /// Records of each of [ids] in the places of your checklists (the most in
  /// any one), so species around you rank first.
  Future<Map<String, int>> _localRecords(List<String> ids) async {
    final m = _db.checklistSpecies;
    final rows = await (_db.select(m)..where((row) => row.taxonId.isIn(ids))).get();
    final counts = <String, int>{};
    for (final row in rows) {
      final known = counts[row.taxonId];
      if (known == null || row.recordCount > known) counts[row.taxonId] = row.recordCount;
    }
    return counts;
  }
}
