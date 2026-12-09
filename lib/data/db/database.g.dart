// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class Taxa extends Table with TableInfo<Taxa, TaxonRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Taxa(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta('sourceId');
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _scientificNameMeta = const VerificationMeta('scientificName');
  late final GeneratedColumn<String> scientificName = GeneratedColumn<String>(
    'scientific_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _commonNameMeta = const VerificationMeta('commonName');
  late final GeneratedColumn<String> commonName = GeneratedColumn<String>(
    'common_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _authorityMeta = const VerificationMeta('authority');
  late final GeneratedColumn<String> authority = GeneratedColumn<String>(
    'authority',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  late final GeneratedColumn<String> rank = GeneratedColumn<String>(
    'rank',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _rankLevelMeta = const VerificationMeta('rankLevel');
  late final GeneratedColumn<double> rankLevel = GeneratedColumn<double>(
    'rank_level',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta('parentId');
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _iconicGroupMeta = const VerificationMeta('iconicGroup');
  late final GeneratedColumn<String> iconicGroup = GeneratedColumn<String>(
    'iconic_group',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta('isActive');
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _successorIdsMeta = const VerificationMeta('successorIds');
  late final GeneratedColumn<String> successorIds = GeneratedColumn<String>(
    'successor_ids',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _extinctMeta = const VerificationMeta('extinct');
  late final GeneratedColumn<bool> extinct = GeneratedColumn<bool>(
    'extinct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _iucnStatusMeta = const VerificationMeta('iucnStatus');
  late final GeneratedColumn<String> iucnStatus = GeneratedColumn<String>(
    'iucn_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _establishmentMeansMeta = const VerificationMeta(
    'establishmentMeans',
  );
  late final GeneratedColumn<String> establishmentMeans = GeneratedColumn<String>(
    'establishment_means',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _observationsCountMeta = const VerificationMeta(
    'observationsCount',
  );
  late final GeneratedColumn<int> observationsCount = GeneratedColumn<int>(
    'observations_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _speciesTotalMeta = const VerificationMeta('speciesTotal');
  late final GeneratedColumn<int> speciesTotal = GeneratedColumn<int>(
    'species_total',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _speciesTotalFetchedAtMeta = const VerificationMeta(
    'speciesTotalFetchedAt',
  );
  late final GeneratedColumn<int> speciesTotalFetchedAt = GeneratedColumn<int>(
    'species_total_fetched_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _wikipediaUrlMeta = const VerificationMeta('wikipediaUrl');
  late final GeneratedColumn<String> wikipediaUrl = GeneratedColumn<String>(
    'wikipedia_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta('fetchedAt');
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _detailsFetchedAtMeta = const VerificationMeta('detailsFetchedAt');
  late final GeneratedColumn<int> detailsFetchedAt = GeneratedColumn<int>(
    'details_fetched_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _childrenFetchedAtMeta = const VerificationMeta(
    'childrenFetchedAt',
  );
  late final GeneratedColumn<int> childrenFetchedAt = GeneratedColumn<int>(
    'children_fetched_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    source,
    sourceId,
    scientificName,
    commonName,
    authority,
    rank,
    rankLevel,
    parentId,
    iconicGroup,
    isActive,
    successorIds,
    extinct,
    iucnStatus,
    establishmentMeans,
    observationsCount,
    speciesTotal,
    speciesTotalFetchedAt,
    wikipediaUrl,
    fetchedAt,
    detailsFetchedAt,
    childrenFetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'taxa';
  @override
  VerificationContext validateIntegrity(Insertable<TaxonRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta, source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('scientific_name')) {
      context.handle(
        _scientificNameMeta,
        scientificName.isAcceptableOrUnknown(data['scientific_name']!, _scientificNameMeta),
      );
    } else if (isInserting) {
      context.missing(_scientificNameMeta);
    }
    if (data.containsKey('common_name')) {
      context.handle(
        _commonNameMeta,
        commonName.isAcceptableOrUnknown(data['common_name']!, _commonNameMeta),
      );
    }
    if (data.containsKey('authority')) {
      context.handle(
        _authorityMeta,
        authority.isAcceptableOrUnknown(data['authority']!, _authorityMeta),
      );
    }
    if (data.containsKey('rank')) {
      context.handle(_rankMeta, rank.isAcceptableOrUnknown(data['rank']!, _rankMeta));
    } else if (isInserting) {
      context.missing(_rankMeta);
    }
    if (data.containsKey('rank_level')) {
      context.handle(
        _rankLevelMeta,
        rankLevel.isAcceptableOrUnknown(data['rank_level']!, _rankLevelMeta),
      );
    } else if (isInserting) {
      context.missing(_rankLevelMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('iconic_group')) {
      context.handle(
        _iconicGroupMeta,
        iconicGroup.isAcceptableOrUnknown(data['iconic_group']!, _iconicGroupMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('successor_ids')) {
      context.handle(
        _successorIdsMeta,
        successorIds.isAcceptableOrUnknown(data['successor_ids']!, _successorIdsMeta),
      );
    }
    if (data.containsKey('extinct')) {
      context.handle(_extinctMeta, extinct.isAcceptableOrUnknown(data['extinct']!, _extinctMeta));
    }
    if (data.containsKey('iucn_status')) {
      context.handle(
        _iucnStatusMeta,
        iucnStatus.isAcceptableOrUnknown(data['iucn_status']!, _iucnStatusMeta),
      );
    }
    if (data.containsKey('establishment_means')) {
      context.handle(
        _establishmentMeansMeta,
        establishmentMeans.isAcceptableOrUnknown(
          data['establishment_means']!,
          _establishmentMeansMeta,
        ),
      );
    }
    if (data.containsKey('observations_count')) {
      context.handle(
        _observationsCountMeta,
        observationsCount.isAcceptableOrUnknown(
          data['observations_count']!,
          _observationsCountMeta,
        ),
      );
    }
    if (data.containsKey('species_total')) {
      context.handle(
        _speciesTotalMeta,
        speciesTotal.isAcceptableOrUnknown(data['species_total']!, _speciesTotalMeta),
      );
    }
    if (data.containsKey('species_total_fetched_at')) {
      context.handle(
        _speciesTotalFetchedAtMeta,
        speciesTotalFetchedAt.isAcceptableOrUnknown(
          data['species_total_fetched_at']!,
          _speciesTotalFetchedAtMeta,
        ),
      );
    }
    if (data.containsKey('wikipedia_url')) {
      context.handle(
        _wikipediaUrlMeta,
        wikipediaUrl.isAcceptableOrUnknown(data['wikipedia_url']!, _wikipediaUrlMeta),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    if (data.containsKey('details_fetched_at')) {
      context.handle(
        _detailsFetchedAtMeta,
        detailsFetchedAt.isAcceptableOrUnknown(data['details_fetched_at']!, _detailsFetchedAtMeta),
      );
    }
    if (data.containsKey('children_fetched_at')) {
      context.handle(
        _childrenFetchedAtMeta,
        childrenFetchedAt.isAcceptableOrUnknown(
          data['children_fetched_at']!,
          _childrenFetchedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaxonRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaxonRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      scientificName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scientific_name'],
      )!,
      commonName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}common_name'],
      ),
      authority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}authority'],
      ),
      rank: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}rank'])!,
      rankLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rank_level'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      iconicGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}iconic_group'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      successorIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}successor_ids'],
      ),
      extinct: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}extinct'],
      )!,
      iucnStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}iucn_status'],
      ),
      establishmentMeans: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}establishment_means'],
      ),
      observationsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}observations_count'],
      ),
      speciesTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}species_total'],
      ),
      speciesTotalFetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}species_total_fetched_at'],
      ),
      wikipediaUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wikipedia_url'],
      ),
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fetched_at'],
      )!,
      detailsFetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}details_fetched_at'],
      ),
      childrenFetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}children_fetched_at'],
      ),
    );
  }

  @override
  Taxa createAlias(String alias) {
    return Taxa(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class TaxonRow extends DataClass implements Insertable<TaxonRow> {
  final String id;

  /// 'inat:12716'
  final String source;

  /// 'inat'
  final String sourceId;

  /// '12716'
  final String scientificName;

  /// 'Turdus merula'
  final String? commonName;

  /// preferred name for your language and region
  final String? authority;

  /// 'Linnaeus, 1758' (from Catalogue of Life when known)
  final String rank;

  /// 'species', 'complex', 'genus', 'subspecies', ...
  final double rankLevel;

  /// species 10, genus 20, family 30, ... kingdom 70
  final String? parentId;

  /// may point at a taxon not cached yet
  final String? iconicGroup;

  /// 'Aves', 'Insecta', 'Plantae', ... (UI groups)
  final bool isActive;
  final String? successorIds;

  /// JSON array of replacement taxon IDs when inactive
  final bool extinct;
  final String? iucnStatus;

  /// global IUCN Red List category: 'LC', 'VU', ...
  final String? establishmentMeans;

  /// in your region: 'native', 'introduced', 'endemic', ...
  final int? observationsCount;

  /// popularity signal for search ranking
  final int? speciesTotal;

  /// active species beneath this taxon
  final int? speciesTotalFetchedAt;
  final String? wikipediaUrl;
  final int fetchedAt;
  final int? detailsFetchedAt;

  /// NULL until the full record has been fetched
  final int? childrenFetchedAt;
  const TaxonRow({
    required this.id,
    required this.source,
    required this.sourceId,
    required this.scientificName,
    this.commonName,
    this.authority,
    required this.rank,
    required this.rankLevel,
    this.parentId,
    this.iconicGroup,
    required this.isActive,
    this.successorIds,
    required this.extinct,
    this.iucnStatus,
    this.establishmentMeans,
    this.observationsCount,
    this.speciesTotal,
    this.speciesTotalFetchedAt,
    this.wikipediaUrl,
    required this.fetchedAt,
    this.detailsFetchedAt,
    this.childrenFetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['source'] = Variable<String>(source);
    map['source_id'] = Variable<String>(sourceId);
    map['scientific_name'] = Variable<String>(scientificName);
    if (!nullToAbsent || commonName != null) {
      map['common_name'] = Variable<String>(commonName);
    }
    if (!nullToAbsent || authority != null) {
      map['authority'] = Variable<String>(authority);
    }
    map['rank'] = Variable<String>(rank);
    map['rank_level'] = Variable<double>(rankLevel);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    if (!nullToAbsent || iconicGroup != null) {
      map['iconic_group'] = Variable<String>(iconicGroup);
    }
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || successorIds != null) {
      map['successor_ids'] = Variable<String>(successorIds);
    }
    map['extinct'] = Variable<bool>(extinct);
    if (!nullToAbsent || iucnStatus != null) {
      map['iucn_status'] = Variable<String>(iucnStatus);
    }
    if (!nullToAbsent || establishmentMeans != null) {
      map['establishment_means'] = Variable<String>(establishmentMeans);
    }
    if (!nullToAbsent || observationsCount != null) {
      map['observations_count'] = Variable<int>(observationsCount);
    }
    if (!nullToAbsent || speciesTotal != null) {
      map['species_total'] = Variable<int>(speciesTotal);
    }
    if (!nullToAbsent || speciesTotalFetchedAt != null) {
      map['species_total_fetched_at'] = Variable<int>(speciesTotalFetchedAt);
    }
    if (!nullToAbsent || wikipediaUrl != null) {
      map['wikipedia_url'] = Variable<String>(wikipediaUrl);
    }
    map['fetched_at'] = Variable<int>(fetchedAt);
    if (!nullToAbsent || detailsFetchedAt != null) {
      map['details_fetched_at'] = Variable<int>(detailsFetchedAt);
    }
    if (!nullToAbsent || childrenFetchedAt != null) {
      map['children_fetched_at'] = Variable<int>(childrenFetchedAt);
    }
    return map;
  }

  TaxaCompanion toCompanion(bool nullToAbsent) {
    return TaxaCompanion(
      id: Value(id),
      source: Value(source),
      sourceId: Value(sourceId),
      scientificName: Value(scientificName),
      commonName: commonName == null && nullToAbsent ? const Value.absent() : Value(commonName),
      authority: authority == null && nullToAbsent ? const Value.absent() : Value(authority),
      rank: Value(rank),
      rankLevel: Value(rankLevel),
      parentId: parentId == null && nullToAbsent ? const Value.absent() : Value(parentId),
      iconicGroup: iconicGroup == null && nullToAbsent ? const Value.absent() : Value(iconicGroup),
      isActive: Value(isActive),
      successorIds: successorIds == null && nullToAbsent
          ? const Value.absent()
          : Value(successorIds),
      extinct: Value(extinct),
      iucnStatus: iucnStatus == null && nullToAbsent ? const Value.absent() : Value(iucnStatus),
      establishmentMeans: establishmentMeans == null && nullToAbsent
          ? const Value.absent()
          : Value(establishmentMeans),
      observationsCount: observationsCount == null && nullToAbsent
          ? const Value.absent()
          : Value(observationsCount),
      speciesTotal: speciesTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(speciesTotal),
      speciesTotalFetchedAt: speciesTotalFetchedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(speciesTotalFetchedAt),
      wikipediaUrl: wikipediaUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(wikipediaUrl),
      fetchedAt: Value(fetchedAt),
      detailsFetchedAt: detailsFetchedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(detailsFetchedAt),
      childrenFetchedAt: childrenFetchedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(childrenFetchedAt),
    );
  }

  factory TaxonRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaxonRow(
      id: serializer.fromJson<String>(json['id']),
      source: serializer.fromJson<String>(json['source']),
      sourceId: serializer.fromJson<String>(json['source_id']),
      scientificName: serializer.fromJson<String>(json['scientific_name']),
      commonName: serializer.fromJson<String?>(json['common_name']),
      authority: serializer.fromJson<String?>(json['authority']),
      rank: serializer.fromJson<String>(json['rank']),
      rankLevel: serializer.fromJson<double>(json['rank_level']),
      parentId: serializer.fromJson<String?>(json['parent_id']),
      iconicGroup: serializer.fromJson<String?>(json['iconic_group']),
      isActive: serializer.fromJson<bool>(json['is_active']),
      successorIds: serializer.fromJson<String?>(json['successor_ids']),
      extinct: serializer.fromJson<bool>(json['extinct']),
      iucnStatus: serializer.fromJson<String?>(json['iucn_status']),
      establishmentMeans: serializer.fromJson<String?>(json['establishment_means']),
      observationsCount: serializer.fromJson<int?>(json['observations_count']),
      speciesTotal: serializer.fromJson<int?>(json['species_total']),
      speciesTotalFetchedAt: serializer.fromJson<int?>(json['species_total_fetched_at']),
      wikipediaUrl: serializer.fromJson<String?>(json['wikipedia_url']),
      fetchedAt: serializer.fromJson<int>(json['fetched_at']),
      detailsFetchedAt: serializer.fromJson<int?>(json['details_fetched_at']),
      childrenFetchedAt: serializer.fromJson<int?>(json['children_fetched_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'source': serializer.toJson<String>(source),
      'source_id': serializer.toJson<String>(sourceId),
      'scientific_name': serializer.toJson<String>(scientificName),
      'common_name': serializer.toJson<String?>(commonName),
      'authority': serializer.toJson<String?>(authority),
      'rank': serializer.toJson<String>(rank),
      'rank_level': serializer.toJson<double>(rankLevel),
      'parent_id': serializer.toJson<String?>(parentId),
      'iconic_group': serializer.toJson<String?>(iconicGroup),
      'is_active': serializer.toJson<bool>(isActive),
      'successor_ids': serializer.toJson<String?>(successorIds),
      'extinct': serializer.toJson<bool>(extinct),
      'iucn_status': serializer.toJson<String?>(iucnStatus),
      'establishment_means': serializer.toJson<String?>(establishmentMeans),
      'observations_count': serializer.toJson<int?>(observationsCount),
      'species_total': serializer.toJson<int?>(speciesTotal),
      'species_total_fetched_at': serializer.toJson<int?>(speciesTotalFetchedAt),
      'wikipedia_url': serializer.toJson<String?>(wikipediaUrl),
      'fetched_at': serializer.toJson<int>(fetchedAt),
      'details_fetched_at': serializer.toJson<int?>(detailsFetchedAt),
      'children_fetched_at': serializer.toJson<int?>(childrenFetchedAt),
    };
  }

  TaxonRow copyWith({
    String? id,
    String? source,
    String? sourceId,
    String? scientificName,
    Value<String?> commonName = const Value.absent(),
    Value<String?> authority = const Value.absent(),
    String? rank,
    double? rankLevel,
    Value<String?> parentId = const Value.absent(),
    Value<String?> iconicGroup = const Value.absent(),
    bool? isActive,
    Value<String?> successorIds = const Value.absent(),
    bool? extinct,
    Value<String?> iucnStatus = const Value.absent(),
    Value<String?> establishmentMeans = const Value.absent(),
    Value<int?> observationsCount = const Value.absent(),
    Value<int?> speciesTotal = const Value.absent(),
    Value<int?> speciesTotalFetchedAt = const Value.absent(),
    Value<String?> wikipediaUrl = const Value.absent(),
    int? fetchedAt,
    Value<int?> detailsFetchedAt = const Value.absent(),
    Value<int?> childrenFetchedAt = const Value.absent(),
  }) => TaxonRow(
    id: id ?? this.id,
    source: source ?? this.source,
    sourceId: sourceId ?? this.sourceId,
    scientificName: scientificName ?? this.scientificName,
    commonName: commonName.present ? commonName.value : this.commonName,
    authority: authority.present ? authority.value : this.authority,
    rank: rank ?? this.rank,
    rankLevel: rankLevel ?? this.rankLevel,
    parentId: parentId.present ? parentId.value : this.parentId,
    iconicGroup: iconicGroup.present ? iconicGroup.value : this.iconicGroup,
    isActive: isActive ?? this.isActive,
    successorIds: successorIds.present ? successorIds.value : this.successorIds,
    extinct: extinct ?? this.extinct,
    iucnStatus: iucnStatus.present ? iucnStatus.value : this.iucnStatus,
    establishmentMeans: establishmentMeans.present
        ? establishmentMeans.value
        : this.establishmentMeans,
    observationsCount: observationsCount.present ? observationsCount.value : this.observationsCount,
    speciesTotal: speciesTotal.present ? speciesTotal.value : this.speciesTotal,
    speciesTotalFetchedAt: speciesTotalFetchedAt.present
        ? speciesTotalFetchedAt.value
        : this.speciesTotalFetchedAt,
    wikipediaUrl: wikipediaUrl.present ? wikipediaUrl.value : this.wikipediaUrl,
    fetchedAt: fetchedAt ?? this.fetchedAt,
    detailsFetchedAt: detailsFetchedAt.present ? detailsFetchedAt.value : this.detailsFetchedAt,
    childrenFetchedAt: childrenFetchedAt.present ? childrenFetchedAt.value : this.childrenFetchedAt,
  );
  TaxonRow copyWithCompanion(TaxaCompanion data) {
    return TaxonRow(
      id: data.id.present ? data.id.value : this.id,
      source: data.source.present ? data.source.value : this.source,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      scientificName: data.scientificName.present ? data.scientificName.value : this.scientificName,
      commonName: data.commonName.present ? data.commonName.value : this.commonName,
      authority: data.authority.present ? data.authority.value : this.authority,
      rank: data.rank.present ? data.rank.value : this.rank,
      rankLevel: data.rankLevel.present ? data.rankLevel.value : this.rankLevel,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      iconicGroup: data.iconicGroup.present ? data.iconicGroup.value : this.iconicGroup,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      successorIds: data.successorIds.present ? data.successorIds.value : this.successorIds,
      extinct: data.extinct.present ? data.extinct.value : this.extinct,
      iucnStatus: data.iucnStatus.present ? data.iucnStatus.value : this.iucnStatus,
      establishmentMeans: data.establishmentMeans.present
          ? data.establishmentMeans.value
          : this.establishmentMeans,
      observationsCount: data.observationsCount.present
          ? data.observationsCount.value
          : this.observationsCount,
      speciesTotal: data.speciesTotal.present ? data.speciesTotal.value : this.speciesTotal,
      speciesTotalFetchedAt: data.speciesTotalFetchedAt.present
          ? data.speciesTotalFetchedAt.value
          : this.speciesTotalFetchedAt,
      wikipediaUrl: data.wikipediaUrl.present ? data.wikipediaUrl.value : this.wikipediaUrl,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      detailsFetchedAt: data.detailsFetchedAt.present
          ? data.detailsFetchedAt.value
          : this.detailsFetchedAt,
      childrenFetchedAt: data.childrenFetchedAt.present
          ? data.childrenFetchedAt.value
          : this.childrenFetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaxonRow(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('sourceId: $sourceId, ')
          ..write('scientificName: $scientificName, ')
          ..write('commonName: $commonName, ')
          ..write('authority: $authority, ')
          ..write('rank: $rank, ')
          ..write('rankLevel: $rankLevel, ')
          ..write('parentId: $parentId, ')
          ..write('iconicGroup: $iconicGroup, ')
          ..write('isActive: $isActive, ')
          ..write('successorIds: $successorIds, ')
          ..write('extinct: $extinct, ')
          ..write('iucnStatus: $iucnStatus, ')
          ..write('establishmentMeans: $establishmentMeans, ')
          ..write('observationsCount: $observationsCount, ')
          ..write('speciesTotal: $speciesTotal, ')
          ..write('speciesTotalFetchedAt: $speciesTotalFetchedAt, ')
          ..write('wikipediaUrl: $wikipediaUrl, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('detailsFetchedAt: $detailsFetchedAt, ')
          ..write('childrenFetchedAt: $childrenFetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    source,
    sourceId,
    scientificName,
    commonName,
    authority,
    rank,
    rankLevel,
    parentId,
    iconicGroup,
    isActive,
    successorIds,
    extinct,
    iucnStatus,
    establishmentMeans,
    observationsCount,
    speciesTotal,
    speciesTotalFetchedAt,
    wikipediaUrl,
    fetchedAt,
    detailsFetchedAt,
    childrenFetchedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaxonRow &&
          other.id == this.id &&
          other.source == this.source &&
          other.sourceId == this.sourceId &&
          other.scientificName == this.scientificName &&
          other.commonName == this.commonName &&
          other.authority == this.authority &&
          other.rank == this.rank &&
          other.rankLevel == this.rankLevel &&
          other.parentId == this.parentId &&
          other.iconicGroup == this.iconicGroup &&
          other.isActive == this.isActive &&
          other.successorIds == this.successorIds &&
          other.extinct == this.extinct &&
          other.iucnStatus == this.iucnStatus &&
          other.establishmentMeans == this.establishmentMeans &&
          other.observationsCount == this.observationsCount &&
          other.speciesTotal == this.speciesTotal &&
          other.speciesTotalFetchedAt == this.speciesTotalFetchedAt &&
          other.wikipediaUrl == this.wikipediaUrl &&
          other.fetchedAt == this.fetchedAt &&
          other.detailsFetchedAt == this.detailsFetchedAt &&
          other.childrenFetchedAt == this.childrenFetchedAt);
}

class TaxaCompanion extends UpdateCompanion<TaxonRow> {
  final Value<String> id;
  final Value<String> source;
  final Value<String> sourceId;
  final Value<String> scientificName;
  final Value<String?> commonName;
  final Value<String?> authority;
  final Value<String> rank;
  final Value<double> rankLevel;
  final Value<String?> parentId;
  final Value<String?> iconicGroup;
  final Value<bool> isActive;
  final Value<String?> successorIds;
  final Value<bool> extinct;
  final Value<String?> iucnStatus;
  final Value<String?> establishmentMeans;
  final Value<int?> observationsCount;
  final Value<int?> speciesTotal;
  final Value<int?> speciesTotalFetchedAt;
  final Value<String?> wikipediaUrl;
  final Value<int> fetchedAt;
  final Value<int?> detailsFetchedAt;
  final Value<int?> childrenFetchedAt;
  final Value<int> rowid;
  const TaxaCompanion({
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.scientificName = const Value.absent(),
    this.commonName = const Value.absent(),
    this.authority = const Value.absent(),
    this.rank = const Value.absent(),
    this.rankLevel = const Value.absent(),
    this.parentId = const Value.absent(),
    this.iconicGroup = const Value.absent(),
    this.isActive = const Value.absent(),
    this.successorIds = const Value.absent(),
    this.extinct = const Value.absent(),
    this.iucnStatus = const Value.absent(),
    this.establishmentMeans = const Value.absent(),
    this.observationsCount = const Value.absent(),
    this.speciesTotal = const Value.absent(),
    this.speciesTotalFetchedAt = const Value.absent(),
    this.wikipediaUrl = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.detailsFetchedAt = const Value.absent(),
    this.childrenFetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaxaCompanion.insert({
    required String id,
    required String source,
    required String sourceId,
    required String scientificName,
    this.commonName = const Value.absent(),
    this.authority = const Value.absent(),
    required String rank,
    required double rankLevel,
    this.parentId = const Value.absent(),
    this.iconicGroup = const Value.absent(),
    this.isActive = const Value.absent(),
    this.successorIds = const Value.absent(),
    this.extinct = const Value.absent(),
    this.iucnStatus = const Value.absent(),
    this.establishmentMeans = const Value.absent(),
    this.observationsCount = const Value.absent(),
    this.speciesTotal = const Value.absent(),
    this.speciesTotalFetchedAt = const Value.absent(),
    this.wikipediaUrl = const Value.absent(),
    required int fetchedAt,
    this.detailsFetchedAt = const Value.absent(),
    this.childrenFetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       source = Value(source),
       sourceId = Value(sourceId),
       scientificName = Value(scientificName),
       rank = Value(rank),
       rankLevel = Value(rankLevel),
       fetchedAt = Value(fetchedAt);
  static Insertable<TaxonRow> custom({
    Expression<String>? id,
    Expression<String>? source,
    Expression<String>? sourceId,
    Expression<String>? scientificName,
    Expression<String>? commonName,
    Expression<String>? authority,
    Expression<String>? rank,
    Expression<double>? rankLevel,
    Expression<String>? parentId,
    Expression<String>? iconicGroup,
    Expression<bool>? isActive,
    Expression<String>? successorIds,
    Expression<bool>? extinct,
    Expression<String>? iucnStatus,
    Expression<String>? establishmentMeans,
    Expression<int>? observationsCount,
    Expression<int>? speciesTotal,
    Expression<int>? speciesTotalFetchedAt,
    Expression<String>? wikipediaUrl,
    Expression<int>? fetchedAt,
    Expression<int>? detailsFetchedAt,
    Expression<int>? childrenFetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (source != null) 'source': source,
      if (sourceId != null) 'source_id': sourceId,
      if (scientificName != null) 'scientific_name': scientificName,
      if (commonName != null) 'common_name': commonName,
      if (authority != null) 'authority': authority,
      if (rank != null) 'rank': rank,
      if (rankLevel != null) 'rank_level': rankLevel,
      if (parentId != null) 'parent_id': parentId,
      if (iconicGroup != null) 'iconic_group': iconicGroup,
      if (isActive != null) 'is_active': isActive,
      if (successorIds != null) 'successor_ids': successorIds,
      if (extinct != null) 'extinct': extinct,
      if (iucnStatus != null) 'iucn_status': iucnStatus,
      if (establishmentMeans != null) 'establishment_means': establishmentMeans,
      if (observationsCount != null) 'observations_count': observationsCount,
      if (speciesTotal != null) 'species_total': speciesTotal,
      if (speciesTotalFetchedAt != null) 'species_total_fetched_at': speciesTotalFetchedAt,
      if (wikipediaUrl != null) 'wikipedia_url': wikipediaUrl,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (detailsFetchedAt != null) 'details_fetched_at': detailsFetchedAt,
      if (childrenFetchedAt != null) 'children_fetched_at': childrenFetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaxaCompanion copyWith({
    Value<String>? id,
    Value<String>? source,
    Value<String>? sourceId,
    Value<String>? scientificName,
    Value<String?>? commonName,
    Value<String?>? authority,
    Value<String>? rank,
    Value<double>? rankLevel,
    Value<String?>? parentId,
    Value<String?>? iconicGroup,
    Value<bool>? isActive,
    Value<String?>? successorIds,
    Value<bool>? extinct,
    Value<String?>? iucnStatus,
    Value<String?>? establishmentMeans,
    Value<int?>? observationsCount,
    Value<int?>? speciesTotal,
    Value<int?>? speciesTotalFetchedAt,
    Value<String?>? wikipediaUrl,
    Value<int>? fetchedAt,
    Value<int?>? detailsFetchedAt,
    Value<int?>? childrenFetchedAt,
    Value<int>? rowid,
  }) {
    return TaxaCompanion(
      id: id ?? this.id,
      source: source ?? this.source,
      sourceId: sourceId ?? this.sourceId,
      scientificName: scientificName ?? this.scientificName,
      commonName: commonName ?? this.commonName,
      authority: authority ?? this.authority,
      rank: rank ?? this.rank,
      rankLevel: rankLevel ?? this.rankLevel,
      parentId: parentId ?? this.parentId,
      iconicGroup: iconicGroup ?? this.iconicGroup,
      isActive: isActive ?? this.isActive,
      successorIds: successorIds ?? this.successorIds,
      extinct: extinct ?? this.extinct,
      iucnStatus: iucnStatus ?? this.iucnStatus,
      establishmentMeans: establishmentMeans ?? this.establishmentMeans,
      observationsCount: observationsCount ?? this.observationsCount,
      speciesTotal: speciesTotal ?? this.speciesTotal,
      speciesTotalFetchedAt: speciesTotalFetchedAt ?? this.speciesTotalFetchedAt,
      wikipediaUrl: wikipediaUrl ?? this.wikipediaUrl,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      detailsFetchedAt: detailsFetchedAt ?? this.detailsFetchedAt,
      childrenFetchedAt: childrenFetchedAt ?? this.childrenFetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (scientificName.present) {
      map['scientific_name'] = Variable<String>(scientificName.value);
    }
    if (commonName.present) {
      map['common_name'] = Variable<String>(commonName.value);
    }
    if (authority.present) {
      map['authority'] = Variable<String>(authority.value);
    }
    if (rank.present) {
      map['rank'] = Variable<String>(rank.value);
    }
    if (rankLevel.present) {
      map['rank_level'] = Variable<double>(rankLevel.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (iconicGroup.present) {
      map['iconic_group'] = Variable<String>(iconicGroup.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (successorIds.present) {
      map['successor_ids'] = Variable<String>(successorIds.value);
    }
    if (extinct.present) {
      map['extinct'] = Variable<bool>(extinct.value);
    }
    if (iucnStatus.present) {
      map['iucn_status'] = Variable<String>(iucnStatus.value);
    }
    if (establishmentMeans.present) {
      map['establishment_means'] = Variable<String>(establishmentMeans.value);
    }
    if (observationsCount.present) {
      map['observations_count'] = Variable<int>(observationsCount.value);
    }
    if (speciesTotal.present) {
      map['species_total'] = Variable<int>(speciesTotal.value);
    }
    if (speciesTotalFetchedAt.present) {
      map['species_total_fetched_at'] = Variable<int>(speciesTotalFetchedAt.value);
    }
    if (wikipediaUrl.present) {
      map['wikipedia_url'] = Variable<String>(wikipediaUrl.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (detailsFetchedAt.present) {
      map['details_fetched_at'] = Variable<int>(detailsFetchedAt.value);
    }
    if (childrenFetchedAt.present) {
      map['children_fetched_at'] = Variable<int>(childrenFetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaxaCompanion(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('sourceId: $sourceId, ')
          ..write('scientificName: $scientificName, ')
          ..write('commonName: $commonName, ')
          ..write('authority: $authority, ')
          ..write('rank: $rank, ')
          ..write('rankLevel: $rankLevel, ')
          ..write('parentId: $parentId, ')
          ..write('iconicGroup: $iconicGroup, ')
          ..write('isActive: $isActive, ')
          ..write('successorIds: $successorIds, ')
          ..write('extinct: $extinct, ')
          ..write('iucnStatus: $iucnStatus, ')
          ..write('establishmentMeans: $establishmentMeans, ')
          ..write('observationsCount: $observationsCount, ')
          ..write('speciesTotal: $speciesTotal, ')
          ..write('speciesTotalFetchedAt: $speciesTotalFetchedAt, ')
          ..write('wikipediaUrl: $wikipediaUrl, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('detailsFetchedAt: $detailsFetchedAt, ')
          ..write('childrenFetchedAt: $childrenFetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TaxonAncestors extends Table with TableInfo<TaxonAncestors, TaxonAncestorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TaxonAncestors(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ancestorIdMeta = const VerificationMeta('ancestorId');
  late final GeneratedColumn<String> ancestorId = GeneratedColumn<String>(
    'ancestor_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _descendantIdMeta = const VerificationMeta('descendantId');
  late final GeneratedColumn<String> descendantId = GeneratedColumn<String>(
    'descendant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _depthMeta = const VerificationMeta('depth');
  late final GeneratedColumn<int> depth = GeneratedColumn<int>(
    'depth',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [ancestorId, descendantId, depth];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'taxon_ancestors';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaxonAncestorRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ancestor_id')) {
      context.handle(
        _ancestorIdMeta,
        ancestorId.isAcceptableOrUnknown(data['ancestor_id']!, _ancestorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ancestorIdMeta);
    }
    if (data.containsKey('descendant_id')) {
      context.handle(
        _descendantIdMeta,
        descendantId.isAcceptableOrUnknown(data['descendant_id']!, _descendantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_descendantIdMeta);
    }
    if (data.containsKey('depth')) {
      context.handle(_depthMeta, depth.isAcceptableOrUnknown(data['depth']!, _depthMeta));
    } else if (isInserting) {
      context.missing(_depthMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ancestorId, descendantId};
  @override
  TaxonAncestorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaxonAncestorRow(
      ancestorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ancestor_id'],
      )!,
      descendantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descendant_id'],
      )!,
      depth: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}depth'])!,
    );
  }

  @override
  TaxonAncestors createAlias(String alias) {
    return TaxonAncestors(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const ['PRIMARY KEY(ancestor_id, descendant_id)'];
  @override
  bool get dontWriteConstraints => true;
}

class TaxonAncestorRow extends DataClass implements Insertable<TaxonAncestorRow> {
  final String ancestorId;
  final String descendantId;
  final int depth;
  const TaxonAncestorRow({
    required this.ancestorId,
    required this.descendantId,
    required this.depth,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ancestor_id'] = Variable<String>(ancestorId);
    map['descendant_id'] = Variable<String>(descendantId);
    map['depth'] = Variable<int>(depth);
    return map;
  }

  TaxonAncestorsCompanion toCompanion(bool nullToAbsent) {
    return TaxonAncestorsCompanion(
      ancestorId: Value(ancestorId),
      descendantId: Value(descendantId),
      depth: Value(depth),
    );
  }

  factory TaxonAncestorRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaxonAncestorRow(
      ancestorId: serializer.fromJson<String>(json['ancestor_id']),
      descendantId: serializer.fromJson<String>(json['descendant_id']),
      depth: serializer.fromJson<int>(json['depth']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ancestor_id': serializer.toJson<String>(ancestorId),
      'descendant_id': serializer.toJson<String>(descendantId),
      'depth': serializer.toJson<int>(depth),
    };
  }

  TaxonAncestorRow copyWith({String? ancestorId, String? descendantId, int? depth}) =>
      TaxonAncestorRow(
        ancestorId: ancestorId ?? this.ancestorId,
        descendantId: descendantId ?? this.descendantId,
        depth: depth ?? this.depth,
      );
  TaxonAncestorRow copyWithCompanion(TaxonAncestorsCompanion data) {
    return TaxonAncestorRow(
      ancestorId: data.ancestorId.present ? data.ancestorId.value : this.ancestorId,
      descendantId: data.descendantId.present ? data.descendantId.value : this.descendantId,
      depth: data.depth.present ? data.depth.value : this.depth,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaxonAncestorRow(')
          ..write('ancestorId: $ancestorId, ')
          ..write('descendantId: $descendantId, ')
          ..write('depth: $depth')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ancestorId, descendantId, depth);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaxonAncestorRow &&
          other.ancestorId == this.ancestorId &&
          other.descendantId == this.descendantId &&
          other.depth == this.depth);
}

class TaxonAncestorsCompanion extends UpdateCompanion<TaxonAncestorRow> {
  final Value<String> ancestorId;
  final Value<String> descendantId;
  final Value<int> depth;
  const TaxonAncestorsCompanion({
    this.ancestorId = const Value.absent(),
    this.descendantId = const Value.absent(),
    this.depth = const Value.absent(),
  });
  TaxonAncestorsCompanion.insert({
    required String ancestorId,
    required String descendantId,
    required int depth,
  }) : ancestorId = Value(ancestorId),
       descendantId = Value(descendantId),
       depth = Value(depth);
  static Insertable<TaxonAncestorRow> custom({
    Expression<String>? ancestorId,
    Expression<String>? descendantId,
    Expression<int>? depth,
  }) {
    return RawValuesInsertable({
      if (ancestorId != null) 'ancestor_id': ancestorId,
      if (descendantId != null) 'descendant_id': descendantId,
      if (depth != null) 'depth': depth,
    });
  }

  TaxonAncestorsCompanion copyWith({
    Value<String>? ancestorId,
    Value<String>? descendantId,
    Value<int>? depth,
  }) {
    return TaxonAncestorsCompanion(
      ancestorId: ancestorId ?? this.ancestorId,
      descendantId: descendantId ?? this.descendantId,
      depth: depth ?? this.depth,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ancestorId.present) {
      map['ancestor_id'] = Variable<String>(ancestorId.value);
    }
    if (descendantId.present) {
      map['descendant_id'] = Variable<String>(descendantId.value);
    }
    if (depth.present) {
      map['depth'] = Variable<int>(depth.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaxonAncestorsCompanion(')
          ..write('ancestorId: $ancestorId, ')
          ..write('descendantId: $descendantId, ')
          ..write('depth: $depth')
          ..write(')'))
        .toString();
  }
}

class TaxonNames extends Table with TableInfo<TaxonNames, TaxonNameRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TaxonNames(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _taxonIdMeta = const VerificationMeta('taxonId');
  late final GeneratedColumn<String> taxonId = GeneratedColumn<String>(
    'taxon_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _isPreferredMeta = const VerificationMeta('isPreferred');
  late final GeneratedColumn<bool> isPreferred = GeneratedColumn<bool>(
    'is_preferred',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [taxonId, name, kind, locale, isPreferred, source];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'taxon_names';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaxonNameRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('taxon_id')) {
      context.handle(_taxonIdMeta, taxonId.isAcceptableOrUnknown(data['taxon_id']!, _taxonIdMeta));
    } else if (isInserting) {
      context.missing(_taxonIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('locale')) {
      context.handle(_localeMeta, locale.isAcceptableOrUnknown(data['locale']!, _localeMeta));
    }
    if (data.containsKey('is_preferred')) {
      context.handle(
        _isPreferredMeta,
        isPreferred.isAcceptableOrUnknown(data['is_preferred']!, _isPreferredMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta, source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {taxonId, name, kind, locale},
  ];
  @override
  TaxonNameRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaxonNameRow(
      taxonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}taxon_id'],
      )!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      )!,
      isPreferred: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_preferred'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  TaxonNames createAlias(String alias) {
    return TaxonNames(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['UNIQUE(taxon_id, name, kind, locale)'];
  @override
  bool get dontWriteConstraints => true;
}

class TaxonNameRow extends DataClass implements Insertable<TaxonNameRow> {
  final String taxonId;
  final String name;
  final String kind;

  /// 'common' | 'scientific' | 'synonym'
  final String locale;

  /// 'en'; '' for scientific names
  final bool isPreferred;
  final String source;
  const TaxonNameRow({
    required this.taxonId,
    required this.name,
    required this.kind,
    required this.locale,
    required this.isPreferred,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['taxon_id'] = Variable<String>(taxonId);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    map['locale'] = Variable<String>(locale);
    map['is_preferred'] = Variable<bool>(isPreferred);
    map['source'] = Variable<String>(source);
    return map;
  }

  TaxonNamesCompanion toCompanion(bool nullToAbsent) {
    return TaxonNamesCompanion(
      taxonId: Value(taxonId),
      name: Value(name),
      kind: Value(kind),
      locale: Value(locale),
      isPreferred: Value(isPreferred),
      source: Value(source),
    );
  }

  factory TaxonNameRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaxonNameRow(
      taxonId: serializer.fromJson<String>(json['taxon_id']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      locale: serializer.fromJson<String>(json['locale']),
      isPreferred: serializer.fromJson<bool>(json['is_preferred']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'taxon_id': serializer.toJson<String>(taxonId),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'locale': serializer.toJson<String>(locale),
      'is_preferred': serializer.toJson<bool>(isPreferred),
      'source': serializer.toJson<String>(source),
    };
  }

  TaxonNameRow copyWith({
    String? taxonId,
    String? name,
    String? kind,
    String? locale,
    bool? isPreferred,
    String? source,
  }) => TaxonNameRow(
    taxonId: taxonId ?? this.taxonId,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    locale: locale ?? this.locale,
    isPreferred: isPreferred ?? this.isPreferred,
    source: source ?? this.source,
  );
  TaxonNameRow copyWithCompanion(TaxonNamesCompanion data) {
    return TaxonNameRow(
      taxonId: data.taxonId.present ? data.taxonId.value : this.taxonId,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      locale: data.locale.present ? data.locale.value : this.locale,
      isPreferred: data.isPreferred.present ? data.isPreferred.value : this.isPreferred,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaxonNameRow(')
          ..write('taxonId: $taxonId, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('locale: $locale, ')
          ..write('isPreferred: $isPreferred, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(taxonId, name, kind, locale, isPreferred, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaxonNameRow &&
          other.taxonId == this.taxonId &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.locale == this.locale &&
          other.isPreferred == this.isPreferred &&
          other.source == this.source);
}

class TaxonNamesCompanion extends UpdateCompanion<TaxonNameRow> {
  final Value<String> taxonId;
  final Value<String> name;
  final Value<String> kind;
  final Value<String> locale;
  final Value<bool> isPreferred;
  final Value<String> source;
  final Value<int> rowid;
  const TaxonNamesCompanion({
    this.taxonId = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.locale = const Value.absent(),
    this.isPreferred = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaxonNamesCompanion.insert({
    required String taxonId,
    required String name,
    required String kind,
    this.locale = const Value.absent(),
    this.isPreferred = const Value.absent(),
    required String source,
    this.rowid = const Value.absent(),
  }) : taxonId = Value(taxonId),
       name = Value(name),
       kind = Value(kind),
       source = Value(source);
  static Insertable<TaxonNameRow> custom({
    Expression<String>? taxonId,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? locale,
    Expression<bool>? isPreferred,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (taxonId != null) 'taxon_id': taxonId,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (locale != null) 'locale': locale,
      if (isPreferred != null) 'is_preferred': isPreferred,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaxonNamesCompanion copyWith({
    Value<String>? taxonId,
    Value<String>? name,
    Value<String>? kind,
    Value<String>? locale,
    Value<bool>? isPreferred,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return TaxonNamesCompanion(
      taxonId: taxonId ?? this.taxonId,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      locale: locale ?? this.locale,
      isPreferred: isPreferred ?? this.isPreferred,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (taxonId.present) {
      map['taxon_id'] = Variable<String>(taxonId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (isPreferred.present) {
      map['is_preferred'] = Variable<bool>(isPreferred.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaxonNamesCompanion(')
          ..write('taxonId: $taxonId, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('locale: $locale, ')
          ..write('isPreferred: $isPreferred, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TaxonNamesFts extends Table
    with TableInfo<TaxonNamesFts, TaxonNamesFt>, VirtualTableInfo<TaxonNamesFts, TaxonNamesFt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TaxonNamesFts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'taxon_names_fts';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaxonNamesFt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  TaxonNamesFt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaxonNamesFt(
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
    );
  }

  @override
  TaxonNamesFts createAlias(String alias) {
    return TaxonNamesFts(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
  @override
  String get moduleAndArgs =>
      'fts5(name, content = \'taxon_names\', content_rowid = \'rowid\', tokenize = \'unicode61 remove_diacritics 2\', prefix = \'2 3\')';
}

class TaxonNamesFt extends DataClass implements Insertable<TaxonNamesFt> {
  final String name;
  const TaxonNamesFt({required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    return map;
  }

  TaxonNamesFtsCompanion toCompanion(bool nullToAbsent) {
    return TaxonNamesFtsCompanion(name: Value(name));
  }

  factory TaxonNamesFt.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaxonNamesFt(name: serializer.fromJson<String>(json['name']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'name': serializer.toJson<String>(name)};
  }

  TaxonNamesFt copyWith({String? name}) => TaxonNamesFt(name: name ?? this.name);
  TaxonNamesFt copyWithCompanion(TaxonNamesFtsCompanion data) {
    return TaxonNamesFt(name: data.name.present ? data.name.value : this.name);
  }

  @override
  String toString() {
    return (StringBuffer('TaxonNamesFt(')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => name.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is TaxonNamesFt && other.name == this.name);
}

class TaxonNamesFtsCompanion extends UpdateCompanion<TaxonNamesFt> {
  final Value<String> name;
  final Value<int> rowid;
  const TaxonNamesFtsCompanion({
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaxonNamesFtsCompanion.insert({required String name, this.rowid = const Value.absent()})
    : name = Value(name);
  static Insertable<TaxonNamesFt> custom({Expression<String>? name, Expression<int>? rowid}) {
    return RawValuesInsertable({if (name != null) 'name': name, if (rowid != null) 'rowid': rowid});
  }

  TaxonNamesFtsCompanion copyWith({Value<String>? name, Value<int>? rowid}) {
    return TaxonNamesFtsCompanion(name: name ?? this.name, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaxonNamesFtsCompanion(')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ExternalIds extends Table with TableInfo<ExternalIds, ExternalIdRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ExternalIds(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _taxonIdMeta = const VerificationMeta('taxonId');
  late final GeneratedColumn<String> taxonId = GeneratedColumn<String>(
    'taxon_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _systemMeta = const VerificationMeta('system');
  late final GeneratedColumn<String> system = GeneratedColumn<String>(
    'system',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _acceptedNameMeta = const VerificationMeta('acceptedName');
  late final GeneratedColumn<String> acceptedName = GeneratedColumn<String>(
    'accepted_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _matchTypeMeta = const VerificationMeta('matchType');
  late final GeneratedColumn<String> matchType = GeneratedColumn<String>(
    'match_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _checkedAtMeta = const VerificationMeta('checkedAt');
  late final GeneratedColumn<int> checkedAt = GeneratedColumn<int>(
    'checked_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    taxonId,
    system,
    value,
    acceptedName,
    matchType,
    checkedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'external_ids';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExternalIdRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('taxon_id')) {
      context.handle(_taxonIdMeta, taxonId.isAcceptableOrUnknown(data['taxon_id']!, _taxonIdMeta));
    } else if (isInserting) {
      context.missing(_taxonIdMeta);
    }
    if (data.containsKey('system')) {
      context.handle(_systemMeta, system.isAcceptableOrUnknown(data['system']!, _systemMeta));
    } else if (isInserting) {
      context.missing(_systemMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('accepted_name')) {
      context.handle(
        _acceptedNameMeta,
        acceptedName.isAcceptableOrUnknown(data['accepted_name']!, _acceptedNameMeta),
      );
    }
    if (data.containsKey('match_type')) {
      context.handle(
        _matchTypeMeta,
        matchType.isAcceptableOrUnknown(data['match_type']!, _matchTypeMeta),
      );
    }
    if (data.containsKey('checked_at')) {
      context.handle(
        _checkedAtMeta,
        checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_checkedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {taxonId, system};
  @override
  ExternalIdRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExternalIdRow(
      taxonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}taxon_id'],
      )!,
      system: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}system'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      acceptedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accepted_name'],
      ),
      matchType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_type'],
      ),
      checkedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}checked_at'],
      )!,
    );
  }

  @override
  ExternalIds createAlias(String alias) {
    return ExternalIds(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['PRIMARY KEY(taxon_id, system)'];
  @override
  bool get dontWriteConstraints => true;
}

class ExternalIdRow extends DataClass implements Insertable<ExternalIdRow> {
  final String taxonId;
  final String system;

  /// 'col' | 'gbif_legacy' | 'wikidata' | 'ott'
  final String value;

  /// '7CYVX' | '2490719' | 'Q25234' | '568572'
  final String? acceptedName;

  /// that system's accepted name, when it differs
  final String? matchType;

  /// 'EXACT' | 'FUZZY' | 'SYNONYM' | 'MANUAL' | 'NONE'
  final int checkedAt;
  const ExternalIdRow({
    required this.taxonId,
    required this.system,
    required this.value,
    this.acceptedName,
    this.matchType,
    required this.checkedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['taxon_id'] = Variable<String>(taxonId);
    map['system'] = Variable<String>(system);
    map['value'] = Variable<String>(value);
    if (!nullToAbsent || acceptedName != null) {
      map['accepted_name'] = Variable<String>(acceptedName);
    }
    if (!nullToAbsent || matchType != null) {
      map['match_type'] = Variable<String>(matchType);
    }
    map['checked_at'] = Variable<int>(checkedAt);
    return map;
  }

  ExternalIdsCompanion toCompanion(bool nullToAbsent) {
    return ExternalIdsCompanion(
      taxonId: Value(taxonId),
      system: Value(system),
      value: Value(value),
      acceptedName: acceptedName == null && nullToAbsent
          ? const Value.absent()
          : Value(acceptedName),
      matchType: matchType == null && nullToAbsent ? const Value.absent() : Value(matchType),
      checkedAt: Value(checkedAt),
    );
  }

  factory ExternalIdRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExternalIdRow(
      taxonId: serializer.fromJson<String>(json['taxon_id']),
      system: serializer.fromJson<String>(json['system']),
      value: serializer.fromJson<String>(json['value']),
      acceptedName: serializer.fromJson<String?>(json['accepted_name']),
      matchType: serializer.fromJson<String?>(json['match_type']),
      checkedAt: serializer.fromJson<int>(json['checked_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'taxon_id': serializer.toJson<String>(taxonId),
      'system': serializer.toJson<String>(system),
      'value': serializer.toJson<String>(value),
      'accepted_name': serializer.toJson<String?>(acceptedName),
      'match_type': serializer.toJson<String?>(matchType),
      'checked_at': serializer.toJson<int>(checkedAt),
    };
  }

  ExternalIdRow copyWith({
    String? taxonId,
    String? system,
    String? value,
    Value<String?> acceptedName = const Value.absent(),
    Value<String?> matchType = const Value.absent(),
    int? checkedAt,
  }) => ExternalIdRow(
    taxonId: taxonId ?? this.taxonId,
    system: system ?? this.system,
    value: value ?? this.value,
    acceptedName: acceptedName.present ? acceptedName.value : this.acceptedName,
    matchType: matchType.present ? matchType.value : this.matchType,
    checkedAt: checkedAt ?? this.checkedAt,
  );
  ExternalIdRow copyWithCompanion(ExternalIdsCompanion data) {
    return ExternalIdRow(
      taxonId: data.taxonId.present ? data.taxonId.value : this.taxonId,
      system: data.system.present ? data.system.value : this.system,
      value: data.value.present ? data.value.value : this.value,
      acceptedName: data.acceptedName.present ? data.acceptedName.value : this.acceptedName,
      matchType: data.matchType.present ? data.matchType.value : this.matchType,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExternalIdRow(')
          ..write('taxonId: $taxonId, ')
          ..write('system: $system, ')
          ..write('value: $value, ')
          ..write('acceptedName: $acceptedName, ')
          ..write('matchType: $matchType, ')
          ..write('checkedAt: $checkedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(taxonId, system, value, acceptedName, matchType, checkedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExternalIdRow &&
          other.taxonId == this.taxonId &&
          other.system == this.system &&
          other.value == this.value &&
          other.acceptedName == this.acceptedName &&
          other.matchType == this.matchType &&
          other.checkedAt == this.checkedAt);
}

class ExternalIdsCompanion extends UpdateCompanion<ExternalIdRow> {
  final Value<String> taxonId;
  final Value<String> system;
  final Value<String> value;
  final Value<String?> acceptedName;
  final Value<String?> matchType;
  final Value<int> checkedAt;
  final Value<int> rowid;
  const ExternalIdsCompanion({
    this.taxonId = const Value.absent(),
    this.system = const Value.absent(),
    this.value = const Value.absent(),
    this.acceptedName = const Value.absent(),
    this.matchType = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExternalIdsCompanion.insert({
    required String taxonId,
    required String system,
    required String value,
    this.acceptedName = const Value.absent(),
    this.matchType = const Value.absent(),
    required int checkedAt,
    this.rowid = const Value.absent(),
  }) : taxonId = Value(taxonId),
       system = Value(system),
       value = Value(value),
       checkedAt = Value(checkedAt);
  static Insertable<ExternalIdRow> custom({
    Expression<String>? taxonId,
    Expression<String>? system,
    Expression<String>? value,
    Expression<String>? acceptedName,
    Expression<String>? matchType,
    Expression<int>? checkedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (taxonId != null) 'taxon_id': taxonId,
      if (system != null) 'system': system,
      if (value != null) 'value': value,
      if (acceptedName != null) 'accepted_name': acceptedName,
      if (matchType != null) 'match_type': matchType,
      if (checkedAt != null) 'checked_at': checkedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExternalIdsCompanion copyWith({
    Value<String>? taxonId,
    Value<String>? system,
    Value<String>? value,
    Value<String?>? acceptedName,
    Value<String?>? matchType,
    Value<int>? checkedAt,
    Value<int>? rowid,
  }) {
    return ExternalIdsCompanion(
      taxonId: taxonId ?? this.taxonId,
      system: system ?? this.system,
      value: value ?? this.value,
      acceptedName: acceptedName ?? this.acceptedName,
      matchType: matchType ?? this.matchType,
      checkedAt: checkedAt ?? this.checkedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (taxonId.present) {
      map['taxon_id'] = Variable<String>(taxonId.value);
    }
    if (system.present) {
      map['system'] = Variable<String>(system.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (acceptedName.present) {
      map['accepted_name'] = Variable<String>(acceptedName.value);
    }
    if (matchType.present) {
      map['match_type'] = Variable<String>(matchType.value);
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<int>(checkedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExternalIdsCompanion(')
          ..write('taxonId: $taxonId, ')
          ..write('system: $system, ')
          ..write('value: $value, ')
          ..write('acceptedName: $acceptedName, ')
          ..write('matchType: $matchType, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TaxonPhotos extends Table with TableInfo<TaxonPhotos, TaxonPhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TaxonPhotos(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _taxonIdMeta = const VerificationMeta('taxonId');
  late final GeneratedColumn<String> taxonId = GeneratedColumn<String>(
    'taxon_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _photoIdMeta = const VerificationMeta('photoId');
  late final GeneratedColumn<String> photoId = GeneratedColumn<String>(
    'photo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta('position');
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _urlSquareMeta = const VerificationMeta('urlSquare');
  late final GeneratedColumn<String> urlSquare = GeneratedColumn<String>(
    'url_square',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _urlMediumMeta = const VerificationMeta('urlMedium');
  late final GeneratedColumn<String> urlMedium = GeneratedColumn<String>(
    'url_medium',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _urlLargeMeta = const VerificationMeta('urlLarge');
  late final GeneratedColumn<String> urlLarge = GeneratedColumn<String>(
    'url_large',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _licenseMeta = const VerificationMeta('license');
  late final GeneratedColumn<String> license = GeneratedColumn<String>(
    'license',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _attributionMeta = const VerificationMeta('attribution');
  late final GeneratedColumn<String> attribution = GeneratedColumn<String>(
    'attribution',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta('sourceUrl');
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta('fetchedAt');
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    taxonId,
    photoId,
    position,
    urlSquare,
    urlMedium,
    urlLarge,
    license,
    attribution,
    source,
    sourceUrl,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'taxon_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaxonPhotoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('taxon_id')) {
      context.handle(_taxonIdMeta, taxonId.isAcceptableOrUnknown(data['taxon_id']!, _taxonIdMeta));
    } else if (isInserting) {
      context.missing(_taxonIdMeta);
    }
    if (data.containsKey('photo_id')) {
      context.handle(_photoIdMeta, photoId.isAcceptableOrUnknown(data['photo_id']!, _photoIdMeta));
    } else if (isInserting) {
      context.missing(_photoIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('url_square')) {
      context.handle(
        _urlSquareMeta,
        urlSquare.isAcceptableOrUnknown(data['url_square']!, _urlSquareMeta),
      );
    }
    if (data.containsKey('url_medium')) {
      context.handle(
        _urlMediumMeta,
        urlMedium.isAcceptableOrUnknown(data['url_medium']!, _urlMediumMeta),
      );
    }
    if (data.containsKey('url_large')) {
      context.handle(
        _urlLargeMeta,
        urlLarge.isAcceptableOrUnknown(data['url_large']!, _urlLargeMeta),
      );
    }
    if (data.containsKey('license')) {
      context.handle(_licenseMeta, license.isAcceptableOrUnknown(data['license']!, _licenseMeta));
    } else if (isInserting) {
      context.missing(_licenseMeta);
    }
    if (data.containsKey('attribution')) {
      context.handle(
        _attributionMeta,
        attribution.isAcceptableOrUnknown(data['attribution']!, _attributionMeta),
      );
    } else if (isInserting) {
      context.missing(_attributionMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta, source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {taxonId, photoId};
  @override
  TaxonPhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaxonPhotoRow(
      taxonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}taxon_id'],
      )!,
      photoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      urlSquare: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url_square'],
      ),
      urlMedium: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url_medium'],
      ),
      urlLarge: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url_large'],
      ),
      license: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license'],
      )!,
      attribution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attribution'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  TaxonPhotos createAlias(String alias) {
    return TaxonPhotos(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['PRIMARY KEY(taxon_id, photo_id)'];
  @override
  bool get dontWriteConstraints => true;
}

class TaxonPhotoRow extends DataClass implements Insertable<TaxonPhotoRow> {
  final String taxonId;
  final String photoId;

  /// 'inat-photo:356885346' | 'commons:File:...'
  final int position;

  /// 0 = default photo
  final String? urlSquare;
  final String? urlMedium;
  final String? urlLarge;
  final String license;

  /// 'cc0' | 'cc-by' | 'cc-by-sa' | 'cc-by-nc' | 'cc-by-nc-sa'
  final String attribution;

  /// '(c) Luiz Lapa, some rights reserved (CC BY)'
  final String source;

  /// 'inat' | 'commons'
  final String? sourceUrl;
  final int fetchedAt;
  const TaxonPhotoRow({
    required this.taxonId,
    required this.photoId,
    required this.position,
    this.urlSquare,
    this.urlMedium,
    this.urlLarge,
    required this.license,
    required this.attribution,
    required this.source,
    this.sourceUrl,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['taxon_id'] = Variable<String>(taxonId);
    map['photo_id'] = Variable<String>(photoId);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || urlSquare != null) {
      map['url_square'] = Variable<String>(urlSquare);
    }
    if (!nullToAbsent || urlMedium != null) {
      map['url_medium'] = Variable<String>(urlMedium);
    }
    if (!nullToAbsent || urlLarge != null) {
      map['url_large'] = Variable<String>(urlLarge);
    }
    map['license'] = Variable<String>(license);
    map['attribution'] = Variable<String>(attribution);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    map['fetched_at'] = Variable<int>(fetchedAt);
    return map;
  }

  TaxonPhotosCompanion toCompanion(bool nullToAbsent) {
    return TaxonPhotosCompanion(
      taxonId: Value(taxonId),
      photoId: Value(photoId),
      position: Value(position),
      urlSquare: urlSquare == null && nullToAbsent ? const Value.absent() : Value(urlSquare),
      urlMedium: urlMedium == null && nullToAbsent ? const Value.absent() : Value(urlMedium),
      urlLarge: urlLarge == null && nullToAbsent ? const Value.absent() : Value(urlLarge),
      license: Value(license),
      attribution: Value(attribution),
      source: Value(source),
      sourceUrl: sourceUrl == null && nullToAbsent ? const Value.absent() : Value(sourceUrl),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory TaxonPhotoRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaxonPhotoRow(
      taxonId: serializer.fromJson<String>(json['taxon_id']),
      photoId: serializer.fromJson<String>(json['photo_id']),
      position: serializer.fromJson<int>(json['position']),
      urlSquare: serializer.fromJson<String?>(json['url_square']),
      urlMedium: serializer.fromJson<String?>(json['url_medium']),
      urlLarge: serializer.fromJson<String?>(json['url_large']),
      license: serializer.fromJson<String>(json['license']),
      attribution: serializer.fromJson<String>(json['attribution']),
      source: serializer.fromJson<String>(json['source']),
      sourceUrl: serializer.fromJson<String?>(json['source_url']),
      fetchedAt: serializer.fromJson<int>(json['fetched_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'taxon_id': serializer.toJson<String>(taxonId),
      'photo_id': serializer.toJson<String>(photoId),
      'position': serializer.toJson<int>(position),
      'url_square': serializer.toJson<String?>(urlSquare),
      'url_medium': serializer.toJson<String?>(urlMedium),
      'url_large': serializer.toJson<String?>(urlLarge),
      'license': serializer.toJson<String>(license),
      'attribution': serializer.toJson<String>(attribution),
      'source': serializer.toJson<String>(source),
      'source_url': serializer.toJson<String?>(sourceUrl),
      'fetched_at': serializer.toJson<int>(fetchedAt),
    };
  }

  TaxonPhotoRow copyWith({
    String? taxonId,
    String? photoId,
    int? position,
    Value<String?> urlSquare = const Value.absent(),
    Value<String?> urlMedium = const Value.absent(),
    Value<String?> urlLarge = const Value.absent(),
    String? license,
    String? attribution,
    String? source,
    Value<String?> sourceUrl = const Value.absent(),
    int? fetchedAt,
  }) => TaxonPhotoRow(
    taxonId: taxonId ?? this.taxonId,
    photoId: photoId ?? this.photoId,
    position: position ?? this.position,
    urlSquare: urlSquare.present ? urlSquare.value : this.urlSquare,
    urlMedium: urlMedium.present ? urlMedium.value : this.urlMedium,
    urlLarge: urlLarge.present ? urlLarge.value : this.urlLarge,
    license: license ?? this.license,
    attribution: attribution ?? this.attribution,
    source: source ?? this.source,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  TaxonPhotoRow copyWithCompanion(TaxonPhotosCompanion data) {
    return TaxonPhotoRow(
      taxonId: data.taxonId.present ? data.taxonId.value : this.taxonId,
      photoId: data.photoId.present ? data.photoId.value : this.photoId,
      position: data.position.present ? data.position.value : this.position,
      urlSquare: data.urlSquare.present ? data.urlSquare.value : this.urlSquare,
      urlMedium: data.urlMedium.present ? data.urlMedium.value : this.urlMedium,
      urlLarge: data.urlLarge.present ? data.urlLarge.value : this.urlLarge,
      license: data.license.present ? data.license.value : this.license,
      attribution: data.attribution.present ? data.attribution.value : this.attribution,
      source: data.source.present ? data.source.value : this.source,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaxonPhotoRow(')
          ..write('taxonId: $taxonId, ')
          ..write('photoId: $photoId, ')
          ..write('position: $position, ')
          ..write('urlSquare: $urlSquare, ')
          ..write('urlMedium: $urlMedium, ')
          ..write('urlLarge: $urlLarge, ')
          ..write('license: $license, ')
          ..write('attribution: $attribution, ')
          ..write('source: $source, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    taxonId,
    photoId,
    position,
    urlSquare,
    urlMedium,
    urlLarge,
    license,
    attribution,
    source,
    sourceUrl,
    fetchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaxonPhotoRow &&
          other.taxonId == this.taxonId &&
          other.photoId == this.photoId &&
          other.position == this.position &&
          other.urlSquare == this.urlSquare &&
          other.urlMedium == this.urlMedium &&
          other.urlLarge == this.urlLarge &&
          other.license == this.license &&
          other.attribution == this.attribution &&
          other.source == this.source &&
          other.sourceUrl == this.sourceUrl &&
          other.fetchedAt == this.fetchedAt);
}

class TaxonPhotosCompanion extends UpdateCompanion<TaxonPhotoRow> {
  final Value<String> taxonId;
  final Value<String> photoId;
  final Value<int> position;
  final Value<String?> urlSquare;
  final Value<String?> urlMedium;
  final Value<String?> urlLarge;
  final Value<String> license;
  final Value<String> attribution;
  final Value<String> source;
  final Value<String?> sourceUrl;
  final Value<int> fetchedAt;
  final Value<int> rowid;
  const TaxonPhotosCompanion({
    this.taxonId = const Value.absent(),
    this.photoId = const Value.absent(),
    this.position = const Value.absent(),
    this.urlSquare = const Value.absent(),
    this.urlMedium = const Value.absent(),
    this.urlLarge = const Value.absent(),
    this.license = const Value.absent(),
    this.attribution = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaxonPhotosCompanion.insert({
    required String taxonId,
    required String photoId,
    this.position = const Value.absent(),
    this.urlSquare = const Value.absent(),
    this.urlMedium = const Value.absent(),
    this.urlLarge = const Value.absent(),
    required String license,
    required String attribution,
    required String source,
    this.sourceUrl = const Value.absent(),
    required int fetchedAt,
    this.rowid = const Value.absent(),
  }) : taxonId = Value(taxonId),
       photoId = Value(photoId),
       license = Value(license),
       attribution = Value(attribution),
       source = Value(source),
       fetchedAt = Value(fetchedAt);
  static Insertable<TaxonPhotoRow> custom({
    Expression<String>? taxonId,
    Expression<String>? photoId,
    Expression<int>? position,
    Expression<String>? urlSquare,
    Expression<String>? urlMedium,
    Expression<String>? urlLarge,
    Expression<String>? license,
    Expression<String>? attribution,
    Expression<String>? source,
    Expression<String>? sourceUrl,
    Expression<int>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (taxonId != null) 'taxon_id': taxonId,
      if (photoId != null) 'photo_id': photoId,
      if (position != null) 'position': position,
      if (urlSquare != null) 'url_square': urlSquare,
      if (urlMedium != null) 'url_medium': urlMedium,
      if (urlLarge != null) 'url_large': urlLarge,
      if (license != null) 'license': license,
      if (attribution != null) 'attribution': attribution,
      if (source != null) 'source': source,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaxonPhotosCompanion copyWith({
    Value<String>? taxonId,
    Value<String>? photoId,
    Value<int>? position,
    Value<String?>? urlSquare,
    Value<String?>? urlMedium,
    Value<String?>? urlLarge,
    Value<String>? license,
    Value<String>? attribution,
    Value<String>? source,
    Value<String?>? sourceUrl,
    Value<int>? fetchedAt,
    Value<int>? rowid,
  }) {
    return TaxonPhotosCompanion(
      taxonId: taxonId ?? this.taxonId,
      photoId: photoId ?? this.photoId,
      position: position ?? this.position,
      urlSquare: urlSquare ?? this.urlSquare,
      urlMedium: urlMedium ?? this.urlMedium,
      urlLarge: urlLarge ?? this.urlLarge,
      license: license ?? this.license,
      attribution: attribution ?? this.attribution,
      source: source ?? this.source,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (taxonId.present) {
      map['taxon_id'] = Variable<String>(taxonId.value);
    }
    if (photoId.present) {
      map['photo_id'] = Variable<String>(photoId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (urlSquare.present) {
      map['url_square'] = Variable<String>(urlSquare.value);
    }
    if (urlMedium.present) {
      map['url_medium'] = Variable<String>(urlMedium.value);
    }
    if (urlLarge.present) {
      map['url_large'] = Variable<String>(urlLarge.value);
    }
    if (license.present) {
      map['license'] = Variable<String>(license.value);
    }
    if (attribution.present) {
      map['attribution'] = Variable<String>(attribution.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaxonPhotosCompanion(')
          ..write('taxonId: $taxonId, ')
          ..write('photoId: $photoId, ')
          ..write('position: $position, ')
          ..write('urlSquare: $urlSquare, ')
          ..write('urlMedium: $urlMedium, ')
          ..write('urlLarge: $urlLarge, ')
          ..write('license: $license, ')
          ..write('attribution: $attribution, ')
          ..write('source: $source, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TaxonSummaries extends Table with TableInfo<TaxonSummaries, TaxonSummaryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TaxonSummaries(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _taxonIdMeta = const VerificationMeta('taxonId');
  late final GeneratedColumn<String> taxonId = GeneratedColumn<String>(
    'taxon_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta('sourceUrl');
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _licenseMeta = const VerificationMeta('license');
  late final GeneratedColumn<String> license = GeneratedColumn<String>(
    'license',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta('fetchedAt');
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    taxonId,
    locale,
    body,
    source,
    sourceUrl,
    license,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'taxon_summaries';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaxonSummaryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('taxon_id')) {
      context.handle(_taxonIdMeta, taxonId.isAcceptableOrUnknown(data['taxon_id']!, _taxonIdMeta));
    } else if (isInserting) {
      context.missing(_taxonIdMeta);
    }
    if (data.containsKey('locale')) {
      context.handle(_localeMeta, locale.isAcceptableOrUnknown(data['locale']!, _localeMeta));
    } else if (isInserting) {
      context.missing(_localeMeta);
    }
    if (data.containsKey('body')) {
      context.handle(_bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta, source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('license')) {
      context.handle(_licenseMeta, license.isAcceptableOrUnknown(data['license']!, _licenseMeta));
    } else if (isInserting) {
      context.missing(_licenseMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {taxonId, locale};
  @override
  TaxonSummaryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaxonSummaryRow(
      taxonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}taxon_id'],
      )!,
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      )!,
      body: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      license: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  TaxonSummaries createAlias(String alias) {
    return TaxonSummaries(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['PRIMARY KEY(taxon_id, locale)'];
  @override
  bool get dontWriteConstraints => true;
}

class TaxonSummaryRow extends DataClass implements Insertable<TaxonSummaryRow> {
  final String taxonId;
  final String locale;
  final String body;
  final String source;

  /// 'wikipedia'
  final String? sourceUrl;
  final String license;

  /// 'CC BY-SA 4.0'
  final int fetchedAt;
  const TaxonSummaryRow({
    required this.taxonId,
    required this.locale,
    required this.body,
    required this.source,
    this.sourceUrl,
    required this.license,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['taxon_id'] = Variable<String>(taxonId);
    map['locale'] = Variable<String>(locale);
    map['body'] = Variable<String>(body);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    map['license'] = Variable<String>(license);
    map['fetched_at'] = Variable<int>(fetchedAt);
    return map;
  }

  TaxonSummariesCompanion toCompanion(bool nullToAbsent) {
    return TaxonSummariesCompanion(
      taxonId: Value(taxonId),
      locale: Value(locale),
      body: Value(body),
      source: Value(source),
      sourceUrl: sourceUrl == null && nullToAbsent ? const Value.absent() : Value(sourceUrl),
      license: Value(license),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory TaxonSummaryRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaxonSummaryRow(
      taxonId: serializer.fromJson<String>(json['taxon_id']),
      locale: serializer.fromJson<String>(json['locale']),
      body: serializer.fromJson<String>(json['body']),
      source: serializer.fromJson<String>(json['source']),
      sourceUrl: serializer.fromJson<String?>(json['source_url']),
      license: serializer.fromJson<String>(json['license']),
      fetchedAt: serializer.fromJson<int>(json['fetched_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'taxon_id': serializer.toJson<String>(taxonId),
      'locale': serializer.toJson<String>(locale),
      'body': serializer.toJson<String>(body),
      'source': serializer.toJson<String>(source),
      'source_url': serializer.toJson<String?>(sourceUrl),
      'license': serializer.toJson<String>(license),
      'fetched_at': serializer.toJson<int>(fetchedAt),
    };
  }

  TaxonSummaryRow copyWith({
    String? taxonId,
    String? locale,
    String? body,
    String? source,
    Value<String?> sourceUrl = const Value.absent(),
    String? license,
    int? fetchedAt,
  }) => TaxonSummaryRow(
    taxonId: taxonId ?? this.taxonId,
    locale: locale ?? this.locale,
    body: body ?? this.body,
    source: source ?? this.source,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    license: license ?? this.license,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  TaxonSummaryRow copyWithCompanion(TaxonSummariesCompanion data) {
    return TaxonSummaryRow(
      taxonId: data.taxonId.present ? data.taxonId.value : this.taxonId,
      locale: data.locale.present ? data.locale.value : this.locale,
      body: data.body.present ? data.body.value : this.body,
      source: data.source.present ? data.source.value : this.source,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      license: data.license.present ? data.license.value : this.license,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaxonSummaryRow(')
          ..write('taxonId: $taxonId, ')
          ..write('locale: $locale, ')
          ..write('body: $body, ')
          ..write('source: $source, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('license: $license, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(taxonId, locale, body, source, sourceUrl, license, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaxonSummaryRow &&
          other.taxonId == this.taxonId &&
          other.locale == this.locale &&
          other.body == this.body &&
          other.source == this.source &&
          other.sourceUrl == this.sourceUrl &&
          other.license == this.license &&
          other.fetchedAt == this.fetchedAt);
}

class TaxonSummariesCompanion extends UpdateCompanion<TaxonSummaryRow> {
  final Value<String> taxonId;
  final Value<String> locale;
  final Value<String> body;
  final Value<String> source;
  final Value<String?> sourceUrl;
  final Value<String> license;
  final Value<int> fetchedAt;
  final Value<int> rowid;
  const TaxonSummariesCompanion({
    this.taxonId = const Value.absent(),
    this.locale = const Value.absent(),
    this.body = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.license = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaxonSummariesCompanion.insert({
    required String taxonId,
    required String locale,
    required String body,
    required String source,
    this.sourceUrl = const Value.absent(),
    required String license,
    required int fetchedAt,
    this.rowid = const Value.absent(),
  }) : taxonId = Value(taxonId),
       locale = Value(locale),
       body = Value(body),
       source = Value(source),
       license = Value(license),
       fetchedAt = Value(fetchedAt);
  static Insertable<TaxonSummaryRow> custom({
    Expression<String>? taxonId,
    Expression<String>? locale,
    Expression<String>? body,
    Expression<String>? source,
    Expression<String>? sourceUrl,
    Expression<String>? license,
    Expression<int>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (taxonId != null) 'taxon_id': taxonId,
      if (locale != null) 'locale': locale,
      if (body != null) 'body': body,
      if (source != null) 'source': source,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (license != null) 'license': license,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaxonSummariesCompanion copyWith({
    Value<String>? taxonId,
    Value<String>? locale,
    Value<String>? body,
    Value<String>? source,
    Value<String?>? sourceUrl,
    Value<String>? license,
    Value<int>? fetchedAt,
    Value<int>? rowid,
  }) {
    return TaxonSummariesCompanion(
      taxonId: taxonId ?? this.taxonId,
      locale: locale ?? this.locale,
      body: body ?? this.body,
      source: source ?? this.source,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      license: license ?? this.license,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (taxonId.present) {
      map['taxon_id'] = Variable<String>(taxonId.value);
    }
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (license.present) {
      map['license'] = Variable<String>(license.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaxonSummariesCompanion(')
          ..write('taxonId: $taxonId, ')
          ..write('locale: $locale, ')
          ..write('body: $body, ')
          ..write('source: $source, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('license: $license, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Places extends Table with TableInfo<Places, PlaceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Places(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta('latitude');
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta('longitude');
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _radiusMMeta = const VerificationMeta('radiusM');
  late final GeneratedColumn<double> radiusM = GeneratedColumn<double>(
    'radius_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    latitude,
    longitude,
    radiusM,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'places';
  @override
  VerificationContext validateIntegrity(Insertable<PlaceRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('radius_m')) {
      context.handle(_radiusMMeta, radiusM.isAcceptableOrUnknown(data['radius_m']!, _radiusMMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlaceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaceRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      radiusM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}radius_m'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  Places createAlias(String alias) {
    return Places(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class PlaceRow extends DataClass implements Insertable<PlaceRow> {
  final String id;

  /// UUIDv7
  final String name;
  final double? latitude;
  final double? longitude;
  final double? radiusM;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  const PlaceRow({
    required this.id,
    required this.name,
    this.latitude,
    this.longitude,
    this.radiusM,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || radiusM != null) {
      map['radius_m'] = Variable<double>(radiusM);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  PlacesCompanion toCompanion(bool nullToAbsent) {
    return PlacesCompanion(
      id: Value(id),
      name: Value(name),
      latitude: latitude == null && nullToAbsent ? const Value.absent() : Value(latitude),
      longitude: longitude == null && nullToAbsent ? const Value.absent() : Value(longitude),
      radiusM: radiusM == null && nullToAbsent ? const Value.absent() : Value(radiusM),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
    );
  }

  factory PlaceRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaceRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      radiusM: serializer.fromJson<double?>(json['radius_m']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'radius_m': serializer.toJson<double?>(radiusM),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
    };
  }

  PlaceRow copyWith({
    String? id,
    String? name,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<double?> radiusM = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
  }) => PlaceRow(
    id: id ?? this.id,
    name: name ?? this.name,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    radiusM: radiusM.present ? radiusM.value : this.radiusM,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  PlaceRow copyWithCompanion(PlacesCompanion data) {
    return PlaceRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      radiusM: data.radiusM.present ? data.radiusM.value : this.radiusM,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaceRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('radiusM: $radiusM, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, latitude, longitude, radiusM, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaceRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.radiusM == this.radiusM &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PlacesCompanion extends UpdateCompanion<PlaceRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<double?> radiusM;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const PlacesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.radiusM = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlacesCompanion.insert({
    required String id,
    required String name,
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.radiusM = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PlaceRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? radiusM,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (radiusM != null) 'radius_m': radiusM,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlacesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<double?>? radiusM,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PlacesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusM: radiusM ?? this.radiusM,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (radiusM.present) {
      map['radius_m'] = Variable<double>(radiusM.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlacesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('radiusM: $radiusM, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Sightings extends Table with TableInfo<Sightings, SightingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Sightings(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _taxonIdMeta = const VerificationMeta('taxonId');
  late final GeneratedColumn<String> taxonId = GeneratedColumn<String>(
    'taxon_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES taxa(id)',
  );
  static const VerificationMeta _recordedNameMeta = const VerificationMeta('recordedName');
  late final GeneratedColumn<String> recordedName = GeneratedColumn<String>(
    'recorded_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _recordedCommonNameMeta = const VerificationMeta(
    'recordedCommonName',
  );
  late final GeneratedColumn<String> recordedCommonName = GeneratedColumn<String>(
    'recorded_common_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _recordedTaxonRefMeta = const VerificationMeta('recordedTaxonRef');
  late final GeneratedColumn<String> recordedTaxonRef = GeneratedColumn<String>(
    'recorded_taxon_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _recordedRankMeta = const VerificationMeta('recordedRank');
  late final GeneratedColumn<String> recordedRank = GeneratedColumn<String>(
    'recorded_rank',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _observedAtMeta = const VerificationMeta('observedAt');
  late final GeneratedColumn<int> observedAt = GeneratedColumn<int>(
    'observed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _observedOffsetMinMeta = const VerificationMeta(
    'observedOffsetMin',
  );
  late final GeneratedColumn<int> observedOffsetMin = GeneratedColumn<int>(
    'observed_offset_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _datePrecisionMeta = const VerificationMeta('datePrecision');
  late final GeneratedColumn<String> datePrecision = GeneratedColumn<String>(
    'date_precision',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'minute\'',
    defaultValue: const CustomExpression('\'minute\''),
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta('latitude');
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta('longitude');
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _accuracyMMeta = const VerificationMeta('accuracyM');
  late final GeneratedColumn<double> accuracyM = GeneratedColumn<double>(
    'accuracy_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _placeIdMeta = const VerificationMeta('placeId');
  late final GeneratedColumn<String> placeId = GeneratedColumn<String>(
    'place_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES places(id)',
  );
  static const VerificationMeta _placeLabelMeta = const VerificationMeta('placeLabel');
  late final GeneratedColumn<String> placeLabel = GeneratedColumn<String>(
    'place_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _individualCountMeta = const VerificationMeta('individualCount');
  late final GeneratedColumn<int> individualCount = GeneratedColumn<int>(
    'individual_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _evidenceMeta = const VerificationMeta('evidence');
  late final GeneratedColumn<String> evidence = GeneratedColumn<String>(
    'evidence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'seen\'',
    defaultValue: const CustomExpression('\'seen\''),
  );
  static const VerificationMeta _isWildMeta = const VerificationMeta('isWild');
  late final GeneratedColumn<bool> isWild = GeneratedColumn<bool>(
    'is_wild',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    taxonId,
    recordedName,
    recordedCommonName,
    recordedTaxonRef,
    recordedRank,
    observedAt,
    observedOffsetMin,
    datePrecision,
    latitude,
    longitude,
    accuracyM,
    placeId,
    placeLabel,
    individualCount,
    evidence,
    isWild,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sightings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SightingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('taxon_id')) {
      context.handle(_taxonIdMeta, taxonId.isAcceptableOrUnknown(data['taxon_id']!, _taxonIdMeta));
    }
    if (data.containsKey('recorded_name')) {
      context.handle(
        _recordedNameMeta,
        recordedName.isAcceptableOrUnknown(data['recorded_name']!, _recordedNameMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedNameMeta);
    }
    if (data.containsKey('recorded_common_name')) {
      context.handle(
        _recordedCommonNameMeta,
        recordedCommonName.isAcceptableOrUnknown(
          data['recorded_common_name']!,
          _recordedCommonNameMeta,
        ),
      );
    }
    if (data.containsKey('recorded_taxon_ref')) {
      context.handle(
        _recordedTaxonRefMeta,
        recordedTaxonRef.isAcceptableOrUnknown(data['recorded_taxon_ref']!, _recordedTaxonRefMeta),
      );
    }
    if (data.containsKey('recorded_rank')) {
      context.handle(
        _recordedRankMeta,
        recordedRank.isAcceptableOrUnknown(data['recorded_rank']!, _recordedRankMeta),
      );
    }
    if (data.containsKey('observed_at')) {
      context.handle(
        _observedAtMeta,
        observedAt.isAcceptableOrUnknown(data['observed_at']!, _observedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_observedAtMeta);
    }
    if (data.containsKey('observed_offset_min')) {
      context.handle(
        _observedOffsetMinMeta,
        observedOffsetMin.isAcceptableOrUnknown(
          data['observed_offset_min']!,
          _observedOffsetMinMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_observedOffsetMinMeta);
    }
    if (data.containsKey('date_precision')) {
      context.handle(
        _datePrecisionMeta,
        datePrecision.isAcceptableOrUnknown(data['date_precision']!, _datePrecisionMeta),
      );
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('accuracy_m')) {
      context.handle(
        _accuracyMMeta,
        accuracyM.isAcceptableOrUnknown(data['accuracy_m']!, _accuracyMMeta),
      );
    }
    if (data.containsKey('place_id')) {
      context.handle(_placeIdMeta, placeId.isAcceptableOrUnknown(data['place_id']!, _placeIdMeta));
    }
    if (data.containsKey('place_label')) {
      context.handle(
        _placeLabelMeta,
        placeLabel.isAcceptableOrUnknown(data['place_label']!, _placeLabelMeta),
      );
    }
    if (data.containsKey('individual_count')) {
      context.handle(
        _individualCountMeta,
        individualCount.isAcceptableOrUnknown(data['individual_count']!, _individualCountMeta),
      );
    }
    if (data.containsKey('evidence')) {
      context.handle(
        _evidenceMeta,
        evidence.isAcceptableOrUnknown(data['evidence']!, _evidenceMeta),
      );
    }
    if (data.containsKey('is_wild')) {
      context.handle(_isWildMeta, isWild.isAcceptableOrUnknown(data['is_wild']!, _isWildMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(_notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SightingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SightingRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      taxonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}taxon_id'],
      ),
      recordedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recorded_name'],
      )!,
      recordedCommonName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recorded_common_name'],
      ),
      recordedTaxonRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recorded_taxon_ref'],
      ),
      recordedRank: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recorded_rank'],
      ),
      observedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}observed_at'],
      )!,
      observedOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}observed_offset_min'],
      )!,
      datePrecision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_precision'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      accuracyM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy_m'],
      ),
      placeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place_id'],
      ),
      placeLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place_label'],
      ),
      individualCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}individual_count'],
      ),
      evidence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}evidence'],
      )!,
      isWild: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_wild'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  Sightings createAlias(String alias) {
    return Sightings(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SightingRow extends DataClass implements Insertable<SightingRow> {
  final String id;

  /// UUIDv7
  final String? taxonId;

  /// current interpretation; NULL = unidentified
  final String recordedName;

  /// as recorded: 'Troglodytes troglodytes' or 'wren sp.'
  final String? recordedCommonName;
  final String? recordedTaxonRef;

  /// taxon ID at recording time, e.g. 'inat:145363'
  final String? recordedRank;
  final int observedAt;

  /// UTC
  final int observedOffsetMin;

  /// UTC offset where it was seen, in minutes
  final String datePrecision;

  /// 'minute' | 'day' | 'month' | 'year'
  final double? latitude;
  final double? longitude;
  final double? accuracyM;
  final String? placeId;
  final String? placeLabel;

  /// 'Garden'
  final int? individualCount;

  /// NULL = not counted
  final String evidence;

  /// how you detected it: 'seen' | 'heard' | 'sign' | 'other'
  final bool isWild;

  /// 0 = captive or cultivated
  final String? notes;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  const SightingRow({
    required this.id,
    this.taxonId,
    required this.recordedName,
    this.recordedCommonName,
    this.recordedTaxonRef,
    this.recordedRank,
    required this.observedAt,
    required this.observedOffsetMin,
    required this.datePrecision,
    this.latitude,
    this.longitude,
    this.accuracyM,
    this.placeId,
    this.placeLabel,
    this.individualCount,
    required this.evidence,
    required this.isWild,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || taxonId != null) {
      map['taxon_id'] = Variable<String>(taxonId);
    }
    map['recorded_name'] = Variable<String>(recordedName);
    if (!nullToAbsent || recordedCommonName != null) {
      map['recorded_common_name'] = Variable<String>(recordedCommonName);
    }
    if (!nullToAbsent || recordedTaxonRef != null) {
      map['recorded_taxon_ref'] = Variable<String>(recordedTaxonRef);
    }
    if (!nullToAbsent || recordedRank != null) {
      map['recorded_rank'] = Variable<String>(recordedRank);
    }
    map['observed_at'] = Variable<int>(observedAt);
    map['observed_offset_min'] = Variable<int>(observedOffsetMin);
    map['date_precision'] = Variable<String>(datePrecision);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || accuracyM != null) {
      map['accuracy_m'] = Variable<double>(accuracyM);
    }
    if (!nullToAbsent || placeId != null) {
      map['place_id'] = Variable<String>(placeId);
    }
    if (!nullToAbsent || placeLabel != null) {
      map['place_label'] = Variable<String>(placeLabel);
    }
    if (!nullToAbsent || individualCount != null) {
      map['individual_count'] = Variable<int>(individualCount);
    }
    map['evidence'] = Variable<String>(evidence);
    map['is_wild'] = Variable<bool>(isWild);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  SightingsCompanion toCompanion(bool nullToAbsent) {
    return SightingsCompanion(
      id: Value(id),
      taxonId: taxonId == null && nullToAbsent ? const Value.absent() : Value(taxonId),
      recordedName: Value(recordedName),
      recordedCommonName: recordedCommonName == null && nullToAbsent
          ? const Value.absent()
          : Value(recordedCommonName),
      recordedTaxonRef: recordedTaxonRef == null && nullToAbsent
          ? const Value.absent()
          : Value(recordedTaxonRef),
      recordedRank: recordedRank == null && nullToAbsent
          ? const Value.absent()
          : Value(recordedRank),
      observedAt: Value(observedAt),
      observedOffsetMin: Value(observedOffsetMin),
      datePrecision: Value(datePrecision),
      latitude: latitude == null && nullToAbsent ? const Value.absent() : Value(latitude),
      longitude: longitude == null && nullToAbsent ? const Value.absent() : Value(longitude),
      accuracyM: accuracyM == null && nullToAbsent ? const Value.absent() : Value(accuracyM),
      placeId: placeId == null && nullToAbsent ? const Value.absent() : Value(placeId),
      placeLabel: placeLabel == null && nullToAbsent ? const Value.absent() : Value(placeLabel),
      individualCount: individualCount == null && nullToAbsent
          ? const Value.absent()
          : Value(individualCount),
      evidence: Value(evidence),
      isWild: Value(isWild),
      notes: notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
    );
  }

  factory SightingRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SightingRow(
      id: serializer.fromJson<String>(json['id']),
      taxonId: serializer.fromJson<String?>(json['taxon_id']),
      recordedName: serializer.fromJson<String>(json['recorded_name']),
      recordedCommonName: serializer.fromJson<String?>(json['recorded_common_name']),
      recordedTaxonRef: serializer.fromJson<String?>(json['recorded_taxon_ref']),
      recordedRank: serializer.fromJson<String?>(json['recorded_rank']),
      observedAt: serializer.fromJson<int>(json['observed_at']),
      observedOffsetMin: serializer.fromJson<int>(json['observed_offset_min']),
      datePrecision: serializer.fromJson<String>(json['date_precision']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      accuracyM: serializer.fromJson<double?>(json['accuracy_m']),
      placeId: serializer.fromJson<String?>(json['place_id']),
      placeLabel: serializer.fromJson<String?>(json['place_label']),
      individualCount: serializer.fromJson<int?>(json['individual_count']),
      evidence: serializer.fromJson<String>(json['evidence']),
      isWild: serializer.fromJson<bool>(json['is_wild']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'taxon_id': serializer.toJson<String?>(taxonId),
      'recorded_name': serializer.toJson<String>(recordedName),
      'recorded_common_name': serializer.toJson<String?>(recordedCommonName),
      'recorded_taxon_ref': serializer.toJson<String?>(recordedTaxonRef),
      'recorded_rank': serializer.toJson<String?>(recordedRank),
      'observed_at': serializer.toJson<int>(observedAt),
      'observed_offset_min': serializer.toJson<int>(observedOffsetMin),
      'date_precision': serializer.toJson<String>(datePrecision),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'accuracy_m': serializer.toJson<double?>(accuracyM),
      'place_id': serializer.toJson<String?>(placeId),
      'place_label': serializer.toJson<String?>(placeLabel),
      'individual_count': serializer.toJson<int?>(individualCount),
      'evidence': serializer.toJson<String>(evidence),
      'is_wild': serializer.toJson<bool>(isWild),
      'notes': serializer.toJson<String?>(notes),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
    };
  }

  SightingRow copyWith({
    String? id,
    Value<String?> taxonId = const Value.absent(),
    String? recordedName,
    Value<String?> recordedCommonName = const Value.absent(),
    Value<String?> recordedTaxonRef = const Value.absent(),
    Value<String?> recordedRank = const Value.absent(),
    int? observedAt,
    int? observedOffsetMin,
    String? datePrecision,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<double?> accuracyM = const Value.absent(),
    Value<String?> placeId = const Value.absent(),
    Value<String?> placeLabel = const Value.absent(),
    Value<int?> individualCount = const Value.absent(),
    String? evidence,
    bool? isWild,
    Value<String?> notes = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
  }) => SightingRow(
    id: id ?? this.id,
    taxonId: taxonId.present ? taxonId.value : this.taxonId,
    recordedName: recordedName ?? this.recordedName,
    recordedCommonName: recordedCommonName.present
        ? recordedCommonName.value
        : this.recordedCommonName,
    recordedTaxonRef: recordedTaxonRef.present ? recordedTaxonRef.value : this.recordedTaxonRef,
    recordedRank: recordedRank.present ? recordedRank.value : this.recordedRank,
    observedAt: observedAt ?? this.observedAt,
    observedOffsetMin: observedOffsetMin ?? this.observedOffsetMin,
    datePrecision: datePrecision ?? this.datePrecision,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    accuracyM: accuracyM.present ? accuracyM.value : this.accuracyM,
    placeId: placeId.present ? placeId.value : this.placeId,
    placeLabel: placeLabel.present ? placeLabel.value : this.placeLabel,
    individualCount: individualCount.present ? individualCount.value : this.individualCount,
    evidence: evidence ?? this.evidence,
    isWild: isWild ?? this.isWild,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  SightingRow copyWithCompanion(SightingsCompanion data) {
    return SightingRow(
      id: data.id.present ? data.id.value : this.id,
      taxonId: data.taxonId.present ? data.taxonId.value : this.taxonId,
      recordedName: data.recordedName.present ? data.recordedName.value : this.recordedName,
      recordedCommonName: data.recordedCommonName.present
          ? data.recordedCommonName.value
          : this.recordedCommonName,
      recordedTaxonRef: data.recordedTaxonRef.present
          ? data.recordedTaxonRef.value
          : this.recordedTaxonRef,
      recordedRank: data.recordedRank.present ? data.recordedRank.value : this.recordedRank,
      observedAt: data.observedAt.present ? data.observedAt.value : this.observedAt,
      observedOffsetMin: data.observedOffsetMin.present
          ? data.observedOffsetMin.value
          : this.observedOffsetMin,
      datePrecision: data.datePrecision.present ? data.datePrecision.value : this.datePrecision,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracyM: data.accuracyM.present ? data.accuracyM.value : this.accuracyM,
      placeId: data.placeId.present ? data.placeId.value : this.placeId,
      placeLabel: data.placeLabel.present ? data.placeLabel.value : this.placeLabel,
      individualCount: data.individualCount.present
          ? data.individualCount.value
          : this.individualCount,
      evidence: data.evidence.present ? data.evidence.value : this.evidence,
      isWild: data.isWild.present ? data.isWild.value : this.isWild,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SightingRow(')
          ..write('id: $id, ')
          ..write('taxonId: $taxonId, ')
          ..write('recordedName: $recordedName, ')
          ..write('recordedCommonName: $recordedCommonName, ')
          ..write('recordedTaxonRef: $recordedTaxonRef, ')
          ..write('recordedRank: $recordedRank, ')
          ..write('observedAt: $observedAt, ')
          ..write('observedOffsetMin: $observedOffsetMin, ')
          ..write('datePrecision: $datePrecision, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('placeId: $placeId, ')
          ..write('placeLabel: $placeLabel, ')
          ..write('individualCount: $individualCount, ')
          ..write('evidence: $evidence, ')
          ..write('isWild: $isWild, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    taxonId,
    recordedName,
    recordedCommonName,
    recordedTaxonRef,
    recordedRank,
    observedAt,
    observedOffsetMin,
    datePrecision,
    latitude,
    longitude,
    accuracyM,
    placeId,
    placeLabel,
    individualCount,
    evidence,
    isWild,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SightingRow &&
          other.id == this.id &&
          other.taxonId == this.taxonId &&
          other.recordedName == this.recordedName &&
          other.recordedCommonName == this.recordedCommonName &&
          other.recordedTaxonRef == this.recordedTaxonRef &&
          other.recordedRank == this.recordedRank &&
          other.observedAt == this.observedAt &&
          other.observedOffsetMin == this.observedOffsetMin &&
          other.datePrecision == this.datePrecision &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracyM == this.accuracyM &&
          other.placeId == this.placeId &&
          other.placeLabel == this.placeLabel &&
          other.individualCount == this.individualCount &&
          other.evidence == this.evidence &&
          other.isWild == this.isWild &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class SightingsCompanion extends UpdateCompanion<SightingRow> {
  final Value<String> id;
  final Value<String?> taxonId;
  final Value<String> recordedName;
  final Value<String?> recordedCommonName;
  final Value<String?> recordedTaxonRef;
  final Value<String?> recordedRank;
  final Value<int> observedAt;
  final Value<int> observedOffsetMin;
  final Value<String> datePrecision;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<double?> accuracyM;
  final Value<String?> placeId;
  final Value<String?> placeLabel;
  final Value<int?> individualCount;
  final Value<String> evidence;
  final Value<bool> isWild;
  final Value<String?> notes;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const SightingsCompanion({
    this.id = const Value.absent(),
    this.taxonId = const Value.absent(),
    this.recordedName = const Value.absent(),
    this.recordedCommonName = const Value.absent(),
    this.recordedTaxonRef = const Value.absent(),
    this.recordedRank = const Value.absent(),
    this.observedAt = const Value.absent(),
    this.observedOffsetMin = const Value.absent(),
    this.datePrecision = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.placeId = const Value.absent(),
    this.placeLabel = const Value.absent(),
    this.individualCount = const Value.absent(),
    this.evidence = const Value.absent(),
    this.isWild = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SightingsCompanion.insert({
    required String id,
    this.taxonId = const Value.absent(),
    required String recordedName,
    this.recordedCommonName = const Value.absent(),
    this.recordedTaxonRef = const Value.absent(),
    this.recordedRank = const Value.absent(),
    required int observedAt,
    required int observedOffsetMin,
    this.datePrecision = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.placeId = const Value.absent(),
    this.placeLabel = const Value.absent(),
    this.individualCount = const Value.absent(),
    this.evidence = const Value.absent(),
    this.isWild = const Value.absent(),
    this.notes = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       recordedName = Value(recordedName),
       observedAt = Value(observedAt),
       observedOffsetMin = Value(observedOffsetMin),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<SightingRow> custom({
    Expression<String>? id,
    Expression<String>? taxonId,
    Expression<String>? recordedName,
    Expression<String>? recordedCommonName,
    Expression<String>? recordedTaxonRef,
    Expression<String>? recordedRank,
    Expression<int>? observedAt,
    Expression<int>? observedOffsetMin,
    Expression<String>? datePrecision,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracyM,
    Expression<String>? placeId,
    Expression<String>? placeLabel,
    Expression<int>? individualCount,
    Expression<String>? evidence,
    Expression<bool>? isWild,
    Expression<String>? notes,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (taxonId != null) 'taxon_id': taxonId,
      if (recordedName != null) 'recorded_name': recordedName,
      if (recordedCommonName != null) 'recorded_common_name': recordedCommonName,
      if (recordedTaxonRef != null) 'recorded_taxon_ref': recordedTaxonRef,
      if (recordedRank != null) 'recorded_rank': recordedRank,
      if (observedAt != null) 'observed_at': observedAt,
      if (observedOffsetMin != null) 'observed_offset_min': observedOffsetMin,
      if (datePrecision != null) 'date_precision': datePrecision,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracyM != null) 'accuracy_m': accuracyM,
      if (placeId != null) 'place_id': placeId,
      if (placeLabel != null) 'place_label': placeLabel,
      if (individualCount != null) 'individual_count': individualCount,
      if (evidence != null) 'evidence': evidence,
      if (isWild != null) 'is_wild': isWild,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SightingsCompanion copyWith({
    Value<String>? id,
    Value<String?>? taxonId,
    Value<String>? recordedName,
    Value<String?>? recordedCommonName,
    Value<String?>? recordedTaxonRef,
    Value<String?>? recordedRank,
    Value<int>? observedAt,
    Value<int>? observedOffsetMin,
    Value<String>? datePrecision,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<double?>? accuracyM,
    Value<String?>? placeId,
    Value<String?>? placeLabel,
    Value<int?>? individualCount,
    Value<String>? evidence,
    Value<bool>? isWild,
    Value<String?>? notes,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return SightingsCompanion(
      id: id ?? this.id,
      taxonId: taxonId ?? this.taxonId,
      recordedName: recordedName ?? this.recordedName,
      recordedCommonName: recordedCommonName ?? this.recordedCommonName,
      recordedTaxonRef: recordedTaxonRef ?? this.recordedTaxonRef,
      recordedRank: recordedRank ?? this.recordedRank,
      observedAt: observedAt ?? this.observedAt,
      observedOffsetMin: observedOffsetMin ?? this.observedOffsetMin,
      datePrecision: datePrecision ?? this.datePrecision,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracyM: accuracyM ?? this.accuracyM,
      placeId: placeId ?? this.placeId,
      placeLabel: placeLabel ?? this.placeLabel,
      individualCount: individualCount ?? this.individualCount,
      evidence: evidence ?? this.evidence,
      isWild: isWild ?? this.isWild,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (taxonId.present) {
      map['taxon_id'] = Variable<String>(taxonId.value);
    }
    if (recordedName.present) {
      map['recorded_name'] = Variable<String>(recordedName.value);
    }
    if (recordedCommonName.present) {
      map['recorded_common_name'] = Variable<String>(recordedCommonName.value);
    }
    if (recordedTaxonRef.present) {
      map['recorded_taxon_ref'] = Variable<String>(recordedTaxonRef.value);
    }
    if (recordedRank.present) {
      map['recorded_rank'] = Variable<String>(recordedRank.value);
    }
    if (observedAt.present) {
      map['observed_at'] = Variable<int>(observedAt.value);
    }
    if (observedOffsetMin.present) {
      map['observed_offset_min'] = Variable<int>(observedOffsetMin.value);
    }
    if (datePrecision.present) {
      map['date_precision'] = Variable<String>(datePrecision.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracyM.present) {
      map['accuracy_m'] = Variable<double>(accuracyM.value);
    }
    if (placeId.present) {
      map['place_id'] = Variable<String>(placeId.value);
    }
    if (placeLabel.present) {
      map['place_label'] = Variable<String>(placeLabel.value);
    }
    if (individualCount.present) {
      map['individual_count'] = Variable<int>(individualCount.value);
    }
    if (evidence.present) {
      map['evidence'] = Variable<String>(evidence.value);
    }
    if (isWild.present) {
      map['is_wild'] = Variable<bool>(isWild.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SightingsCompanion(')
          ..write('id: $id, ')
          ..write('taxonId: $taxonId, ')
          ..write('recordedName: $recordedName, ')
          ..write('recordedCommonName: $recordedCommonName, ')
          ..write('recordedTaxonRef: $recordedTaxonRef, ')
          ..write('recordedRank: $recordedRank, ')
          ..write('observedAt: $observedAt, ')
          ..write('observedOffsetMin: $observedOffsetMin, ')
          ..write('datePrecision: $datePrecision, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('placeId: $placeId, ')
          ..write('placeLabel: $placeLabel, ')
          ..write('individualCount: $individualCount, ')
          ..write('evidence: $evidence, ')
          ..write('isWild: $isWild, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SightingPhotos extends Table with TableInfo<SightingPhotos, SightingPhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SightingPhotos(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _sightingIdMeta = const VerificationMeta('sightingId');
  late final GeneratedColumn<String> sightingId = GeneratedColumn<String>(
    'sighting_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES sightings(id)',
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta('filePath');
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _takenAtMeta = const VerificationMeta('takenAt');
  late final GeneratedColumn<int> takenAt = GeneratedColumn<int>(
    'taken_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sightingId,
    filePath,
    width,
    height,
    takenAt,
    createdAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sighting_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<SightingPhotoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sighting_id')) {
      context.handle(
        _sightingIdMeta,
        sightingId.isAcceptableOrUnknown(data['sighting_id']!, _sightingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sightingIdMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('width')) {
      context.handle(_widthMeta, width.isAcceptableOrUnknown(data['width']!, _widthMeta));
    }
    if (data.containsKey('height')) {
      context.handle(_heightMeta, height.isAcceptableOrUnknown(data['height']!, _heightMeta));
    }
    if (data.containsKey('taken_at')) {
      context.handle(_takenAtMeta, takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SightingPhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SightingPhotoRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      sightingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sighting_id'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      width: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}width']),
      height: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}height']),
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}taken_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  SightingPhotos createAlias(String alias) {
    return SightingPhotos(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SightingPhotoRow extends DataClass implements Insertable<SightingPhotoRow> {
  final String id;

  /// UUIDv7
  final String sightingId;
  final String filePath;

  /// relative to the app's documents directory
  final int? width;
  final int? height;
  final int? takenAt;
  final int createdAt;
  final int? deletedAt;
  const SightingPhotoRow({
    required this.id,
    required this.sightingId,
    required this.filePath,
    this.width,
    this.height,
    this.takenAt,
    required this.createdAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sighting_id'] = Variable<String>(sightingId);
    map['file_path'] = Variable<String>(filePath);
    if (!nullToAbsent || width != null) {
      map['width'] = Variable<int>(width);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<int>(height);
    }
    if (!nullToAbsent || takenAt != null) {
      map['taken_at'] = Variable<int>(takenAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  SightingPhotosCompanion toCompanion(bool nullToAbsent) {
    return SightingPhotosCompanion(
      id: Value(id),
      sightingId: Value(sightingId),
      filePath: Value(filePath),
      width: width == null && nullToAbsent ? const Value.absent() : Value(width),
      height: height == null && nullToAbsent ? const Value.absent() : Value(height),
      takenAt: takenAt == null && nullToAbsent ? const Value.absent() : Value(takenAt),
      createdAt: Value(createdAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
    );
  }

  factory SightingPhotoRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SightingPhotoRow(
      id: serializer.fromJson<String>(json['id']),
      sightingId: serializer.fromJson<String>(json['sighting_id']),
      filePath: serializer.fromJson<String>(json['file_path']),
      width: serializer.fromJson<int?>(json['width']),
      height: serializer.fromJson<int?>(json['height']),
      takenAt: serializer.fromJson<int?>(json['taken_at']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sighting_id': serializer.toJson<String>(sightingId),
      'file_path': serializer.toJson<String>(filePath),
      'width': serializer.toJson<int?>(width),
      'height': serializer.toJson<int?>(height),
      'taken_at': serializer.toJson<int?>(takenAt),
      'created_at': serializer.toJson<int>(createdAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
    };
  }

  SightingPhotoRow copyWith({
    String? id,
    String? sightingId,
    String? filePath,
    Value<int?> width = const Value.absent(),
    Value<int?> height = const Value.absent(),
    Value<int?> takenAt = const Value.absent(),
    int? createdAt,
    Value<int?> deletedAt = const Value.absent(),
  }) => SightingPhotoRow(
    id: id ?? this.id,
    sightingId: sightingId ?? this.sightingId,
    filePath: filePath ?? this.filePath,
    width: width.present ? width.value : this.width,
    height: height.present ? height.value : this.height,
    takenAt: takenAt.present ? takenAt.value : this.takenAt,
    createdAt: createdAt ?? this.createdAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  SightingPhotoRow copyWithCompanion(SightingPhotosCompanion data) {
    return SightingPhotoRow(
      id: data.id.present ? data.id.value : this.id,
      sightingId: data.sightingId.present ? data.sightingId.value : this.sightingId,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SightingPhotoRow(')
          ..write('id: $id, ')
          ..write('sightingId: $sightingId, ')
          ..write('filePath: $filePath, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('takenAt: $takenAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sightingId, filePath, width, height, takenAt, createdAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SightingPhotoRow &&
          other.id == this.id &&
          other.sightingId == this.sightingId &&
          other.filePath == this.filePath &&
          other.width == this.width &&
          other.height == this.height &&
          other.takenAt == this.takenAt &&
          other.createdAt == this.createdAt &&
          other.deletedAt == this.deletedAt);
}

class SightingPhotosCompanion extends UpdateCompanion<SightingPhotoRow> {
  final Value<String> id;
  final Value<String> sightingId;
  final Value<String> filePath;
  final Value<int?> width;
  final Value<int?> height;
  final Value<int?> takenAt;
  final Value<int> createdAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const SightingPhotosCompanion({
    this.id = const Value.absent(),
    this.sightingId = const Value.absent(),
    this.filePath = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SightingPhotosCompanion.insert({
    required String id,
    required String sightingId,
    required String filePath,
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.takenAt = const Value.absent(),
    required int createdAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sightingId = Value(sightingId),
       filePath = Value(filePath),
       createdAt = Value(createdAt);
  static Insertable<SightingPhotoRow> custom({
    Expression<String>? id,
    Expression<String>? sightingId,
    Expression<String>? filePath,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? takenAt,
    Expression<int>? createdAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sightingId != null) 'sighting_id': sightingId,
      if (filePath != null) 'file_path': filePath,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (takenAt != null) 'taken_at': takenAt,
      if (createdAt != null) 'created_at': createdAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SightingPhotosCompanion copyWith({
    Value<String>? id,
    Value<String>? sightingId,
    Value<String>? filePath,
    Value<int?>? width,
    Value<int?>? height,
    Value<int?>? takenAt,
    Value<int>? createdAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return SightingPhotosCompanion(
      id: id ?? this.id,
      sightingId: sightingId ?? this.sightingId,
      filePath: filePath ?? this.filePath,
      width: width ?? this.width,
      height: height ?? this.height,
      takenAt: takenAt ?? this.takenAt,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sightingId.present) {
      map['sighting_id'] = Variable<String>(sightingId.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<int>(takenAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SightingPhotosCompanion(')
          ..write('id: $id, ')
          ..write('sightingId: $sightingId, ')
          ..write('filePath: $filePath, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('takenAt: $takenAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TaxonomyChanges extends Table with TableInfo<TaxonomyChanges, TaxonomyChangeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TaxonomyChanges(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _oldTaxonIdMeta = const VerificationMeta('oldTaxonId');
  late final GeneratedColumn<String> oldTaxonId = GeneratedColumn<String>(
    'old_taxon_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _newTaxonIdsMeta = const VerificationMeta('newTaxonIds');
  late final GeneratedColumn<String> newTaxonIds = GeneratedColumn<String>(
    'new_taxon_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sightingsAffectedMeta = const VerificationMeta(
    'sightingsAffected',
  );
  late final GeneratedColumn<int> sightingsAffected = GeneratedColumn<int>(
    'sightings_affected',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _detectedAtMeta = const VerificationMeta('detectedAt');
  late final GeneratedColumn<int> detectedAt = GeneratedColumn<int>(
    'detected_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _resolvedAtMeta = const VerificationMeta('resolvedAt');
  late final GeneratedColumn<int> resolvedAt = GeneratedColumn<int>(
    'resolved_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    oldTaxonId,
    newTaxonIds,
    sightingsAffected,
    status,
    detectedAt,
    resolvedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'taxonomy_changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaxonomyChangeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('old_taxon_id')) {
      context.handle(
        _oldTaxonIdMeta,
        oldTaxonId.isAcceptableOrUnknown(data['old_taxon_id']!, _oldTaxonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_oldTaxonIdMeta);
    }
    if (data.containsKey('new_taxon_ids')) {
      context.handle(
        _newTaxonIdsMeta,
        newTaxonIds.isAcceptableOrUnknown(data['new_taxon_ids']!, _newTaxonIdsMeta),
      );
    } else if (isInserting) {
      context.missing(_newTaxonIdsMeta);
    }
    if (data.containsKey('sightings_affected')) {
      context.handle(
        _sightingsAffectedMeta,
        sightingsAffected.isAcceptableOrUnknown(
          data['sightings_affected']!,
          _sightingsAffectedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sightingsAffectedMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta, status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('detected_at')) {
      context.handle(
        _detectedAtMeta,
        detectedAt.isAcceptableOrUnknown(data['detected_at']!, _detectedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_detectedAtMeta);
    }
    if (data.containsKey('resolved_at')) {
      context.handle(
        _resolvedAtMeta,
        resolvedAt.isAcceptableOrUnknown(data['resolved_at']!, _resolvedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaxonomyChangeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaxonomyChangeRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      oldTaxonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}old_taxon_id'],
      )!,
      newTaxonIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}new_taxon_ids'],
      )!,
      sightingsAffected: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sightings_affected'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      detectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}detected_at'],
      )!,
      resolvedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resolved_at'],
      ),
    );
  }

  @override
  TaxonomyChanges createAlias(String alias) {
    return TaxonomyChanges(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class TaxonomyChangeRow extends DataClass implements Insertable<TaxonomyChangeRow> {
  final String id;

  /// UUIDv7
  final String kind;

  /// 'swap' | 'split' | 'merge' | 'reclassified' | 'deactivated'
  final String oldTaxonId;
  final String newTaxonIds;

  /// JSON array
  final int sightingsAffected;
  final String status;

  /// 'applied' | 'needs_review' | 'resolved' | 'dismissed'
  final int detectedAt;
  final int? resolvedAt;
  const TaxonomyChangeRow({
    required this.id,
    required this.kind,
    required this.oldTaxonId,
    required this.newTaxonIds,
    required this.sightingsAffected,
    required this.status,
    required this.detectedAt,
    this.resolvedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['old_taxon_id'] = Variable<String>(oldTaxonId);
    map['new_taxon_ids'] = Variable<String>(newTaxonIds);
    map['sightings_affected'] = Variable<int>(sightingsAffected);
    map['status'] = Variable<String>(status);
    map['detected_at'] = Variable<int>(detectedAt);
    if (!nullToAbsent || resolvedAt != null) {
      map['resolved_at'] = Variable<int>(resolvedAt);
    }
    return map;
  }

  TaxonomyChangesCompanion toCompanion(bool nullToAbsent) {
    return TaxonomyChangesCompanion(
      id: Value(id),
      kind: Value(kind),
      oldTaxonId: Value(oldTaxonId),
      newTaxonIds: Value(newTaxonIds),
      sightingsAffected: Value(sightingsAffected),
      status: Value(status),
      detectedAt: Value(detectedAt),
      resolvedAt: resolvedAt == null && nullToAbsent ? const Value.absent() : Value(resolvedAt),
    );
  }

  factory TaxonomyChangeRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaxonomyChangeRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      oldTaxonId: serializer.fromJson<String>(json['old_taxon_id']),
      newTaxonIds: serializer.fromJson<String>(json['new_taxon_ids']),
      sightingsAffected: serializer.fromJson<int>(json['sightings_affected']),
      status: serializer.fromJson<String>(json['status']),
      detectedAt: serializer.fromJson<int>(json['detected_at']),
      resolvedAt: serializer.fromJson<int?>(json['resolved_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'old_taxon_id': serializer.toJson<String>(oldTaxonId),
      'new_taxon_ids': serializer.toJson<String>(newTaxonIds),
      'sightings_affected': serializer.toJson<int>(sightingsAffected),
      'status': serializer.toJson<String>(status),
      'detected_at': serializer.toJson<int>(detectedAt),
      'resolved_at': serializer.toJson<int?>(resolvedAt),
    };
  }

  TaxonomyChangeRow copyWith({
    String? id,
    String? kind,
    String? oldTaxonId,
    String? newTaxonIds,
    int? sightingsAffected,
    String? status,
    int? detectedAt,
    Value<int?> resolvedAt = const Value.absent(),
  }) => TaxonomyChangeRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    oldTaxonId: oldTaxonId ?? this.oldTaxonId,
    newTaxonIds: newTaxonIds ?? this.newTaxonIds,
    sightingsAffected: sightingsAffected ?? this.sightingsAffected,
    status: status ?? this.status,
    detectedAt: detectedAt ?? this.detectedAt,
    resolvedAt: resolvedAt.present ? resolvedAt.value : this.resolvedAt,
  );
  TaxonomyChangeRow copyWithCompanion(TaxonomyChangesCompanion data) {
    return TaxonomyChangeRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      oldTaxonId: data.oldTaxonId.present ? data.oldTaxonId.value : this.oldTaxonId,
      newTaxonIds: data.newTaxonIds.present ? data.newTaxonIds.value : this.newTaxonIds,
      sightingsAffected: data.sightingsAffected.present
          ? data.sightingsAffected.value
          : this.sightingsAffected,
      status: data.status.present ? data.status.value : this.status,
      detectedAt: data.detectedAt.present ? data.detectedAt.value : this.detectedAt,
      resolvedAt: data.resolvedAt.present ? data.resolvedAt.value : this.resolvedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaxonomyChangeRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('oldTaxonId: $oldTaxonId, ')
          ..write('newTaxonIds: $newTaxonIds, ')
          ..write('sightingsAffected: $sightingsAffected, ')
          ..write('status: $status, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('resolvedAt: $resolvedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    oldTaxonId,
    newTaxonIds,
    sightingsAffected,
    status,
    detectedAt,
    resolvedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaxonomyChangeRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.oldTaxonId == this.oldTaxonId &&
          other.newTaxonIds == this.newTaxonIds &&
          other.sightingsAffected == this.sightingsAffected &&
          other.status == this.status &&
          other.detectedAt == this.detectedAt &&
          other.resolvedAt == this.resolvedAt);
}

class TaxonomyChangesCompanion extends UpdateCompanion<TaxonomyChangeRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> oldTaxonId;
  final Value<String> newTaxonIds;
  final Value<int> sightingsAffected;
  final Value<String> status;
  final Value<int> detectedAt;
  final Value<int?> resolvedAt;
  final Value<int> rowid;
  const TaxonomyChangesCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.oldTaxonId = const Value.absent(),
    this.newTaxonIds = const Value.absent(),
    this.sightingsAffected = const Value.absent(),
    this.status = const Value.absent(),
    this.detectedAt = const Value.absent(),
    this.resolvedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaxonomyChangesCompanion.insert({
    required String id,
    required String kind,
    required String oldTaxonId,
    required String newTaxonIds,
    required int sightingsAffected,
    required String status,
    required int detectedAt,
    this.resolvedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       oldTaxonId = Value(oldTaxonId),
       newTaxonIds = Value(newTaxonIds),
       sightingsAffected = Value(sightingsAffected),
       status = Value(status),
       detectedAt = Value(detectedAt);
  static Insertable<TaxonomyChangeRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? oldTaxonId,
    Expression<String>? newTaxonIds,
    Expression<int>? sightingsAffected,
    Expression<String>? status,
    Expression<int>? detectedAt,
    Expression<int>? resolvedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (oldTaxonId != null) 'old_taxon_id': oldTaxonId,
      if (newTaxonIds != null) 'new_taxon_ids': newTaxonIds,
      if (sightingsAffected != null) 'sightings_affected': sightingsAffected,
      if (status != null) 'status': status,
      if (detectedAt != null) 'detected_at': detectedAt,
      if (resolvedAt != null) 'resolved_at': resolvedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaxonomyChangesCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? oldTaxonId,
    Value<String>? newTaxonIds,
    Value<int>? sightingsAffected,
    Value<String>? status,
    Value<int>? detectedAt,
    Value<int?>? resolvedAt,
    Value<int>? rowid,
  }) {
    return TaxonomyChangesCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      oldTaxonId: oldTaxonId ?? this.oldTaxonId,
      newTaxonIds: newTaxonIds ?? this.newTaxonIds,
      sightingsAffected: sightingsAffected ?? this.sightingsAffected,
      status: status ?? this.status,
      detectedAt: detectedAt ?? this.detectedAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (oldTaxonId.present) {
      map['old_taxon_id'] = Variable<String>(oldTaxonId.value);
    }
    if (newTaxonIds.present) {
      map['new_taxon_ids'] = Variable<String>(newTaxonIds.value);
    }
    if (sightingsAffected.present) {
      map['sightings_affected'] = Variable<int>(sightingsAffected.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (detectedAt.present) {
      map['detected_at'] = Variable<int>(detectedAt.value);
    }
    if (resolvedAt.present) {
      map['resolved_at'] = Variable<int>(resolvedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaxonomyChangesCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('oldTaxonId: $oldTaxonId, ')
          ..write('newTaxonIds: $newTaxonIds, ')
          ..write('sightingsAffected: $sightingsAffected, ')
          ..write('status: $status, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('resolvedAt: $resolvedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class LocalPacks extends Table with TableInfo<LocalPacks, LocalPackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  LocalPacks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _centerLatMeta = const VerificationMeta('centerLat');
  late final GeneratedColumn<double> centerLat = GeneratedColumn<double>(
    'center_lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _centerLngMeta = const VerificationMeta('centerLng');
  late final GeneratedColumn<double> centerLng = GeneratedColumn<double>(
    'center_lng',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _radiusKmMeta = const VerificationMeta('radiusKm');
  late final GeneratedColumn<double> radiusKm = GeneratedColumn<double>(
    'radius_km',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _speciesCountMeta = const VerificationMeta('speciesCount');
  late final GeneratedColumn<int> speciesCount = GeneratedColumn<int>(
    'species_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _builtAtMeta = const VerificationMeta('builtAt');
  late final GeneratedColumn<int> builtAt = GeneratedColumn<int>(
    'built_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    centerLat,
    centerLng,
    radiusKm,
    speciesCount,
    builtAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_packs';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalPackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('center_lat')) {
      context.handle(
        _centerLatMeta,
        centerLat.isAcceptableOrUnknown(data['center_lat']!, _centerLatMeta),
      );
    } else if (isInserting) {
      context.missing(_centerLatMeta);
    }
    if (data.containsKey('center_lng')) {
      context.handle(
        _centerLngMeta,
        centerLng.isAcceptableOrUnknown(data['center_lng']!, _centerLngMeta),
      );
    } else if (isInserting) {
      context.missing(_centerLngMeta);
    }
    if (data.containsKey('radius_km')) {
      context.handle(
        _radiusKmMeta,
        radiusKm.isAcceptableOrUnknown(data['radius_km']!, _radiusKmMeta),
      );
    } else if (isInserting) {
      context.missing(_radiusKmMeta);
    }
    if (data.containsKey('species_count')) {
      context.handle(
        _speciesCountMeta,
        speciesCount.isAcceptableOrUnknown(data['species_count']!, _speciesCountMeta),
      );
    } else if (isInserting) {
      context.missing(_speciesCountMeta);
    }
    if (data.containsKey('built_at')) {
      context.handle(_builtAtMeta, builtAt.isAcceptableOrUnknown(data['built_at']!, _builtAtMeta));
    } else if (isInserting) {
      context.missing(_builtAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalPackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalPackRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      centerLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}center_lat'],
      )!,
      centerLng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}center_lng'],
      )!,
      radiusKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}radius_km'],
      )!,
      speciesCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}species_count'],
      )!,
      builtAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}built_at'],
      )!,
    );
  }

  @override
  LocalPacks createAlias(String alias) {
    return LocalPacks(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class LocalPackRow extends DataClass implements Insertable<LocalPackRow> {
  final String id;
  final String name;
  final double centerLat;
  final double centerLng;
  final double radiusKm;
  final int speciesCount;
  final int builtAt;
  const LocalPackRow({
    required this.id,
    required this.name,
    required this.centerLat,
    required this.centerLng,
    required this.radiusKm,
    required this.speciesCount,
    required this.builtAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['center_lat'] = Variable<double>(centerLat);
    map['center_lng'] = Variable<double>(centerLng);
    map['radius_km'] = Variable<double>(radiusKm);
    map['species_count'] = Variable<int>(speciesCount);
    map['built_at'] = Variable<int>(builtAt);
    return map;
  }

  LocalPacksCompanion toCompanion(bool nullToAbsent) {
    return LocalPacksCompanion(
      id: Value(id),
      name: Value(name),
      centerLat: Value(centerLat),
      centerLng: Value(centerLng),
      radiusKm: Value(radiusKm),
      speciesCount: Value(speciesCount),
      builtAt: Value(builtAt),
    );
  }

  factory LocalPackRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalPackRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      centerLat: serializer.fromJson<double>(json['center_lat']),
      centerLng: serializer.fromJson<double>(json['center_lng']),
      radiusKm: serializer.fromJson<double>(json['radius_km']),
      speciesCount: serializer.fromJson<int>(json['species_count']),
      builtAt: serializer.fromJson<int>(json['built_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'center_lat': serializer.toJson<double>(centerLat),
      'center_lng': serializer.toJson<double>(centerLng),
      'radius_km': serializer.toJson<double>(radiusKm),
      'species_count': serializer.toJson<int>(speciesCount),
      'built_at': serializer.toJson<int>(builtAt),
    };
  }

  LocalPackRow copyWith({
    String? id,
    String? name,
    double? centerLat,
    double? centerLng,
    double? radiusKm,
    int? speciesCount,
    int? builtAt,
  }) => LocalPackRow(
    id: id ?? this.id,
    name: name ?? this.name,
    centerLat: centerLat ?? this.centerLat,
    centerLng: centerLng ?? this.centerLng,
    radiusKm: radiusKm ?? this.radiusKm,
    speciesCount: speciesCount ?? this.speciesCount,
    builtAt: builtAt ?? this.builtAt,
  );
  LocalPackRow copyWithCompanion(LocalPacksCompanion data) {
    return LocalPackRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      centerLat: data.centerLat.present ? data.centerLat.value : this.centerLat,
      centerLng: data.centerLng.present ? data.centerLng.value : this.centerLng,
      radiusKm: data.radiusKm.present ? data.radiusKm.value : this.radiusKm,
      speciesCount: data.speciesCount.present ? data.speciesCount.value : this.speciesCount,
      builtAt: data.builtAt.present ? data.builtAt.value : this.builtAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalPackRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('centerLat: $centerLat, ')
          ..write('centerLng: $centerLng, ')
          ..write('radiusKm: $radiusKm, ')
          ..write('speciesCount: $speciesCount, ')
          ..write('builtAt: $builtAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, centerLat, centerLng, radiusKm, speciesCount, builtAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalPackRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.centerLat == this.centerLat &&
          other.centerLng == this.centerLng &&
          other.radiusKm == this.radiusKm &&
          other.speciesCount == this.speciesCount &&
          other.builtAt == this.builtAt);
}

class LocalPacksCompanion extends UpdateCompanion<LocalPackRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<double> centerLat;
  final Value<double> centerLng;
  final Value<double> radiusKm;
  final Value<int> speciesCount;
  final Value<int> builtAt;
  final Value<int> rowid;
  const LocalPacksCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.centerLat = const Value.absent(),
    this.centerLng = const Value.absent(),
    this.radiusKm = const Value.absent(),
    this.speciesCount = const Value.absent(),
    this.builtAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalPacksCompanion.insert({
    required String id,
    required String name,
    required double centerLat,
    required double centerLng,
    required double radiusKm,
    required int speciesCount,
    required int builtAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       centerLat = Value(centerLat),
       centerLng = Value(centerLng),
       radiusKm = Value(radiusKm),
       speciesCount = Value(speciesCount),
       builtAt = Value(builtAt);
  static Insertable<LocalPackRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? centerLat,
    Expression<double>? centerLng,
    Expression<double>? radiusKm,
    Expression<int>? speciesCount,
    Expression<int>? builtAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (centerLat != null) 'center_lat': centerLat,
      if (centerLng != null) 'center_lng': centerLng,
      if (radiusKm != null) 'radius_km': radiusKm,
      if (speciesCount != null) 'species_count': speciesCount,
      if (builtAt != null) 'built_at': builtAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalPacksCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<double>? centerLat,
    Value<double>? centerLng,
    Value<double>? radiusKm,
    Value<int>? speciesCount,
    Value<int>? builtAt,
    Value<int>? rowid,
  }) {
    return LocalPacksCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      centerLat: centerLat ?? this.centerLat,
      centerLng: centerLng ?? this.centerLng,
      radiusKm: radiusKm ?? this.radiusKm,
      speciesCount: speciesCount ?? this.speciesCount,
      builtAt: builtAt ?? this.builtAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (centerLat.present) {
      map['center_lat'] = Variable<double>(centerLat.value);
    }
    if (centerLng.present) {
      map['center_lng'] = Variable<double>(centerLng.value);
    }
    if (radiusKm.present) {
      map['radius_km'] = Variable<double>(radiusKm.value);
    }
    if (speciesCount.present) {
      map['species_count'] = Variable<int>(speciesCount.value);
    }
    if (builtAt.present) {
      map['built_at'] = Variable<int>(builtAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalPacksCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('centerLat: $centerLat, ')
          ..write('centerLng: $centerLng, ')
          ..write('radiusKm: $radiusKm, ')
          ..write('speciesCount: $speciesCount, ')
          ..write('builtAt: $builtAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class LocalPackMembers extends Table with TableInfo<LocalPackMembers, LocalPackMemberRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  LocalPackMembers(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packIdMeta = const VerificationMeta('packId');
  late final GeneratedColumn<String> packId = GeneratedColumn<String>(
    'pack_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES local_packs(id)',
  );
  static const VerificationMeta _taxonIdMeta = const VerificationMeta('taxonId');
  late final GeneratedColumn<String> taxonId = GeneratedColumn<String>(
    'taxon_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _recordCountMeta = const VerificationMeta('recordCount');
  late final GeneratedColumn<int> recordCount = GeneratedColumn<int>(
    'record_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [packId, taxonId, recordCount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_pack_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalPackMemberRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pack_id')) {
      context.handle(_packIdMeta, packId.isAcceptableOrUnknown(data['pack_id']!, _packIdMeta));
    } else if (isInserting) {
      context.missing(_packIdMeta);
    }
    if (data.containsKey('taxon_id')) {
      context.handle(_taxonIdMeta, taxonId.isAcceptableOrUnknown(data['taxon_id']!, _taxonIdMeta));
    } else if (isInserting) {
      context.missing(_taxonIdMeta);
    }
    if (data.containsKey('record_count')) {
      context.handle(
        _recordCountMeta,
        recordCount.isAcceptableOrUnknown(data['record_count']!, _recordCountMeta),
      );
    } else if (isInserting) {
      context.missing(_recordCountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packId, taxonId};
  @override
  LocalPackMemberRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalPackMemberRow(
      packId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pack_id'],
      )!,
      taxonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}taxon_id'],
      )!,
      recordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}record_count'],
      )!,
    );
  }

  @override
  LocalPackMembers createAlias(String alias) {
    return LocalPackMembers(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const ['PRIMARY KEY(pack_id, taxon_id)'];
  @override
  bool get dontWriteConstraints => true;
}

class LocalPackMemberRow extends DataClass implements Insertable<LocalPackMemberRow> {
  final String packId;
  final String taxonId;
  final int recordCount;
  const LocalPackMemberRow({
    required this.packId,
    required this.taxonId,
    required this.recordCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pack_id'] = Variable<String>(packId);
    map['taxon_id'] = Variable<String>(taxonId);
    map['record_count'] = Variable<int>(recordCount);
    return map;
  }

  LocalPackMembersCompanion toCompanion(bool nullToAbsent) {
    return LocalPackMembersCompanion(
      packId: Value(packId),
      taxonId: Value(taxonId),
      recordCount: Value(recordCount),
    );
  }

  factory LocalPackMemberRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalPackMemberRow(
      packId: serializer.fromJson<String>(json['pack_id']),
      taxonId: serializer.fromJson<String>(json['taxon_id']),
      recordCount: serializer.fromJson<int>(json['record_count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pack_id': serializer.toJson<String>(packId),
      'taxon_id': serializer.toJson<String>(taxonId),
      'record_count': serializer.toJson<int>(recordCount),
    };
  }

  LocalPackMemberRow copyWith({String? packId, String? taxonId, int? recordCount}) =>
      LocalPackMemberRow(
        packId: packId ?? this.packId,
        taxonId: taxonId ?? this.taxonId,
        recordCount: recordCount ?? this.recordCount,
      );
  LocalPackMemberRow copyWithCompanion(LocalPackMembersCompanion data) {
    return LocalPackMemberRow(
      packId: data.packId.present ? data.packId.value : this.packId,
      taxonId: data.taxonId.present ? data.taxonId.value : this.taxonId,
      recordCount: data.recordCount.present ? data.recordCount.value : this.recordCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalPackMemberRow(')
          ..write('packId: $packId, ')
          ..write('taxonId: $taxonId, ')
          ..write('recordCount: $recordCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(packId, taxonId, recordCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalPackMemberRow &&
          other.packId == this.packId &&
          other.taxonId == this.taxonId &&
          other.recordCount == this.recordCount);
}

class LocalPackMembersCompanion extends UpdateCompanion<LocalPackMemberRow> {
  final Value<String> packId;
  final Value<String> taxonId;
  final Value<int> recordCount;
  const LocalPackMembersCompanion({
    this.packId = const Value.absent(),
    this.taxonId = const Value.absent(),
    this.recordCount = const Value.absent(),
  });
  LocalPackMembersCompanion.insert({
    required String packId,
    required String taxonId,
    required int recordCount,
  }) : packId = Value(packId),
       taxonId = Value(taxonId),
       recordCount = Value(recordCount);
  static Insertable<LocalPackMemberRow> custom({
    Expression<String>? packId,
    Expression<String>? taxonId,
    Expression<int>? recordCount,
  }) {
    return RawValuesInsertable({
      if (packId != null) 'pack_id': packId,
      if (taxonId != null) 'taxon_id': taxonId,
      if (recordCount != null) 'record_count': recordCount,
    });
  }

  LocalPackMembersCompanion copyWith({
    Value<String>? packId,
    Value<String>? taxonId,
    Value<int>? recordCount,
  }) {
    return LocalPackMembersCompanion(
      packId: packId ?? this.packId,
      taxonId: taxonId ?? this.taxonId,
      recordCount: recordCount ?? this.recordCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packId.present) {
      map['pack_id'] = Variable<String>(packId.value);
    }
    if (taxonId.present) {
      map['taxon_id'] = Variable<String>(taxonId.value);
    }
    if (recordCount.present) {
      map['record_count'] = Variable<int>(recordCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalPackMembersCompanion(')
          ..write('packId: $packId, ')
          ..write('taxonId: $taxonId, ')
          ..write('recordCount: $recordCount')
          ..write(')'))
        .toString();
  }
}

class Settings extends Table with TableInfo<Settings, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Settings(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  Settings createAlias(String alias) {
    return Settings(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String name;
  final String value;
  const SettingRow({required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(name: Value(name), value: Value(value));
  }

  factory SettingRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? name, String? value}) =>
      SettingRow(name: name ?? this.name, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow && other.name == this.name && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> name;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String name,
    required String value,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? name,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({Value<String>? name, Value<String>? value, Value<int>? rowid}) {
    return SettingsCompanion(
      name: name ?? this.name,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LiferDatabase extends GeneratedDatabase {
  _$LiferDatabase(QueryExecutor e) : super(e);
  late final Taxa taxa = Taxa(this);
  late final Index taxaSource = Index(
    'taxa_source',
    'CREATE UNIQUE INDEX taxa_source ON taxa (source, source_id)',
  );
  late final Index taxaParent = Index(
    'taxa_parent',
    'CREATE INDEX taxa_parent ON taxa (parent_id)',
  );
  late final TaxonAncestors taxonAncestors = TaxonAncestors(this);
  late final Index taxonAncestorsDescendant = Index(
    'taxon_ancestors_descendant',
    'CREATE INDEX taxon_ancestors_descendant ON taxon_ancestors (descendant_id, depth)',
  );
  late final TaxonNames taxonNames = TaxonNames(this);
  late final Index taxonNamesTaxon = Index(
    'taxon_names_taxon',
    'CREATE INDEX taxon_names_taxon ON taxon_names (taxon_id)',
  );
  late final TaxonNamesFts taxonNamesFts = TaxonNamesFts(this);
  late final Trigger taxonNamesAfterInsert = Trigger(
    'CREATE TRIGGER taxon_names_after_insert AFTER INSERT ON taxon_names BEGIN INSERT INTO taxon_names_fts ("rowid", name) VALUES (new."rowid", new.name);END',
    'taxon_names_after_insert',
  );
  late final Trigger taxonNamesAfterDelete = Trigger(
    'CREATE TRIGGER taxon_names_after_delete AFTER DELETE ON taxon_names BEGIN INSERT INTO taxon_names_fts (taxon_names_fts, "rowid", name) VALUES (\'delete\', old."rowid", old.name);END',
    'taxon_names_after_delete',
  );
  late final Trigger taxonNamesAfterUpdate = Trigger(
    'CREATE TRIGGER taxon_names_after_update AFTER UPDATE ON taxon_names BEGIN INSERT INTO taxon_names_fts (taxon_names_fts, "rowid", name) VALUES (\'delete\', old."rowid", old.name);INSERT INTO taxon_names_fts ("rowid", name) VALUES (new."rowid", new.name);END',
    'taxon_names_after_update',
  );
  late final ExternalIds externalIds = ExternalIds(this);
  late final TaxonPhotos taxonPhotos = TaxonPhotos(this);
  late final TaxonSummaries taxonSummaries = TaxonSummaries(this);
  late final Places places = Places(this);
  late final Sightings sightings = Sightings(this);
  late final Index sightingsTaxon = Index(
    'sightings_taxon',
    'CREATE INDEX sightings_taxon ON sightings (taxon_id) WHERE deleted_at IS NULL',
  );
  late final Index sightingsObserved = Index(
    'sightings_observed',
    'CREATE INDEX sightings_observed ON sightings (observed_at)',
  );
  late final SightingPhotos sightingPhotos = SightingPhotos(this);
  late final TaxonomyChanges taxonomyChanges = TaxonomyChanges(this);
  late final LocalPacks localPacks = LocalPacks(this);
  late final LocalPackMembers localPackMembers = LocalPackMembers(this);
  late final Settings settings = Settings(this);
  Selectable<LifeListEntriesResult> lifeListEntries({
    required bool countHybrids,
    required bool countCaptive,
    required bool countHeard,
  }) {
    return customSelect(
      'WITH life AS (SELECT sp.id AS species_id, MIN(s.observed_at) AS first_seen_at, MAX(s.observed_at) AS last_seen_at, COUNT(*) AS sighting_count FROM sightings AS s INNER JOIN taxon_ancestors AS a ON a.descendant_id = s.taxon_id INNER JOIN taxa AS sp ON sp.id = a.ancestor_id WHERE s.deleted_at IS NULL AND(sp.rank = \'species\' OR(?1 AND sp.rank = \'hybrid\'))AND(s.is_wild OR ?2)AND(s.evidence <> \'heard\' OR ?3)GROUP BY sp.id) SELECT"t"."id" AS "nested_0.id", "t"."source" AS "nested_0.source", "t"."source_id" AS "nested_0.source_id", "t"."scientific_name" AS "nested_0.scientific_name", "t"."common_name" AS "nested_0.common_name", "t"."authority" AS "nested_0.authority", "t"."rank" AS "nested_0.rank", "t"."rank_level" AS "nested_0.rank_level", "t"."parent_id" AS "nested_0.parent_id", "t"."iconic_group" AS "nested_0.iconic_group", "t"."is_active" AS "nested_0.is_active", "t"."successor_ids" AS "nested_0.successor_ids", "t"."extinct" AS "nested_0.extinct", "t"."iucn_status" AS "nested_0.iucn_status", "t"."establishment_means" AS "nested_0.establishment_means", "t"."observations_count" AS "nested_0.observations_count", "t"."species_total" AS "nested_0.species_total", "t"."species_total_fetched_at" AS "nested_0.species_total_fetched_at", "t"."wikipedia_url" AS "nested_0.wikipedia_url", "t"."fetched_at" AS "nested_0.fetched_at", "t"."details_fetched_at" AS "nested_0.details_fetched_at", "t"."children_fetched_at" AS "nested_0.children_fetched_at","p"."taxon_id" AS "nested_1.taxon_id", "p"."photo_id" AS "nested_1.photo_id", "p"."position" AS "nested_1.position", "p"."url_square" AS "nested_1.url_square", "p"."url_medium" AS "nested_1.url_medium", "p"."url_large" AS "nested_1.url_large", "p"."license" AS "nested_1.license", "p"."attribution" AS "nested_1.attribution", "p"."source" AS "nested_1.source", "p"."source_url" AS "nested_1.source_url", "p"."fetched_at" AS "nested_1.fetched_at", life.first_seen_at, life.last_seen_at, life.sighting_count FROM life INNER JOIN taxa AS t ON t.id = life.species_id LEFT OUTER JOIN taxon_photos AS p ON p.taxon_id = t.id AND p.position = 0 ORDER BY life.first_seen_at DESC',
      variables: [
        Variable<bool>(countHybrids),
        Variable<bool>(countCaptive),
        Variable<bool>(countHeard),
      ],
      readsFrom: {this.taxa, this.sightings, this.taxonAncestors, this.taxonPhotos},
    ).asyncMap(
      (QueryRow row) async => LifeListEntriesResult(
        t: await this.taxa.mapFromRow(row, tablePrefix: 'nested_0'),
        p: await this.taxonPhotos.mapFromRowOrNull(row, tablePrefix: 'nested_1'),
        firstSeenAt: row.readNullable<int>('first_seen_at'),
        lastSeenAt: row.readNullable<int>('last_seen_at'),
        sightingCount: row.read<int>('sighting_count'),
      ),
    );
  }

  Selectable<SeenPerAncestorResult> seenPerAncestor({
    required bool countHybrids,
    required bool countCaptive,
    required bool countHeard,
  }) {
    return customSelect(
      'SELECT a.ancestor_id AS taxon_id, anc.rank AS rank, COUNT(DISTINCT sp.id) AS seen FROM sightings AS s INNER JOIN taxon_ancestors AS sa ON sa.descendant_id = s.taxon_id INNER JOIN taxa AS sp ON sp.id = sa.ancestor_id INNER JOIN taxon_ancestors AS a ON a.descendant_id = sp.id LEFT OUTER JOIN taxa AS anc ON anc.id = a.ancestor_id WHERE s.deleted_at IS NULL AND(sp.rank = \'species\' OR(?1 AND sp.rank = \'hybrid\'))AND(s.is_wild OR ?2)AND(s.evidence <> \'heard\' OR ?3)GROUP BY a.ancestor_id',
      variables: [
        Variable<bool>(countHybrids),
        Variable<bool>(countCaptive),
        Variable<bool>(countHeard),
      ],
      readsFrom: {this.taxonAncestors, this.taxa, this.sightings},
    ).map(
      (QueryRow row) => SeenPerAncestorResult(
        taxonId: row.read<String>('taxon_id'),
        rank: row.readNullable<String>('rank'),
        seen: row.read<int>('seen'),
      ),
    );
  }

  Selectable<SightingOrdinalsResult> sightingOrdinals({
    required bool countHybrids,
    required bool countCaptive,
    required bool countHeard,
  }) {
    return customSelect(
      'SELECT s.id AS sighting_id, ROW_NUMBER()OVER (PARTITION BY sp.id ORDER BY s.observed_at, s.created_at RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW EXCLUDE NO OTHERS) AS ordinal FROM sightings AS s INNER JOIN taxon_ancestors AS a ON a.descendant_id = s.taxon_id INNER JOIN taxa AS sp ON sp.id = a.ancestor_id WHERE s.deleted_at IS NULL AND(sp.rank = \'species\' OR(?1 AND sp.rank = \'hybrid\'))AND(s.is_wild OR ?2)AND(s.evidence <> \'heard\' OR ?3)',
      variables: [
        Variable<bool>(countHybrids),
        Variable<bool>(countCaptive),
        Variable<bool>(countHeard),
      ],
      readsFrom: {this.sightings, this.taxa, this.taxonAncestors},
    ).map(
      (QueryRow row) => SightingOrdinalsResult(
        sightingId: row.read<String>('sighting_id'),
        ordinal: row.read<int>('ordinal'),
      ),
    );
  }

  Selectable<SearchNamesResult> searchNames({required String query, required int max}) {
    return customSelect(
      'SELECT n.taxon_id, n.name, n.kind, n.is_preferred, bm25(taxon_names_fts) AS score FROM taxon_names_fts INNER JOIN taxon_names AS n ON n."rowid" = taxon_names_fts."rowid" WHERE taxon_names_fts MATCH ?1 ORDER BY score LIMIT ?2',
      variables: [Variable<String>(query), Variable<int>(max)],
      readsFrom: {this.taxonNames, this.taxonNamesFts},
    ).map(
      (QueryRow row) => SearchNamesResult(
        taxonId: row.read<String>('taxon_id'),
        name: row.read<String>('name'),
        kind: row.read<String>('kind'),
        isPreferred: row.read<bool>('is_preferred'),
        score: row.read<double>('score'),
      ),
    );
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    taxa,
    taxaSource,
    taxaParent,
    taxonAncestors,
    taxonAncestorsDescendant,
    taxonNames,
    taxonNamesTaxon,
    taxonNamesFts,
    taxonNamesAfterInsert,
    taxonNamesAfterDelete,
    taxonNamesAfterUpdate,
    externalIds,
    taxonPhotos,
    taxonSummaries,
    places,
    sightings,
    sightingsTaxon,
    sightingsObserved,
    sightingPhotos,
    taxonomyChanges,
    localPacks,
    localPackMembers,
    settings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName('taxon_names', limitUpdateKind: UpdateKind.insert),
      result: [TableUpdate('taxon_names_fts', kind: UpdateKind.insert)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('taxon_names', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('taxon_names_fts', kind: UpdateKind.insert)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('taxon_names', limitUpdateKind: UpdateKind.update),
      result: [TableUpdate('taxon_names_fts', kind: UpdateKind.insert)],
    ),
  ]);
}

class LifeListEntriesResult {
  final TaxonRow t;
  final TaxonPhotoRow? p;
  final int? firstSeenAt;
  final int? lastSeenAt;
  final int sightingCount;
  LifeListEntriesResult({
    required this.t,
    this.p,
    this.firstSeenAt,
    this.lastSeenAt,
    required this.sightingCount,
  });
}

class SeenPerAncestorResult {
  final String taxonId;
  final String? rank;
  final int seen;
  SeenPerAncestorResult({required this.taxonId, this.rank, required this.seen});
}

class SightingOrdinalsResult {
  final String sightingId;
  final int ordinal;
  SightingOrdinalsResult({required this.sightingId, required this.ordinal});
}

class SearchNamesResult {
  final String taxonId;
  final String name;
  final String kind;
  final bool isPreferred;
  final double score;
  SearchNamesResult({
    required this.taxonId,
    required this.name,
    required this.kind,
    required this.isPreferred,
    required this.score,
  });
}
