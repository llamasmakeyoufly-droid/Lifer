import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:lifer/core/clock.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/sources/gbif/gbif_client.dart';
import 'package:lifer/data/sources/inaturalist/inat_client.dart';
import 'package:lifer/domain/licences.dart';
import 'package:lifer/domain/taxonomy.dart';

/// Caches taxa from iNaturalist in the database and keeps them fresh.
///
/// Screens watch the database; the `refresh…` methods fetch from the network
/// only when the cached copy is missing or older than [staleAfter].
class TaxonRepository {
  new(this._db, this._inat, this._gbif, {Now? now}) : _now = now ?? DateTime.now;

  final LiferDatabase _db;
  final INatClient _inat;
  final GbifClient _gbif;
  final Now _now;

  static const staleAfter = Duration(days: 30);

  // ---------------------------------------------------------------- reading

  Stream<TaxonRow?> watchTaxon(String id) =>
      (_db.select(_db.taxa)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<TaxonRow?> taxon(String id) =>
      (_db.select(_db.taxa)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<TaxonRow>> taxaByIds(Iterable<String> ids) =>
      (_db.select(_db.taxa)..where((t) => t.id.isIn(ids))).get();

  /// Cached ancestors from the root down to the parent.
  Stream<List<TaxonRow>> watchAncestors(String id) {
    final a = _db.taxonAncestors;
    final query = _db.select(a).join([innerJoin(_db.taxa, _db.taxa.id.equalsExp(a.ancestorId))])
      ..where(a.descendantId.equals(id) & a.depth.isBiggerThanValue(0))
      ..orderBy([OrderingTerm.desc(a.depth)]);
    return query.watch().map((rows) => [for (final row in rows) row.readTable(_db.taxa)]);
  }

  /// The cached ancestors of each of [ids] at [ranks], highest rank first,
  /// keyed by the ID they belong to. An ID with none cached is left out.
  Stream<Map<String, List<TaxonRow>>> watchLineages(Iterable<String> ids, Set<String> ranks) {
    final a = _db.taxonAncestors;
    final t = _db.taxa;
    final query = _db.select(a).join([innerJoin(t, t.id.equalsExp(a.ancestorId))])
      ..where(a.descendantId.isIn(ids) & a.depth.isBiggerThanValue(0) & t.rank.isIn(ranks))
      ..orderBy([OrderingTerm.desc(t.rankLevel)]);
    return query.watch().map((rows) {
      final lineages = <String, List<TaxonRow>>{};
      for (final row in rows) {
        (lineages[row.readTable(a).descendantId] ??= []).add(row.readTable(t));
      }
      return lineages;
    });
  }

  /// Cached active children of [id].
  Stream<List<TaxonRow>> watchChildren(String id) => _children(id).watch();

  Future<List<TaxonRow>> children(String id) => _children(id).get();

  SimpleSelectStatement<Taxa, TaxonRow> _children(String id) => _db.select(_db.taxa)
    ..where((t) => t.parentId.equals(id) & t.isActive.equals(true))
    ..orderBy([(t) => OrderingTerm.asc(t.scientificName)]);

  Stream<List<TaxonPhotoRow>> watchPhotos(String id) =>
      (_db.select(_db.taxonPhotos)
            ..where((p) => p.taxonId.equals(id))
            ..orderBy([(p) => OrderingTerm.asc(p.position)]))
          .watch();

  /// Other names for [id]: English or alternate common names, and names it
  /// matched in searches, such as former scientific names.
  Stream<List<TaxonNameRow>> watchNames(String id) =>
      (_db.select(_db.taxonNames)..where((n) => n.taxonId.equals(id))).watch();

  Stream<TaxonSummaryRow?> watchSummary(String id) =>
      (_db.select(_db.taxonSummaries)
            ..where((s) => s.taxonId.equals(id))
            ..limit(1))
          .watchSingleOrNull();

  Stream<List<ExternalIdRow>> watchExternalIds(String id) =>
      (_db.select(_db.externalIds)..where((e) => e.taxonId.equals(id))).watch();

  /// The kingdom-rank ancestor of [id], if cached.
  Future<TaxonRow?> kingdomOf(String id) {
    final a = _db.taxonAncestors;
    final query = _db.select(a).join([innerJoin(_db.taxa, _db.taxa.id.equalsExp(a.ancestorId))])
      ..where(a.descendantId.equals(id) & _db.taxa.rank.equals('kingdom'))
      ..limit(1);
    return query.map((row) => row.readTable(_db.taxa)).getSingleOrNull();
  }

  // ---------------------------------------------------------------- storing

  /// Stores API records, with their ancestors, names, photos and summaries.
  /// Returns the IDs of taxa whose position in the tree changed.
  Future<Set<String>> storeTaxa(Iterable<INatTaxon> taxa, {required NamePreferences names}) {
    return _db.transaction(() async {
      final moved = <String>{};
      final now = _now().millisecondsSinceEpoch;
      for (final taxon in taxa) {
        for (final ancestor in taxon.ancestors) {
          await _storeOne(ancestor, names, now, detailed: false);
        }
        if (await _storeOne(taxon, names, now, detailed: taxon.isDetailed)) {
          moved.add(TaxonIds.inat(taxon.id));
        }
        for (final child in taxon.children) {
          await _storeOne(child, names, now, detailed: false);
        }
      }
      return moved;
    });
  }

  /// Returns true when an already-cached taxon moved in the tree.
  Future<bool> _storeOne(
    INatTaxon t,
    NamePreferences names,
    int now, {
    required bool detailed,
  }) async {
    final id = TaxonIds.inat(t.id);
    final chain = t.ancestorIds;
    final parentId = chain.length >= 2
        ? TaxonIds.inat(chain[chain.length - 2])
        : (t.parentId == null ? null : TaxonIds.inat(t.parentId!));

    final existing = await taxon(id);
    final companion = TaxaCompanion(
      id: Value(id),
      source: const Value('inat'),
      sourceId: Value('${t.id}'),
      scientificName: Value(t.name),
      commonName: t.preferredCommonName == null
          ? const Value.absent()
          : Value(t.preferredCommonName),
      rank: Value(t.rank),
      rankLevel: Value(t.rankLevel),
      parentId: Value(parentId),
      iconicGroup: Value(t.iconicTaxonName),
      isActive: Value(t.isActive),
      successorIds: Value(
        t.currentSynonymousTaxonIds.isEmpty
            ? null
            : encodeIdList(t.currentSynonymousTaxonIds.map(TaxonIds.inat)),
      ),
      extinct: Value(t.extinct),
      iucnStatus: detailed ? Value(t.iucnStatus) : const Value.absent(),
      establishmentMeans: detailed ? Value(t.establishmentMeans) : const Value.absent(),
      observationsCount: Value(t.observationsCount),
      wikipediaUrl: Value(t.wikipediaUrl),
      fetchedAt: Value(now),
      detailsFetchedAt: detailed ? Value(now) : const Value.absent(),
      speciesTotal:
          existing?.speciesTotal == null &&
              t.completeSpeciesCount != null &&
              t.rankLevel > RankLevels.species
          ? Value(t.completeSpeciesCount)
          : const Value.absent(),
    );
    await _db.into(_db.taxa).insert(companion, onConflict: DoUpdate((_) => companion));

    final moved = await _writeAncestry(id, chain);

    Future<void> addName(String value, String kind, String locale, {bool preferred = false}) {
      return _db
          .into(_db.taxonNames)
          .insert(
            TaxonNamesCompanion.insert(
              taxonId: id,
              name: value,
              kind: kind,
              locale: Value(locale),
              isPreferred: Value(preferred),
              source: 'inat',
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }

    await addName(t.name, 'scientific', '', preferred: true);
    final common = t.preferredCommonName;
    if (common != null && common.isNotEmpty) {
      await addName(common, 'common', names.locale, preferred: true);
    }
    final english = t.englishCommonName;
    if (english != null && english.isNotEmpty && english != common) {
      await addName(english, 'common', 'en');
    }
    final matched = t.matchedTerm;
    if (matched != null && matched.isNotEmpty && matched != t.name && matched != common) {
      await addName(matched, 'alternate', '');
    }

    await _writePhotos(id, t, now, detailed: detailed);

    final summary = t.wikipediaSummary?.trim();
    if (summary != null && summary.isNotEmpty) {
      await _db
          .into(_db.taxonSummaries)
          .insertOnConflictUpdate(
            TaxonSummariesCompanion.insert(
              taxonId: id,
              locale: names.locale,
              body: summary,
              source: 'wikipedia',
              sourceUrl: Value(t.wikipediaUrl),
              license: 'CC BY-SA 4.0',
              fetchedAt: now,
            ),
          );
    }
    return existing != null && moved;
  }

  /// Rewrites the closure rows for [id]. Returns true if the ancestry changed.
  Future<bool> _writeAncestry(String id, List<int> chain) async {
    final a = _db.taxonAncestors;
    final previous =
        await (_db.select(a)
              ..where((row) => row.descendantId.equals(id))
              ..orderBy([(row) => OrderingTerm.desc(row.depth)]))
            .get();
    final next = [for (final ancestor in chain) TaxonIds.inat(ancestor)];
    final unchanged =
        previous.length == next.length &&
        [for (final row in previous) row.ancestorId].join('|') == next.join('|');
    if (unchanged) return false;

    await (_db.delete(a)..where((row) => row.descendantId.equals(id))).go();
    for (var i = 0; i < next.length; i++) {
      await _db
          .into(a)
          .insert(
            TaxonAncestorsCompanion.insert(
              ancestorId: next[i],
              descendantId: id,
              depth: next.length - 1 - i,
            ),
            mode: InsertMode.insertOrReplace,
          );
    }
    return previous.isNotEmpty;
  }

  Future<void> _writePhotos(String id, INatTaxon t, int now, {required bool detailed}) async {
    final candidates = detailed ? t.taxonPhotos : [?t.defaultPhoto];
    final allowed = [
      for (final photo in candidates)
        if (PhotoLicences.isAllowed(photo.licenseCode)) photo,
    ];
    final photos = _db.taxonPhotos;
    if (detailed) {
      await (_db.delete(photos)..where((p) => p.taxonId.equals(id))).go();
    } else {
      // A search result only carries the default photo: keep a fuller set.
      final count =
          await (_db.selectOnly(photos)
                ..addColumns([photos.photoId.count()])
                ..where(photos.taxonId.equals(id)))
              .map((row) => row.read(photos.photoId.count()) ?? 0)
              .getSingle();
      if (count > 0) return;
    }
    for (var i = 0; i < allowed.length; i++) {
      await _db
          .into(photos)
          .insert(_photo(id, allowed[i], i, now), mode: InsertMode.insertOrReplace);
    }
  }

  /// Stores [photo] as the default for [taxonId] when iNaturalist's default
  /// photo is one Lifer may not show (checklists look among its others).
  Future<void> storeFallbackPhoto(String taxonId, INatPhoto photo) async {
    if (!PhotoLicences.isAllowed(photo.licenseCode)) return;
    await _db
        .into(_db.taxonPhotos)
        .insert(
          _photo(taxonId, photo, 0, _now().millisecondsSinceEpoch),
          mode: InsertMode.insertOrReplace,
        );
  }

  static TaxonPhotosCompanion _photo(String taxonId, INatPhoto photo, int position, int now) =>
      TaxonPhotosCompanion.insert(
        taxonId: taxonId,
        photoId: 'inat-photo:${photo.id}',
        position: Value(position),
        urlSquare: Value(photo.squareUrl),
        urlMedium: Value(photo.mediumUrl),
        urlLarge: Value(photo.largeUrl),
        license: photo.licenseCode!.toLowerCase(),
        attribution: photo.attribution,
        source: 'inat',
        sourceUrl: Value(photo.pageUrl),
        fetchedAt: now,
      );

  // --------------------------------------------------------------- fetching

  bool _isFresh(int? fetchedAtMs) =>
      fetchedAtMs != null &&
      _now().difference(DateTime.fromMillisecondsSinceEpoch(fetchedAtMs)) < staleAfter;

  /// Marks every cached record out of date, so that each is fetched again,
  /// with names in your new region and language, the next time it is shown.
  Future<void> markNamesStale() => _db
      .update(_db.taxa)
      .write(const TaxaCompanion(detailsFetchedAt: Value(null), childrenFetchedAt: Value(null)));

  /// Fetches the full record (photos, ancestors, summary) unless fresh.
  Future<void> refreshDetails(
    String id, {
    required NamePreferences names,
    bool force = false,
  }) async {
    final inatId = TaxonIds.inatIdOf(id);
    if (inatId == null) return;
    final row = await taxon(id);
    if (!force && _isFresh(row?.detailsFetchedAt)) return;
    await storeTaxa(await _inat.taxa([inatId], names: names), names: names);
  }

  /// Fetches full records for many taxa at once (30 per request).
  Future<List<INatTaxon>> fetchMany(Iterable<String> ids, {required NamePreferences names}) async {
    final inatIds = [for (final id in ids) ?TaxonIds.inatIdOf(id)];
    if (inatIds.isEmpty) return const [];
    return await _inat.taxa(inatIds, names: names);
  }

  /// Lists the children of [id] unless they were listed recently.
  Future<void> refreshChildren(
    String id, {
    required NamePreferences names,
    bool force = false,
  }) async {
    final inatId = TaxonIds.inatIdOf(id);
    if (inatId == null) return;
    if (id == TaxonIds.life) await _ensureLifeRow();
    final row = await taxon(id);
    if (!force && _isFresh(row?.childrenFetchedAt)) return;
    final children = await _inat.children(inatId, names: names);
    await storeTaxa(children, names: names);
    await (_db.update(_db.taxa)..where((t) => t.id.equals(id))).write(
      TaxaCompanion(childrenFetchedAt: Value(_now().millisecondsSinceEpoch)),
    );
  }

  /// Fetches how many species iNaturalist has beneath [id] unless known.
  Future<void> refreshSpeciesTotal(String id) async {
    final inatId = TaxonIds.inatIdOf(id);
    final row = await taxon(id);
    if (inatId == null || row == null || row.isSpeciesOrBelow) return;
    if (row.speciesTotal != null &&
        (row.speciesTotalFetchedAt == null || _isFresh(row.speciesTotalFetchedAt))) {
      return;
    }
    final total = await _inat.speciesCount(inatId);
    await (_db.update(_db.taxa)..where((t) => t.id.equals(id))).write(
      TaxaCompanion(
        speciesTotal: Value(total),
        speciesTotalFetchedAt: Value(_now().millisecondsSinceEpoch),
      ),
    );
  }

  /// Finds the Catalogue of Life ID for a species, unless already checked.
  Future<void> refreshColId(String id) async {
    final row = await taxon(id);
    if (row == null || !row.isSpeciesOrBelow) return;
    final existing = await (_db.select(
      _db.externalIds,
    )..where((e) => e.taxonId.equals(id) & e.system.equals('col'))).getSingleOrNull();
    if (existing != null && _isFresh(existing.checkedAt)) return;
    final kingdom = await kingdomOf(id);
    final match = await _gbif.matchCol(
      scientificName: row.scientificName,
      kingdom: kingdom?.scientificName,
      rank: row.rank,
    );
    final now = _now().millisecondsSinceEpoch;
    final accepted = match == null
        ? null
        : match.synonym
        ? match.acceptedName
        : match.name;
    await _db
        .into(_db.externalIds)
        .insertOnConflictUpdate(
          ExternalIdsCompanion.insert(
            taxonId: id,
            system: 'col',
            value: match?.storedId ?? '',
            acceptedName: Value(accepted == row.scientificName ? null : accepted),
            matchType: Value(match?.matchType ?? 'NONE'),
            checkedAt: now,
          ),
        );
    if (match != null &&
        !match.synonym &&
        match.name == row.scientificName &&
        match.authorship != null) {
      await (_db.update(
        _db.taxa,
      )..where((t) => t.id.equals(id))).write(TaxaCompanion(authority: Value(match.authorship)));
    }
  }

  /// Research-grade records of species [id] in each month of the year,
  /// January first, in the iNaturalist place [placeId], or everywhere when it
  /// is null. Kept for [staleAfter]; offline, an older copy is better than
  /// none. Null when Lifer has never been able to fetch them.
  Future<List<int>?> placeMonths(String id, int? placeId) async {
    final inatId = (await taxon(id))?.inatId;
    if (inatId == null) return null;
    // Everywhere is stored as place 0, which iNaturalist does not use.
    final key = placeId ?? 0;
    final cached = await (_db.select(
      _db.placeMonths,
    )..where((m) => m.placeId.equals(key) & m.taxonId.equals(id))).getSingleOrNull();
    final kept = cached == null
        ? null
        : [for (final count in jsonDecode(cached.counts) as List<dynamic>) (count as num).toInt()];
    if (cached != null && _isFresh(cached.fetchedAt)) return kept;
    try {
      final counts = await _inat.monthCounts(taxonId: inatId, placeId: placeId);
      await _db
          .into(_db.placeMonths)
          .insertOnConflictUpdate(
            PlaceMonthsCompanion.insert(
              placeId: key,
              taxonId: id,
              counts: jsonEncode(counts),
              fetchedAt: _now().millisecondsSinceEpoch,
            ),
          );
      return counts;
    } on DioException {
      return kept;
    }
  }

  Future<void> _ensureLifeRow() {
    return _db
        .into(_db.taxa)
        .insert(
          TaxaCompanion.insert(
            id: TaxonIds.life,
            source: 'inat',
            sourceId: '48460',
            scientificName: 'Life',
            rank: 'stateofmatter',
            rankLevel: 100,
            fetchedAt: _now().millisecondsSinceEpoch,
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }
}
