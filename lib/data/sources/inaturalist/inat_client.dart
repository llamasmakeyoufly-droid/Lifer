import 'dart:async';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:lifer/data/sources/inaturalist/inat_models.dart';
import 'package:meta/meta.dart';

export 'package:lifer/data/sources/inaturalist/inat_models.dart';

/// Which names to ask for: a language and, optionally, a region whose local
/// names win (for example "7-spot ladybird" in the UK).
@immutable
class NamePreferences {
  const new({this.locale = 'en', this.placeId});

  /// An iNaturalist locale, such as `en`.
  final String locale;

  /// An iNaturalist place ID, such as 6857 for the United Kingdom.
  final int? placeId;

  Map<String, Object> get query => {'locale': locale, 'preferred_place_id': ?placeId};

  @override
  bool operator ==(Object other) =>
      other is NamePreferences && other.locale == locale && other.placeId == placeId;

  @override
  int get hashCode => Object.hash(locale, placeId);
}

/// The iNaturalist API, read-only: v1, and v2 where asking for only the
/// fields Lifer needs saves a lot of data (species counts).
class INatClient {
  new(
    this._dio, {
    this.baseUrl = 'https://api.inaturalist.org/v1',
    this.v2BaseUrl = 'https://api.inaturalist.org/v2',
  });

  final Dio _dio;
  final String baseUrl;
  final String v2BaseUrl;

  /// The API refuses more IDs than this in one request (HTTP 422).
  static const maxIdsPerRequest = 30;

  /// The most species one page of species counts can hold.
  static const speciesCountsPageSize = 500;

  static const _childrenPageSize = 200;
  static const _familiesPageSize = 200;

  // The fields asked of API v2 (public so the fixture recorder asks the same).

  /// What a checklist needs of each species: the fields [INatTaxon.fromJson]
  /// reads, with the establishment and conservation status for the place.
  static const speciesCountFields =
      '(count:!t,taxon:(id:!t,name:!t,rank:!t,rank_level:!t,ancestor_ids:!t,parent_id:!t,'
      'preferred_common_name:!t,iconic_taxon_name:!t,is_active:!t,extinct:!t,'
      'observations_count:!t,wikipedia_url:!t,'
      'default_photo:(id:!t,square_url:!t,url:!t,license_code:!t,attribution:!t),'
      'establishment_means:(establishment_means:!t,place:(id:!t)),'
      'conservation_status:(iucn:!t,authority:!t,status:!t,place:(id:!t))))';
  static const countFields = '(count:!t,taxon:(id:!t))';
  static const photoFields =
      '(id:!t,taxon_photos:(photo:(id:!t,square_url:!t,url:!t,license_code:!t,attribution:!t)))';
  static const placeFields =
      '(id:!t,name:!t,display_name:!t,admin_level:!t,bbox_area:!t,ancestor_place_ids:!t)';
  static const taxonFields =
      '(id:!t,name:!t,rank:!t,rank_level:!t,ancestor_ids:!t,preferred_common_name:!t,'
      'iconic_taxon_name:!t,is_active:!t)';

  final _inFlight = <String, Future<Map<String, dynamic>>>{};

  /// Search by common or scientific name.
  Future<List<INatTaxon>> autocomplete(
    String query, {
    required NamePreferences names,
    int perPage = 20,
    CancelToken? cancelToken,
  }) async {
    final json = await _get('/taxa/autocomplete', {
      'q': query,
      'per_page': perPage,
      ...names.query,
    }, cancelToken: cancelToken);
    return INatPage.fromJson(json).results;
  }

  /// Full records for [ids], fetched in batches of [maxIdsPerRequest].
  Future<List<INatTaxon>> taxa(Iterable<int> ids, {required NamePreferences names}) async {
    final unique = ids.toSet().toList()..sort();
    final results = <INatTaxon>[];
    for (var start = 0; start < unique.length; start += maxIdsPerRequest) {
      final batch = unique.sublist(start, math.min(start + maxIdsPerRequest, unique.length));
      final json = await _get('/taxa/${batch.join(',')}', names.query);
      results.addAll(INatPage.fromJson(json).results);
    }
    return results;
  }

  /// The active children of [parentId], every page.
  Future<List<INatTaxon>> children(int parentId, {required NamePreferences names}) async {
    final results = <INatTaxon>[];
    for (var page = 1; ; page++) {
      final json = await _get('/taxa', {
        'parent_id': parentId,
        'is_active': true,
        'per_page': _childrenPageSize,
        'page': page,
        ...names.query,
      });
      final parsed = INatPage.fromJson(json);
      results.addAll(parsed.results);
      if (parsed.results.length < _childrenPageSize || results.length >= parsed.totalResults) {
        return results;
      }
    }
  }

  /// How many active species iNaturalist has beneath [taxonId].
  Future<int> speciesCount(int taxonId) async {
    final json = await _get('/taxa', {
      'taxon_id': taxonId,
      'rank': 'species',
      'is_active': true,
      'per_page': 1,
      'only_id': true,
    });
    return (json['total_results'] as num?)?.toInt() ?? 0;
  }

  // ------------------------------------------------------------- checklists

  /// Places whose names match [query]: countries, regions, counties, parks
  /// and areas drawn by the community. Without boundaries; see [placeArea].
  Future<List<INatPlace>> places(String query, {int perPage = 10, CancelToken? cancelToken}) async {
    final json = await _get(
      '/search',
      {'q': query, 'sources': 'places', 'per_page': perPage, 'fields': '(place:$placeFields)'},
      cancelToken: cancelToken,
      base: v2BaseUrl,
    );
    return [
      for (final result in json['results'] as List? ?? const [])
        if (result is Map<String, dynamic> && result['place'] is Map<String, dynamic>)
          INatPlace.fromJson(result['place'] as Map<String, dynamic>),
    ];
  }

  /// The places a point lies in, as iNaturalist records them for the nearest
  /// observation: within [radiusKm] of a position rounded to about a
  /// kilometre, which is all that is sent. Empty if nothing has been
  /// recorded that close. Without boundaries; see [placeArea].
  Future<List<INatPlace>> placesAround(
    double latitude,
    double longitude, {
    int radiusKm = 1,
  }) async {
    final nearest = await _get('/observations', {
      'lat': latitude.toStringAsFixed(2),
      'lng': longitude.toStringAsFixed(2),
      'radius': radiusKm,
      'per_page': 1,
      'fields': '(place_ids:!t)',
    }, base: v2BaseUrl);
    final results = nearest['results'] as List? ?? const [];
    final first = results.isEmpty ? null : results.first;
    final ids = first is Map<String, dynamic>
        ? first['place_ids'] as List? ?? const <Object?>[]
        : const <Object?>[];
    final placeIds = [
      for (final id in ids)
        if (id is num) id.toInt(),
    ];
    return await placesById(placeIds);
  }

  /// The places with these IDs, without boundaries. Empty for no IDs.
  Future<List<INatPlace>> placesById(List<int> placeIds) async {
    if (placeIds.isEmpty) return const [];
    final json = await _get('/places/${placeIds.join(',')}', {
      'fields': placeFields,
    }, base: v2BaseUrl);
    return [
      for (final place in json['results'] as List? ?? const [])
        if (place is Map<String, dynamic>) INatPlace.fromJson(place),
    ];
  }

  /// A place's boundary as a GeoJSON geometry, or null if it has none.
  Future<Map<String, dynamic>?> placeArea(int placeId) async {
    final json = await _get('/places/$placeId', {
      'fields': '(id:!t,geometry_geojson:!t)',
    }, base: v2BaseUrl);
    final results = json['results'] as List? ?? const [];
    final place = results.isEmpty ? null : results.first;
    final geometry = place is Map<String, dynamic> ? place['geometry_geojson'] : null;
    return geometry is Map<String, dynamic> ? geometry : null;
  }

  /// One page of the species with research-grade records in [placeId]
  /// beneath [taxonId] (leaving out [withoutTaxonId]), commonest first.
  Future<INatSpeciesCountPage> speciesCounts({
    required int placeId,
    required int taxonId,
    required NamePreferences names,
    int? withoutTaxonId,
    int page = 1,
    int perPage = speciesCountsPageSize,
  }) async {
    final json = await _get('/observations/species_counts', {
      ..._recordsIn(placeId, taxonId, withoutTaxonId),
      'per_page': perPage,
      'page': page,
      ...names.query,
      'fields': speciesCountFields,
    }, base: v2BaseUrl);
    return INatSpeciesCountPage.fromJson(json);
  }

  /// How many species [speciesCounts] would list, without listing them.
  Future<int> speciesTotal({
    required int placeId,
    required int taxonId,
    int? withoutTaxonId,
  }) async {
    final json = await _get('/observations/species_counts', {
      ..._recordsIn(placeId, taxonId, withoutTaxonId),
      'per_page': 0,
      'fields': '(count:!t)',
    }, base: v2BaseUrl);
    return (json['total_results'] as num?)?.toInt() ?? 0;
  }

  /// Records of each species (by iNaturalist ID) in part of [speciesCounts]:
  /// those made in [month] (1–12), or those iNaturalist marks [introduced]
  /// where they were made. Every page, with only IDs and counts.
  Future<Map<int, int>> recordCounts({
    required int placeId,
    required int taxonId,
    int? withoutTaxonId,
    int? month,
    bool introduced = false,
  }) async {
    final counts = <int, int>{};
    for (var page = 1; ; page++) {
      final json = await _get('/observations/species_counts', {
        ..._recordsIn(placeId, taxonId, withoutTaxonId),
        'month': ?month,
        if (introduced) 'introduced': true,
        'per_page': speciesCountsPageSize,
        'page': page,
        'fields': countFields,
      }, base: v2BaseUrl);
      final results = json['results'] as List? ?? const [];
      for (final row in results) {
        if (row is! Map<String, dynamic>) continue;
        final taxon = row['taxon'];
        final id = taxon is Map<String, dynamic> ? (taxon['id'] as num?)?.toInt() : null;
        if (id != null) counts[id] = (row['count'] as num?)?.toInt() ?? 0;
      }
      final total = (json['total_results'] as num?)?.toInt() ?? 0;
      if (results.length < speciesCountsPageSize || counts.length >= total) return counts;
    }
  }

  /// Each taxon's photos in iNaturalist's order, to find an openly licensed
  /// one when the default photo is not. Fetched in batches of
  /// [maxIdsPerRequest]; a taxon with no photos is left out.
  Future<Map<int, List<INatPhoto>>> taxonPhotos(Iterable<int> ids) async {
    final unique = ids.toSet().toList()..sort();
    final photos = <int, List<INatPhoto>>{};
    for (var start = 0; start < unique.length; start += maxIdsPerRequest) {
      final batch = unique.sublist(start, math.min(start + maxIdsPerRequest, unique.length));
      final json = await _get('/taxa/${batch.join(',')}', {'fields': photoFields}, base: v2BaseUrl);
      for (final taxon in json['results'] as List? ?? const []) {
        if (taxon is! Map<String, dynamic>) continue;
        final list = [
          for (final entry in taxon['taxon_photos'] as List? ?? const [])
            if (entry is Map<String, dynamic> && entry['photo'] is Map<String, dynamic>)
              INatPhoto.fromJson(entry['photo'] as Map<String, dynamic>),
        ];
        if (list.isNotEmpty) photos[(taxon['id'] as num).toInt()] = list;
      }
    }
    return photos;
  }

  /// Every active family beneath [taxonId], for grouping a checklist.
  Future<List<INatTaxon>> families(int taxonId, {required NamePreferences names}) async {
    final results = <INatTaxon>[];
    for (var page = 1; ; page++) {
      final json = await _get('/taxa', {
        'taxon_id': taxonId,
        'rank': 'family',
        'is_active': true,
        'per_page': _familiesPageSize,
        'page': page,
        ...names.query,
        'fields': taxonFields,
      }, base: v2BaseUrl);
      final parsed = INatPage.fromJson(json);
      results.addAll(parsed.results);
      if (parsed.results.length < _familiesPageSize || results.length >= parsed.totalResults) {
        return results;
      }
    }
  }

  /// Research-grade records of [taxonId] in [placeId], or everywhere when it
  /// is null, in each month of the year, January first.
  Future<List<int>> monthCounts({required int taxonId, int? placeId}) async {
    final json = await _get('/observations/histogram', {
      'taxon_id': taxonId,
      'place_id': ?placeId,
      'verifiable': true,
      'quality_grade': 'research',
      'interval': 'month_of_year',
      'date_field': 'observed',
    });
    final results = json['results'];
    final months = results is Map<String, dynamic> ? results['month_of_year'] : null;
    final byMonth = months is Map<String, dynamic> ? months : const <String, dynamic>{};
    return [for (var month = 1; month <= 12; month++) (byMonth['$month'] as num?)?.toInt() ?? 0];
  }

  /// The observations behind a checklist: research grade, in the place,
  /// beneath the group.
  static Map<String, Object> _recordsIn(int placeId, int taxonId, int? withoutTaxonId) => {
    'place_id': placeId,
    'taxon_id': taxonId,
    'without_taxon_id': ?withoutTaxonId,
    'verifiable': true,
    'quality_grade': 'research',
  };

  /// GETs [path], sharing one request between identical callers in flight.
  Future<Map<String, dynamic>> _get(
    String path,
    Map<String, Object> query, {
    CancelToken? cancelToken,
    String? base,
  }) {
    final uri = Uri.parse('${base ?? baseUrl}$path')
        .replace(queryParameters: {for (final e in query.entries) e.key: '${e.value}'});
    final key = uri.toString();
    // Cancellable searches are not shared, so one caller cannot cancel another.
    if (cancelToken != null) return _fetch(uri, cancelToken);
    return _inFlight[key] ??= _fetch(uri, null).whenComplete(() => _forget(key));
  }

  /// A block body on purpose: `whenComplete` waits for any future its callback
  /// returns, and the removed future is the one being completed. (A `void`
  /// arrow function would still return it at run time.)
  void _forget(String key) {
    unawaited(_inFlight.remove(key));
  }

  Future<Map<String, dynamic>> _fetch(Uri uri, CancelToken? cancelToken) async {
    final response = await _dio.getUri<Map<String, dynamic>>(uri, cancelToken: cancelToken);
    return response.data ?? const {};
  }
}
