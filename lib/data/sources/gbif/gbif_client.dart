import 'package:dio/dio.dart';

/// A name matched against the Catalogue of Life eXtended Release (COL XR).
class ColMatch {
  const new({
    required this.colId,
    required this.name,
    required this.matchType,
    required this.synonym,
    this.authorship,
    this.acceptedId,
    this.acceptedName,
    this.iucnCode,
  });

  /// The COL XR identifier, for example `7CYVX`.
  final String colId;

  /// The canonical name that matched.
  final String name;

  /// `EXACT`, `FUZZY`, `HIGHERRANK` or `NONE`.
  final String matchType;

  /// Whether the matched name is a synonym in COL.
  final bool synonym;
  final String? authorship;

  /// The accepted taxon when [synonym] is true.
  final String? acceptedId;
  final String? acceptedName;

  /// IUCN Red List category, for example `LC`, when COL carries one.
  final String? iucnCode;

  /// The COL ID to store: the accepted taxon when the match is a synonym.
  String get storedId => acceptedId ?? colId;
}

/// What GBIF holds for a taxon's occurrence map.
class GbifRecords {
  const new({required this.total});

  /// Occurrence records with coordinates, from every dataset GBIF shares.
  final int total;
}

/// GBIF's name-matching API, used to find each species' Catalogue of Life
/// ID, and its maps of where each taxon has been recorded.
class GbifClient {
  new(this._dio, {this.baseUrl = 'https://api.gbif.org'});

  final Dio _dio;
  final String baseUrl;

  /// The checklist key of COL XR, GBIF's default taxonomy.
  static const colXrChecklistKey = '7ddf754f-d193-4cc9-b351-99906754a03b';

  /// Matches [scientificName] in COL XR. [kingdom] and [rank] separate
  /// homonyms such as *Morus* the plant and *Morus* the bird.
  Future<ColMatch?> matchCol({
    required String scientificName,
    String? kingdom,
    String? rank,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '$baseUrl/v2/species/match',
      queryParameters: {
        'checklistKey': colXrChecklistKey,
        'scientificName': scientificName,
        'kingdom': ?kingdom,
        'taxonRank': ?rank?.toUpperCase(),
      },
    );
    return parseMatch(response.data ?? const {});
  }

  /// How many records GBIF can map for the Catalogue of Life taxon [colId].
  Future<GbifRecords> records(String colId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '$baseUrl/v2/map/occurrence/density/capabilities.json',
      queryParameters: {'checklistKey': colXrChecklistKey, 'taxonKey': colId},
    );
    return GbifRecords(total: (response.data?['total'] as num?)?.toInt() ?? 0);
  }

  /// The whole world, Web Mercator zoom 0, as a 1024-pixel image: a plain
  /// basemap from GBIF's tile server, pale or [dark].
  static String worldBasemap({required bool dark}) =>
      'https://tile.gbif.org/3857/omt/0/0/0@2x.png?style=${dark ? 'gbif-tuatara' : 'gbif-geyser'}';

  /// Where GBIF has records of the Catalogue of Life taxon [colId], to lay
  /// over [worldBasemap]: green hexagons, darker where there are more.
  static String worldRecords(String colId) =>
      'https://api.gbif.org/v2/map/occurrence/density/0/0/0@2x.png?srs=EPSG:3857'
      '&checklistKey=$colXrChecklistKey&taxonKey=${Uri.encodeQueryComponent(colId)}'
      '&bin=hex&hexPerTile=70&style=green2.poly';

  static ColMatch? parseMatch(Map<String, dynamic> json) {
    final usage = json['usage'];
    final diagnostics = json['diagnostics'];
    final matchType = diagnostics is Map<String, dynamic>
        ? diagnostics['matchType'] as String? ?? 'NONE'
        : 'NONE';
    if (usage is! Map<String, dynamic> || matchType == 'NONE' || matchType == 'HIGHERRANK') {
      return null;
    }
    final accepted = json['acceptedUsage'];
    String? iucn;
    final statuses = json['additionalStatus'];
    if (statuses is List) {
      for (final status in statuses) {
        if (status is Map<String, dynamic> && status['datasetAlias'] == 'IUCN') {
          iucn = status['statusCode'] as String?;
        }
      }
    }
    return ColMatch(
      colId: usage['key'] as String,
      name: (usage['canonicalName'] ?? usage['name']) as String,
      matchType: matchType,
      synonym: json['synonym'] as bool? ?? false,
      authorship: usage['authorship'] as String?,
      acceptedId: accepted is Map<String, dynamic> ? accepted['key'] as String? : null,
      acceptedName: accepted is Map<String, dynamic>
          ? (accepted['canonicalName'] ?? accepted['name']) as String?
          : null,
      iucnCode: iucn,
    );
  }
}
