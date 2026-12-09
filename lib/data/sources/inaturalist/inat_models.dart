/// Data transfer objects for the iNaturalist API v1. Only the data layer sees
/// these; everything else works with database rows.
library;

List<T> _list<T>(Object? value, T Function(Map<String, dynamic>) parse) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map<String, dynamic>) parse(item),
  ];
}

List<int> _ints(Object? value) => value is List
    ? [
        for (final v in value)
          if (v is num) v.toInt(),
      ]
    : const [];

/// The IUCN Red List's global assessment among a taxon's statuses.
String? _globalIucnStatus(Object? statuses) {
  if (statuses is! List) return null;
  for (final status in statuses) {
    if (status is Map<String, dynamic> &&
        status['authority'] == 'IUCN Red List' &&
        status['place'] == null) {
      return (status['status'] as String?)?.toUpperCase();
    }
  }
  return null;
}

/// A photo with its licence and credit.
class INatPhoto {
  const new({
    required this.id,
    required this.licenseCode,
    required this.attribution,
    this.squareUrl,
    this.mediumUrl,
    this.largeUrl,
    this.nativePageUrl,
  });

  factory fromJson(Map<String, dynamic> json) {
    final square = (json['square_url'] ?? json['url']) as String?;
    String? sized(String size) =>
        json['${size}_url'] as String? ?? square?.replaceFirst('/square.', '/$size.');
    return INatPhoto(
      id: (json['id'] as num).toInt(),
      licenseCode: json['license_code'] as String?,
      attribution: json['attribution'] as String? ?? '',
      squareUrl: square,
      mediumUrl: sized('medium'),
      largeUrl: sized('large'),
      nativePageUrl: json['native_page_url'] as String?,
    );
  }

  final int id;

  /// For example `cc-by`, `cc-by-nc`, `pd`; null means all rights reserved.
  final String? licenseCode;

  /// For example "(c) Luiz Lapa, some rights reserved (CC BY)".
  final String attribution;
  final String? squareUrl;
  final String? mediumUrl;
  final String? largeUrl;
  final String? nativePageUrl;

  String get pageUrl => 'https://www.inaturalist.org/photos/$id';
}

/// A taxon as the API returns it, from search, batch lookups or the full
/// detail record.
class INatTaxon {
  const new({
    required this.id,
    required this.name,
    required this.rank,
    required this.rankLevel,
    required this.ancestorIds,
    this.parentId,
    this.preferredCommonName,
    this.englishCommonName,
    this.iconicTaxonName,
    this.isActive = true,
    this.extinct = false,
    this.observationsCount,
    this.completeSpeciesCount,
    this.wikipediaUrl,
    this.wikipediaSummary,
    this.currentSynonymousTaxonIds = const [],
    this.matchedTerm,
    this.defaultPhoto,
    this.taxonPhotos = const [],
    this.ancestors = const [],
    this.establishmentMeans,
    this.conservationStatusName,
    this.iucnStatus,
    this.children = const [],
    this.isDetailed = false,
  });

  factory fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as num).toInt();
    // The API sometimes includes the taxon itself at the end of ancestor_ids
    // and sometimes does not; normalise to root → … → self.
    final ancestorIds = [..._ints(json['ancestor_ids'])];
    if (ancestorIds.isEmpty || ancestorIds.last != id) ancestorIds.add(id);
    final defaultPhoto = json['default_photo'];
    final establishment = json['establishment_means'];
    final conservation = json['conservation_status'];
    return INatTaxon(
      id: id,
      name: json['name'] as String,
      rank: json['rank'] as String,
      rankLevel: (json['rank_level'] as num).toDouble(),
      ancestorIds: ancestorIds,
      parentId: (json['parent_id'] as num?)?.toInt(),
      preferredCommonName: json['preferred_common_name'] as String?,
      englishCommonName: json['english_common_name'] as String?,
      iconicTaxonName: json['iconic_taxon_name'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      extinct: json['extinct'] as bool? ?? false,
      observationsCount: (json['observations_count'] as num?)?.toInt(),
      completeSpeciesCount: (json['complete_species_count'] as num?)?.toInt(),
      wikipediaUrl: json['wikipedia_url'] as String?,
      wikipediaSummary: json['wikipedia_summary'] as String?,
      currentSynonymousTaxonIds: _ints(json['current_synonymous_taxon_ids']),
      matchedTerm: json['matched_term'] as String?,
      defaultPhoto: defaultPhoto is Map<String, dynamic> ? INatPhoto.fromJson(defaultPhoto) : null,
      taxonPhotos: _list(json['taxon_photos'], (tp) {
        final photo = tp['photo'];
        return INatPhoto.fromJson(photo is Map<String, dynamic> ? photo : tp);
      }),
      ancestors: _list(json['ancestors'], INatTaxon.fromJson),
      establishmentMeans: establishment is Map<String, dynamic>
          ? establishment['establishment_means'] as String?
          : null,
      conservationStatusName: conservation is Map<String, dynamic>
          ? conservation['status_name'] as String?
          : null,
      iucnStatus: _globalIucnStatus(json['conservation_statuses']),
      children: _list(json['children'], INatTaxon.fromJson),
      isDetailed: json.containsKey('taxon_photos'),
    );
  }

  final int id;

  /// Scientific name.
  final String name;
  final String rank;
  final double rankLevel;

  /// Every ancestor from the root ("Life") down to and including this taxon.
  final List<int> ancestorIds;
  final int? parentId;
  final String? preferredCommonName;
  final String? englishCommonName;
  final String? iconicTaxonName;
  final bool isActive;
  final bool extinct;
  final int? observationsCount;

  /// Species count for groups iNaturalist treats as complete (such as birds).
  final int? completeSpeciesCount;
  final String? wikipediaUrl;

  /// Wikipedia's lead text, with light HTML (`<b>`, `<i>`).
  final String? wikipediaSummary;

  /// Replacement taxa when this one is inactive.
  final List<int> currentSynonymousTaxonIds;

  /// The name that matched a search, which may be a former or other name.
  final String? matchedTerm;
  final INatPhoto? defaultPhoto;
  final List<INatPhoto> taxonPhotos;

  /// Full ancestor records (detail responses only), root first, without Life.
  final List<INatTaxon> ancestors;

  /// `native`, `introduced`, `endemic`… in the preferred place.
  final String? establishmentMeans;
  final String? conservationStatusName;

  /// The global IUCN Red List category, such as `LC` (detail records only).
  final String? iucnStatus;

  /// Direct children, such as subspecies (detail records only).
  final List<INatTaxon> children;

  /// Whether this came from the full detail endpoint.
  final bool isDetailed;
}

/// A page of results.
class INatPage {
  const new({required this.totalResults, required this.results});

  factory fromJson(Map<String, dynamic> json) => INatPage(
    totalResults: (json['total_results'] as num?)?.toInt() ?? 0,
    results: _list(json['results'], INatTaxon.fromJson),
  );

  final int totalResults;
  final List<INatTaxon> results;
}
