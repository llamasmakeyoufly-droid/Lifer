import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:lifer/core/files.dart';
import 'package:lifer/core/http/http_client.dart';
import 'package:lifer/core/http/rate_limiter.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/sources/gbif/gbif_client.dart';
import 'package:lifer/data/sources/inaturalist/inat_client.dart';

/// The body of a recorded API response in `test/fixtures`.
Map<String, dynamic> fixtureBody(String path) => _fixture(path)['body'] as Map<String, dynamic>;

Map<String, dynamic> _fixture(String path) =>
    jsonDecode(File('test/fixtures/$path').readAsStringSync()) as Map<String, dynamic>;

/// A fresh in-memory database.
///
/// Its query streams close at once rather than on a timer, which widget
/// tests, running in fake time, would otherwise wait on for ever.
LiferDatabase memoryDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return LiferDatabase(
    DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
  );
}

/// A clock that only moves when told to, or when someone sleeps on it.
class FakeClock {
  new([DateTime? start]) : now = start ?? DateTime.utc(2026, 12, 9, 12);

  DateTime now;
  final sleeps = <Duration>[];

  DateTime call() => now;

  Future<void> sleep(Duration duration) async {
    sleeps.add(duration);
    now = now.add(duration);
  }
}

/// Remembers what the app shared, and answers its file picker with [picked].
class FakeFiles implements FileGateway {
  final shared = <({String name, String mimeType, String contents})>[];

  /// The next file "chosen" in the picker; null is a cancel.
  List<int>? picked;

  @override
  Future<void> share({
    required String name,
    required String mimeType,
    required String contents,
  }) async {
    shared.add((name: name, mimeType: mimeType, contents: contents));
  }

  @override
  Future<List<int>?> pick({required String title}) async => picked;
}

/// Answers HTTP requests from canned responses and remembers what was asked.
class FakeAdapter implements HttpClientAdapter {
  new(this.respond);

  /// Serves the recorded fixtures: `/taxa/{ids}` from every taxon record
  /// in them, everything else by matching the recorded URL.
  factory fixtures(List<String> paths) {
    final recorded = <(Uri, int, Map<String, dynamic>)>[];
    final byId = <int, Map<String, dynamic>>{};
    for (final path in paths) {
      final fixture = _fixture(path);
      final body = fixture['body'] as Map<String, dynamic>;
      recorded.add((Uri.parse(fixture['request'] as String), fixture['status'] as int, body));
      if (path.startsWith('inat/taxon_') || path.startsWith('inat/taxa_')) {
        for (final taxon in body['results'] as List<dynamic>) {
          final record = taxon as Map<String, dynamic>;
          byId[(record['id'] as num).toInt()] = record;
        }
      }
    }
    return FakeAdapter((options) {
      final uri = options.uri;
      final ids = RegExp(r'^/v1/taxa/([\d,]+)$').firstMatch(uri.path)?.group(1);
      if (ids != null) {
        final results = [for (final id in ids.split(',')) ?byId[int.parse(id)]];
        return FakeResponse(200, {
          'total_results': results.length,
          'page': 1,
          'per_page': results.length,
          'results': results,
        });
      }
      final query = {...uri.queryParameters};
      if (query['page'] == '1') query.remove('page');
      for (final (recordedUri, status, body) in recorded) {
        if (recordedUri.host == uri.host &&
            recordedUri.path == uri.path &&
            _sameQuery(recordedUri.queryParameters, query)) {
          return FakeResponse(status, body);
        }
      }
      return FakeResponse(404, {'error': 'No fixture for $uri'});
    });
  }

  final FakeResponse Function(RequestOptions options) respond;
  final requests = <RequestOptions>[];

  /// When true, every request fails as if the phone had no connection.
  bool offline = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (offline) {
      throw DioException.connectionError(requestOptions: options, reason: 'Offline (test)');
    }
    final response = respond(options);
    return ResponseBody.fromString(
      jsonEncode(response.body),
      response.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        for (final MapEntry(:key, :value) in response.headers.entries) key: [value],
      },
    );
  }

  @override
  void close({bool force = false}) {}

  static bool _sameQuery(Map<String, String> a, Map<String, String> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);
}

class FakeResponse {
  const new(this.status, this.body, {this.headers = const {}});

  final int status;
  final Object body;
  final Map<String, String> headers;
}

/// A [Dio] wired like the app's, with a fake clock so nothing really waits.
Dio fakeDio(FakeAdapter adapter, {FakeClock? clock, String userAgent = 'Lifer/test'}) {
  final time = clock ?? FakeClock();
  return createHttpClient(
      userAgent: userAgent,
      adapter: adapter,
      limiter: RateLimiter(now: time.call, sleep: time.sleep),
      sleep: time.sleep,
    )
    // Decode on this isolate: widget tests run in fake time, where an answer
    // from a background isolate never arrives.
    ..transformer = FusedTransformer();
}

/// iNaturalist and GBIF clients answering from the recorded fixtures.
({INatClient inat, GbifClient gbif, FakeAdapter adapter}) fixtureClients({
  List<String> fixtures = allFixtures,
  FakeClock? clock,
}) {
  final adapter = FakeAdapter.fixtures(fixtures);
  final dio = fakeDio(adapter, clock: clock);
  return (inat: INatClient(dio), gbif: GbifClient(dio), adapter: adapter);
}

const allFixtures = <String>[
  'inat/autocomplete_wren.json',
  'inat/autocomplete_blackbird.json',
  'inat/taxon_12716.json',
  'inat/taxa_wren_changes.json',
  'inat/children_48460.json',
  'inat/children_1.json',
  'inat/children_3.json',
  'inat/species_count_48460.json',
  'inat/species_count_1.json',
  'inat/species_count_47126.json',
  'inat/species_count_47170.json',
  'inat/species_count_47686.json',
  'inat/species_count_48222.json',
  'inat/species_count_67333.json',
  'inat/species_count_131236.json',
  'inat/species_count_151817.json',
  'inat/species_count_3.json',
  'gbif/match_turdus_merula.json',
  'inat/histogram_12716_6857.json',
  'gbif/map_7CYVX.json',
  ...checklistFixtures,
];

/// A checklist of the dragonflies and damselflies of Norfolk (place 30379,
/// taxon 47792), found from Norwich, with its boundary, families, photos,
/// the records of December and September, and Europe, where two of its
/// species' statuses apply.
const checklistFixtures = [
  'inat/places_search_norfolk.json',
  'inat/places_near_norwich.json',
  'inat/places_around_norwich.json',
  'inat/place_area_30379.json',
  'inat/species_counts_30379_47792.json',
  'inat/species_total_30379_47792.json',
  'inat/introduced_30379_47792.json',
  'inat/month_12_30379_47792.json',
  'inat/month_9_30379_47792.json',
  'inat/families_47792.json',
  'inat/photos_30379_47792.json',
  'inat/histogram_55625_30379.json',
  'inat/place_97391.json',
];

/// The names the fixtures were recorded with: English, United Kingdom.
const ukNames = NamePreferences(placeId: 6857);
