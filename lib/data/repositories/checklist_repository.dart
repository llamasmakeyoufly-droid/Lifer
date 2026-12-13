import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:lifer/core/clock.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/data/repositories/taxon_repository.dart';
import 'package:lifer/data/sources/inaturalist/inat_client.dart';
import 'package:lifer/domain/checklist_groups.dart';
import 'package:lifer/domain/geo_area.dart';
import 'package:lifer/domain/licences.dart';
import 'package:lifer/domain/settings.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:uuid/uuid.dart';

/// What a checklist download is doing.
enum ChecklistStage {
  /// Downloading the species, a page at a time.
  species,

  /// Downloading which species are introduced, and this month's records.
  details,

  /// Saving the list.
  saving,

  /// Finding openly licensed photos for species whose usual photo is not.
  photos,
}

/// Progress of a checklist download.
class ChecklistProgress {
  const new(this.stage, {this.done = 0, this.total = 0});

  final ChecklistStage stage;
  final int done;
  final int total;

  /// From 0 to 1, or null when the size is not known yet.
  double? get fraction => total <= 0 ? null : (done / total).clamp(0, 1).toDouble();
}

/// One species on a checklist, with what you have seen.
class ChecklistEntry {
  const new({
    required this.species,
    required this.taxon,
    this.photo,
    this.family,
    this.seenHere = false,
    this.onLifeList = false,
    this.inSeason = false,
  });

  /// Its records, status and establishment in the checklist's place.
  final ChecklistSpeciesRow species;
  final TaxonRow taxon;
  final TaxonPhotoRow? photo;
  final TaxonRow? family;

  /// You have a counting sighting of it in the place: ticked off on a
  /// checklist of the place (or of a place within it), or recorded with
  /// coordinates inside its boundary.
  final bool seenHere;

  /// You have a counting sighting of it anywhere.
  final bool onLifeList;

  /// Often recorded here in the checklist's season month.
  final bool inSeason;

  String get id => taxon.id;
  int get records => species.recordCount;
  bool get introduced => species.establishment == 'introduced';
  bool get endemic => species.establishment == 'endemic';

  /// Near threatened or worse on the IUCN scale, worldwide or in a place
  /// containing the checklist's ([statusPlace]).
  int? get statusLevel => species.statusIucn;

  /// Where [statusLevel] applies, such as "Europe"; null worldwide.
  String? get statusPlace => species.statusPlace;
}

/// A checklist with its species and what you have seen of them.
class ChecklistView {
  const new({required this.checklist, required this.entries});

  final ChecklistRow checklist;

  /// Commonest first. Hybrids are left out unless they count.
  final List<ChecklistEntry> entries;

  int get total => entries.length;
  int get seenHere => entries.where((e) => e.seenHere).length;
  int get onLifeList => entries.where((e) => e.onLifeList).length;
  int get inSeason => entries.where((e) => e.inSeason).length;
  bool get hasFamilies => entries.any((e) => e.family != null);
}

/// A checklist's numbers, for the list of checklists.
class ChecklistSummary {
  const new({
    required this.checklist,
    required this.total,
    required this.seenHere,
    required this.onLifeList,
    this.cover,
  });

  final ChecklistRow checklist;
  final int total;
  final int seenHere;
  final int onLifeList;

  /// A photo of its commonest species that has one.
  final TaxonPhotoRow? cover;

  bool get isBuilt => checklist.builtAt != null;
}

/// What unticking did.
class UntickResult {
  const new({required this.removed, required this.remaining});

  /// Sightings ticked off in the place, now deleted (restore them to undo).
  final List<String> removed;

  /// Other sightings that still place the species here, such as ones
  /// recorded with coordinates inside the boundary. Most recent first.
  final List<String> remaining;
}

/// Checklists: the species recorded in a place for one group, downloaded
/// from iNaturalist research-grade records, with what you have seen there.
/// Ticking a species off logs a sighting, so it joins your life list.
class ChecklistRepository {
  new(this._db, this._inat, this._taxa, this._sightings, {Now? now, String Function()? newId})
    : _now = now ?? DateTime.now,
      _newId = newId ?? const Uuid().v7;

  final LiferDatabase _db;
  final INatClient _inat;
  final TaxonRepository _taxa;
  final SightingRepository _sightings;
  final Now _now;
  final String Function() _newId;

  /// A species is introduced when at least this share of its records are
  /// marked introduced where they were made (and the place lists nothing).
  static const introducedShare = 0.5;

  /// A species is in season when its share of records in the month is at
  /// least this fraction of the share for the whole list, which allows for
  /// how many people go out recording in each month.
  static const seasonRatio = 0.25;

  /// Photo searches per download, for lists where many species' usual photo
  /// cannot be shown; the rest are found when the list is opened again.
  static const photoSearchLimit = 300;

  final _areas = <String, (int, GeoArea?)>{};

  // ---------------------------------------------------------------- reading

  /// Every checklist, newest first.
  Stream<List<ChecklistRow>> watchAll() =>
      (_db.select(_db.checklists)..orderBy([(c) => OrderingTerm.desc(c.createdAt)])).watch();

  Stream<ChecklistRow?> watch(String id) =>
      (_db.select(_db.checklists)..where((c) => c.id.equals(id))).watchSingleOrNull();

  Future<ChecklistRow?> checklist(String id) =>
      (_db.select(_db.checklists)..where((c) => c.id.equals(id))).getSingleOrNull();

  /// What your checklists of the place [placeId] say about species
  /// [taxonId]: the place's name, and the species' line on one of them, when
  /// one holds it. Null when you have no checklist of the place.
  Future<({String placeName, ChecklistSpeciesRow? species})?> speciesInPlace(
    String taxonId,
    int placeId,
  ) async {
    final c = _db.checklists;
    final cs = _db.checklistSpecies;
    final query =
        _db.select(c).join([
            leftOuterJoin(cs, cs.checklistId.equalsExp(c.id) & cs.taxonId.equals(taxonId)),
          ])
          ..where(c.placeId.equals(placeId))
          // A checklist holding the species first: SQLite sorts nulls last here.
          ..orderBy([OrderingTerm.desc(cs.recordCount)])
          ..limit(1);
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return (placeName: row.readTable(c).placeName, species: row.readTableOrNull(cs));
  }

  /// The checklist with its species, updated as you tick species off, log
  /// sightings or photos arrive.
  Stream<ChecklistView?> watchView(String id, CountingRules rules) => _watch({
    _db.checklists,
    _db.checklistSpecies,
    _db.taxa,
    _db.taxonPhotos,
    _db.taxonAncestors,
    _db.sightings,
    _db.sightingPlaces,
  }, () => _view(id, rules));

  /// Every checklist with its numbers, newest first.
  Stream<List<ChecklistSummary>> watchSummaries(CountingRules rules) => _watch({
    _db.checklists,
    _db.checklistSpecies,
    _db.taxa,
    _db.taxonPhotos,
    _db.taxonAncestors,
    _db.sightings,
    _db.sightingPlaces,
  }, () => _summaries(rules));

  /// Emits [load] now and again after each change to [tables]. Changes that
  /// arrive while loading are folded into one more load.
  Stream<T> _watch<T>(
    Set<ResultSetImplementation<dynamic, dynamic>> tables,
    Future<T> Function() load,
  ) {
    late final StreamController<T> controller;
    StreamSubscription<Set<TableUpdate>>? updates;
    var loading = false;
    var dirty = false;

    Future<void> reload() async {
      if (loading) {
        dirty = true;
        return;
      }
      loading = true;
      try {
        do {
          dirty = false;
          final value = await load();
          if (!controller.isClosed) controller.add(value);
        } while (dirty && !controller.isClosed);
      } on Object catch (error, stack) {
        if (!controller.isClosed) controller.addError(error, stack);
      } finally {
        loading = false;
      }
    }

    controller = StreamController<T>(
      onListen: () {
        updates = _db
            .tableUpdates(TableUpdateQuery.onAllTables(tables))
            .listen((_) => unawaited(reload()));
        unawaited(reload());
      },
      onCancel: () => updates?.cancel(),
    );
    return controller.stream;
  }

  Future<ChecklistView?> _view(String id, CountingRules rules) async {
    final checklist = await this.checklist(id);
    if (checklist == null) return null;
    final rows = await _db.checklistEntries(checklistId: id).get();
    final families = {
      for (final row in await _db.checklistFamilies(checklistId: id).get()) row.speciesId: row.f,
    };
    final seen = await _seen(checklist, rules);

    final seasonRecords = checklist.seasonRecords;
    final listShare = seasonRecords == null || checklist.recordCount == 0
        ? null
        : seasonRecords / checklist.recordCount;
    bool inSeason(ChecklistSpeciesRow species) {
      if (listShare == null || species.seasonRecords == 0 || species.recordCount == 0) {
        return false;
      }
      return species.seasonRecords / species.recordCount >= seasonRatio * listShare;
    }

    return ChecklistView(
      checklist: checklist,
      entries: [
        for (final row in rows)
          if (rules.countHybrids || row.t.rank != 'hybrid')
            ChecklistEntry(
              species: row.cs,
              taxon: row.t,
              photo: row.p,
              family: families[row.t.id],
              seenHere: seen.here.contains(row.t.id),
              onLifeList: seen.anywhere.contains(row.t.id),
              inSeason: inSeason(row.cs),
            ),
      ],
    );
  }

  Future<List<ChecklistSummary>> _summaries(CountingRules rules) async {
    final checklists = await (_db.select(
      _db.checklists,
    )..orderBy([(c) => OrderingTerm.desc(c.createdAt)])).get();
    final totals = {
      for (final row in await _db.checklistTotals(countHybrids: rules.countHybrids).get())
        row.checklistId: row.total,
    };
    return [
      for (final checklist in checklists)
        await _summary(checklist, totals[checklist.id] ?? 0, rules),
    ];
  }

  Future<ChecklistSummary> _summary(ChecklistRow checklist, int total, CountingRules rules) async {
    final seen = await _seen(checklist, rules);
    final cs = _db.checklistSpecies;
    final p = _db.taxonPhotos;
    final cover =
        await (_db.select(p).join([
                innerJoin(cs, cs.taxonId.equalsExp(p.taxonId), useColumns: false),
              ])
              ..where(cs.checklistId.equals(checklist.id) & p.position.equals(0))
              ..orderBy([OrderingTerm.desc(cs.recordCount)])
              ..limit(1))
            .map((row) => row.readTable(p))
            .getSingleOrNull();
    return ChecklistSummary(
      checklist: checklist,
      total: total,
      seenHere: seen.here.length,
      onLifeList: seen.anywhere.length,
      cover: cover,
    );
  }

  /// Species of the checklist you have seen in its place, and anywhere.
  Future<({Set<String> here, Set<String> anywhere})> _seen(
    ChecklistRow checklist,
    CountingRules rules,
  ) async {
    final rows = await _db
        .checklistSightings(
          checklistId: checklist.id,
          placeId: checklist.placeId,
          countHeard: rules.countHeardOnly,
          countCaptive: rules.countCaptive,
          countHybrids: rules.countHybrids,
        )
        .get();
    final area = _area(checklist);
    final here = <String>{};
    final anywhere = <String>{};
    for (final row in rows) {
      anywhere.add(row.speciesId);
      if (row.tickedHere || _inside(area, row.latitude, row.longitude)) here.add(row.speciesId);
    }
    return (here: here, anywhere: anywhere);
  }

  static bool _inside(GeoArea? area, double? latitude, double? longitude) =>
      area != null && latitude != null && longitude != null && area.contains(latitude, longitude);

  /// The checklist's boundary, parsed once per version of the row.
  GeoArea? _area(ChecklistRow checklist) {
    final cached = _areas[checklist.id];
    if (cached != null && cached.$1 == checklist.updatedAt) return cached.$2;
    final area = GeoArea.fromGeoJson(checklist.area);
    _areas[checklist.id] = (checklist.updatedAt, area);
    return area;
  }

  // ----------------------------------------------------------------- places

  /// The places you are in, from iNaturalist: standard places (county,
  /// region, country…) smallest first, then up to [communityLimit] places
  /// drawn by the community, such as nature reserves and vice-counties,
  /// smaller than the country. Looks further afield where nothing has been
  /// recorded close by.
  Future<List<INatPlace>> placesAround(
    double latitude,
    double longitude, {
    int communityLimit = 6,
  }) async {
    var places = const <INatPlace>[];
    for (final radiusKm in const [1, 10, 50]) {
      places = await _inat.placesAround(latitude, longitude, radiusKm: radiusKm);
      if (places.isNotEmpty) break;
    }
    double size(INatPlace place) => place.bboxArea ?? double.infinity;
    int bySize(INatPlace a, INatPlace b) => size(a).compareTo(size(b));
    final standard = places.where((p) => !p.isCommunity).toList()..sort(bySize);
    // Community places the size of a country or larger mostly repeat the
    // standard ones ("Europe (incl. oceans)").
    final country = standard.where((p) => p.adminLevel == 0).firstOrNull;
    final community = places
        .where((p) => p.isCommunity && (country == null || size(p) < size(country)))
        .toList();
    return [...standard, ...(community..sort(bySize)).take(communityLimit)];
  }

  /// Places whose names match [query]; places within [nearPlaceId] (your
  /// region) first.
  Future<List<INatPlace>> searchPlaces(
    String query, {
    int? nearPlaceId,
    CancelToken? cancelToken,
  }) async {
    final places = await _inat.places(query, cancelToken: cancelToken);
    if (nearPlaceId == null) return places;
    final near = [
      for (final place in places)
        if (place.ancestorPlaceIds.contains(nearPlaceId)) place,
    ];
    return [...near, ...places.where((place) => !near.contains(place))];
  }

  /// How many species a checklist of [group] in [place] would have.
  Future<int> previewTotal(INatPlace place, ChecklistGroup group) => _inat.speciesTotal(
    placeId: place.id,
    taxonId: group.taxonId,
    withoutTaxonId: group.withoutTaxonId,
  );

  /// "Birds of Norfolk".
  static String defaultName(ChecklistGroup group, INatPlace place) =>
      '${group.label} of ${place.name}';

  /// ",97391,6857,6858,30379,": every place it lies within, and itself, so
  /// that `LIKE '%,6857,%'` finds the places within the United Kingdom.
  static String ancestryOf(List<int> placeIds) => ',${placeIds.join(',')},';

  // ---------------------------------------------------------------- writing

  /// Makes a checklist and downloads the place's boundary and its species.
  /// If the download fails, the checklist is removed again and the error is
  /// rethrown.
  Future<String> create({
    required INatPlace place,
    required ChecklistGroup group,
    required NamePreferences names,
    String? name,
    void Function(ChecklistProgress progress)? onProgress,
  }) async {
    final id = await add(place: place, group: group, name: name);
    try {
      await download(id, names: names, onProgress: onProgress);
    } on Object {
      await delete(id);
      rethrow;
    }
    return id;
  }

  /// Saves a checklist of [group] in [place], with the place's boundary,
  /// ready for [download] to fill. Until then it has no species, and
  /// [ChecklistRow.builtAt] is null.
  Future<String> add({
    required INatPlace place,
    required ChecklistGroup group,
    String? name,
  }) async {
    final geometry = place.geometry ?? await _inat.placeArea(place.id);
    final area = GeoArea.fromGeoJson(geometry);
    final id = _newId();
    final now = _now().millisecondsSinceEpoch;
    final trimmed = name?.trim();
    await _db
        .into(_db.checklists)
        .insert(
          ChecklistsCompanion.insert(
            id: id,
            name: trimmed == null || trimmed.isEmpty ? defaultName(group, place) : trimmed,
            placeId: place.id,
            placeName: place.name,
            placeLabel: place.displayName,
            placeAncestry: ancestryOf(place.ancestorPlaceIds),
            area: Value(area == null ? null : jsonEncode(geometry)),
            minLat: Value(area?.minLat),
            minLng: Value(area?.minLng),
            maxLat: Value(area?.maxLat),
            maxLng: Value(area?.maxLng),
            groupTaxonId: TaxonIds.inat(group.taxonId),
            withoutTaxonId: Value(
              group.withoutTaxonId == null ? null : TaxonIds.inat(group.withoutTaxonId!),
            ),
            groupLabel: group.label,
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  /// Downloads the checklist's species again, replacing them in one go once
  /// every page has arrived, so a failed download leaves the list as it was.
  /// Your ticks are sightings and are never touched.
  Future<void> download(
    String id, {
    required NamePreferences names,
    void Function(ChecklistProgress progress)? onProgress,
  }) async {
    final checklist = await this.checklist(id);
    if (checklist == null) return;
    final placeId = checklist.placeId;
    final taxonId = TaxonIds.inatIdOf(checklist.groupTaxonId)!;
    final withoutId = checklist.withoutTaxonId == null
        ? null
        : TaxonIds.inatIdOf(checklist.withoutTaxonId!);
    final placesHere = _placeIds(checklist.placeAncestry);

    // 1. The species, commonest first. Taxa are cached as each page arrives.
    final species = <int, _Facts>{};
    onProgress?.call(const ChecklistProgress(ChecklistStage.species));
    for (var page = 1; ; page++) {
      final result = await _inat.speciesCounts(
        placeId: placeId,
        taxonId: taxonId,
        withoutTaxonId: withoutId,
        names: names,
        page: page,
      );
      await _taxa.storeTaxa([for (final row in result.results) row.taxon], names: names);
      for (final row in result.results) {
        species[row.taxon.id] = _Facts.of(row, placeId: placeId, placesHere: placesHere);
      }
      onProgress?.call(
        ChecklistProgress(ChecklistStage.species, done: species.length, total: result.totalResults),
      );
      if (result.results.length < INatClient.speciesCountsPageSize ||
          species.length >= result.totalResults) {
        break;
      }
    }

    // 2. Introduced species the place's own list does not mention, and the
    //    records in this month for "in season".
    onProgress?.call(const ChecklistProgress(ChecklistStage.details));
    final introduced = await _inat.recordCounts(
      placeId: placeId,
      taxonId: taxonId,
      withoutTaxonId: withoutId,
      introduced: true,
    );
    final month = _now().month;
    final season = await _inat.recordCounts(
      placeId: placeId,
      taxonId: taxonId,
      withoutTaxonId: withoutId,
      month: month,
    );

    // 3. Families, for grouping the list, and the names of the places that
    //    statuses apply to ("Vulnerable in Europe"). Optional: without a
    //    name, a regional status is left out rather than shown as global.
    try {
      await _taxa.storeTaxa(await _inat.families(taxonId, names: names), names: names);
    } on DioException {
      // Grouping by family waits for the next download.
    }
    final statusPlaces = <int, String>{};
    try {
      final ids = {for (final facts in species.values) ?facts.statusPlaceId}.toList()..sort();
      for (final place in await _inat.placesById(ids)) {
        statusPlaces[place.id] = place.name;
      }
    } on DioException {
      // Regional statuses wait for the next download.
    }

    // 4. Save.
    onProgress?.call(const ChecklistProgress(ChecklistStage.saving));
    final now = _now().millisecondsSinceEpoch;
    var records = 0;
    var seasonRecords = 0;
    await _db.transaction(() async {
      final previous = {
        for (final row in await (_db.select(
          _db.checklistSpecies,
        )..where((s) => s.checklistId.equals(id))).get())
          row.taxonId: row.photoCheckedAt,
      };
      await (_db.delete(_db.checklistSpecies)..where((s) => s.checklistId.equals(id))).go();
      await _db.batch((batch) {
        for (final MapEntry(key: inatId, value: facts) in species.entries) {
          final taxonId = TaxonIds.inat(inatId);
          final inMonth = season[inatId] ?? 0;
          final introducedRecords = introduced[inatId] ?? 0;
          final statusPlace = switch (facts.statusPlaceId) {
            null => (known: true, name: null),
            final placeId => (
              known: statusPlaces.containsKey(placeId),
              name: statusPlaces[placeId],
            ),
          };
          records += facts.records;
          seasonRecords += inMonth;
          batch.insert(
            _db.checklistSpecies,
            ChecklistSpeciesCompanion.insert(
              checklistId: id,
              taxonId: taxonId,
              recordCount: facts.records,
              seasonRecords: Value(inMonth),
              establishment: Value(
                facts.establishment ??
                    (facts.records > 0 && introducedRecords / facts.records >= introducedShare
                        ? 'introduced'
                        : null),
              ),
              statusIucn: Value(statusPlace.known ? facts.statusLevel : null),
              statusAuthority: Value(statusPlace.known ? facts.statusAuthority : null),
              statusPlace: Value(statusPlace.name),
              photoCheckedAt: Value(previous[taxonId]),
            ),
          );
        }
      });
      await (_db.update(_db.checklists)..where((c) => c.id.equals(id))).write(
        ChecklistsCompanion(
          speciesCount: Value(species.length),
          recordCount: Value(records),
          seasonMonth: Value(month),
          seasonRecords: Value(seasonRecords),
          builtAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    });

    // 5. Photos. Optional: placeholders stand in until they are found.
    try {
      await findPhotos(id, onProgress: onProgress);
    } on DioException {
      // Tried again when the list is next opened.
    }
  }

  /// Refreshes the "in season" counts when the month has turned since the
  /// list was downloaded. Does nothing if they are current.
  Future<void> refreshSeason(String id) async {
    final checklist = await this.checklist(id);
    final month = _now().month;
    if (checklist == null || checklist.builtAt == null || checklist.seasonMonth == month) return;
    final season = await _inat.recordCounts(
      placeId: checklist.placeId,
      taxonId: TaxonIds.inatIdOf(checklist.groupTaxonId)!,
      withoutTaxonId: checklist.withoutTaxonId == null
          ? null
          : TaxonIds.inatIdOf(checklist.withoutTaxonId!),
      month: month,
    );
    await _db.transaction(() async {
      final cs = _db.checklistSpecies;
      await (_db.update(cs)..where((s) => s.checklistId.equals(id))).write(
        const ChecklistSpeciesCompanion(seasonRecords: Value(0)),
      );
      for (final MapEntry(key: inatId, value: count) in season.entries) {
        await (_db.update(cs)
              ..where((s) => s.checklistId.equals(id) & s.taxonId.equals(TaxonIds.inat(inatId))))
            .write(ChecklistSpeciesCompanion(seasonRecords: Value(count)));
      }
      await (_db.update(_db.checklists)..where((c) => c.id.equals(id))).write(
        ChecklistsCompanion(
          seasonMonth: Value(month),
          seasonRecords: Value(season.values.fold<int>(0, (sum, count) => sum + count)),
          updatedAt: Value(_now().millisecondsSinceEpoch),
        ),
      );
    });
  }

  /// Looks among iNaturalist's other photos of each species with none that
  /// Lifer may show, commonest first, for an openly licensed one. Each
  /// species is searched once; at most [limit] per call.
  Future<int> findPhotos(
    String id, {
    int limit = photoSearchLimit,
    void Function(ChecklistProgress progress)? onProgress,
  }) async {
    final cs = _db.checklistSpecies;
    final p = _db.taxonPhotos;
    final missing =
        await (_db.select(cs).join([
                leftOuterJoin(
                  p,
                  p.taxonId.equalsExp(cs.taxonId) & p.position.equals(0),
                  useColumns: false,
                ),
              ])
              ..where(cs.checklistId.equals(id) & p.taxonId.isNull() & cs.photoCheckedAt.isNull())
              ..orderBy([OrderingTerm.desc(cs.recordCount)])
              ..limit(limit))
            .map((row) => row.readTable(cs).taxonId)
            .get();
    if (missing.isEmpty) return 0;

    var found = 0;
    for (var start = 0; start < missing.length; start += INatClient.maxIdsPerRequest) {
      onProgress?.call(
        ChecklistProgress(ChecklistStage.photos, done: start, total: missing.length),
      );
      final batch = missing.skip(start).take(INatClient.maxIdsPerRequest).toList();
      final photos = await _inat.taxonPhotos([for (final id in batch) TaxonIds.inatIdOf(id)!]);
      final now = _now().millisecondsSinceEpoch;
      await _db.transaction(() async {
        for (final taxonId in batch) {
          final usable = photos[TaxonIds.inatIdOf(taxonId)]?.where(
            (photo) => PhotoLicences.isAllowed(photo.licenseCode),
          );
          if (usable != null && usable.isNotEmpty) {
            await _taxa.storeFallbackPhoto(taxonId, usable.first);
            found++;
          }
        }
        await (_db.update(cs)..where((s) => s.checklistId.equals(id) & s.taxonId.isIn(batch)))
            .write(ChecklistSpeciesCompanion(photoCheckedAt: Value(now)));
      });
    }
    return found;
  }

  Future<void> rename(String id, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    await (_db.update(_db.checklists)..where((c) => c.id.equals(id))).write(
      ChecklistsCompanion(name: Value(trimmed), updatedAt: Value(_now().millisecondsSinceEpoch)),
    );
  }

  /// Deletes the checklist. Species you ticked off stay on your life list:
  /// ticks are sightings.
  Future<void> delete(String id) async {
    _areas.remove(id);
    await (_db.delete(_db.checklists)..where((c) => c.id.equals(id))).go();
  }

  // ---------------------------------------------------------------- ticking

  /// Ticks [speciesId] off: logs a sighting of it in the checklist's place,
  /// today unless [observedAt] says otherwise. Returns the sighting's ID.
  Future<String> tick(
    ChecklistRow checklist,
    String speciesId, {
    DateTime? observedAt,
    DatePrecision precision = DatePrecision.day,
  }) async {
    final taxon = await _taxa.taxon(speciesId);
    return await _db.transaction(() async {
      final sightingId = await _sightings.add(
        SightingDraft(
          recordedName: taxon?.scientificName ?? speciesId,
          recordedCommonName: taxon?.commonName,
          recordedRank: taxon?.rank,
          taxonId: speciesId,
          observedAt: observedAt ?? _now(),
          datePrecision: precision,
          placeLabel: checklist.placeLabel,
        ),
      );
      await _db
          .into(_db.sightingPlaces)
          .insert(
            SightingPlacesCompanion.insert(
              sightingId: sightingId,
              placeId: checklist.placeId,
              placeAncestry: checklist.placeAncestry,
            ),
          );
      return sightingId;
    });
  }

  /// Unticks [speciesId]: deletes the sightings of it ticked off in the
  /// checklist's place (or a place within it). Restore them to undo.
  Future<UntickResult> untick(ChecklistRow checklist, String speciesId, CountingRules rules) async {
    final s = _db.sightings;
    final a = _db.taxonAncestors;
    final sp = _db.sightingPlaces;
    final rows =
        await (_db.select(s).join([
                innerJoin(a, a.descendantId.equalsExp(s.taxonId), useColumns: false),
                leftOuterJoin(sp, sp.sightingId.equalsExp(s.id)),
              ])
              ..where(a.ancestorId.equals(speciesId) & s.deletedAt.isNull())
              ..orderBy([OrderingTerm.desc(s.observedAt)]))
            .get();
    final area = _area(checklist);
    final removed = <String>[];
    final remaining = <String>[];
    for (final row in rows) {
      final sighting = row.readTable(s);
      final place = row.readTableOrNull(sp);
      if (place != null && place.placeAncestry.contains(',${checklist.placeId},')) {
        removed.add(sighting.id);
      } else if (_counts(sighting, rules) && _inside(area, sighting.latitude, sighting.longitude)) {
        remaining.add(sighting.id);
      }
    }
    await _db.transaction(() async {
      for (final id in removed) {
        await _sightings.delete(id);
      }
    });
    return UntickResult(removed: removed, remaining: remaining);
  }

  static bool _counts(SightingRow sighting, CountingRules rules) =>
      (sighting.isWild || rules.countCaptive) &&
      (sighting.evidence != 'heard' || rules.countHeardOnly);

  static Set<int> _placeIds(String ancestry) => {
    for (final part in ancestry.split(',')) ?int.tryParse(part),
  };
}

/// What a species-counts row says about one species in the place.
class _Facts {
  const new({
    required this.records,
    this.establishment,
    this.statusLevel,
    this.statusAuthority,
    this.statusPlaceId,
  });

  factory of(INatSpeciesCount row, {required int placeId, required Set<int> placesHere}) {
    final taxon = row.taxon;
    // The place's own list says how the species got there.
    final establishment = taxon.establishmentPlaceId == placeId ? taxon.establishmentMeans : null;
    // A status counts if it is global or for this place or one containing it
    // (Europe, say), not for somewhere else entirely.
    final status = taxon.conservationStatus;
    final relevant =
        status != null &&
        (status.iucn ?? 0) >= 20 &&
        (status.placeId == null || placesHere.contains(status.placeId));
    return _Facts(
      records: row.count,
      establishment: establishment,
      statusLevel: relevant ? status.iucn : null,
      statusAuthority: relevant ? status.authority : null,
      statusPlaceId: relevant ? status.placeId : null,
    );
  }

  final int records;
  final String? establishment;
  final int? statusLevel;
  final String? statusAuthority;

  /// Where the status applies; null worldwide.
  final int? statusPlaceId;
}
