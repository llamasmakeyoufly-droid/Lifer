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

/// The iNaturalist API v1, read-only.
class INatClient {
  new(this._dio, {this.baseUrl = 'https://api.inaturalist.org/v1'});

  final Dio _dio;
  final String baseUrl;

  /// The API refuses more IDs than this in one request (HTTP 422).
  static const maxIdsPerRequest = 30;
  static const _childrenPageSize = 200;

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

  /// GETs [path], sharing one request between identical callers in flight.
  Future<Map<String, dynamic>> _get(
    String path,
    Map<String, Object> query, {
    CancelToken? cancelToken,
  }) {
    final uri = Uri.parse('$baseUrl$path')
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
