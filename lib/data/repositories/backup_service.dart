import 'package:csv/csv.dart';
import 'package:drift/drift.dart';
import 'package:lifer/core/clock.dart';
import 'package:lifer/core/config.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';

/// What a backup holds, to show before restoring it.
class BackupSummary {
  const new({required this.sightings, required this.exportedAt, this.checklists = 0});

  /// Sightings in the backup, deleted ones aside.
  final int sightings;

  /// Checklists in the backup.
  final int checklists;
  final DateTime? exportedAt;
}

/// What an import restored.
class ImportResult {
  const new({required this.sightings, required this.taxa, this.checklists = 0});

  final int sightings;
  final int taxa;

  /// Checklists new to this phone. Their species are downloaded again.
  final int checklists;
}

class BackupFormatException implements Exception {
  const new(this.message);

  final String message;

  @override
  String toString() => 'BackupFormatException: $message';
}

/// Your data is yours: CSV for spreadsheets and GBIF-style tools, and a
/// full-fidelity JSON backup that restores everything, offline.
class BackupService {
  new(this._db, {Now? now}) : _now = now ?? DateTime.now;

  final LiferDatabase _db;
  final Now _now;

  static const format = 'lifer-backup';
  static const formatVersion = 1;

  /// Columns use Darwin Core names where one exists.
  static const csvColumns = [
    'occurrenceID',
    'scientificName',
    'vernacularName',
    'taxonRank',
    'eventDate',
    'decimalLatitude',
    'decimalLongitude',
    'coordinateUncertaintyInMeters',
    'individualCount',
    'locality',
    'occurrenceRemarks',
    'recordedName',
    'evidence',
    'wild',
    'taxonID',
    'recordedTaxonID',
  ];

  /// One row per sighting.
  Future<String> exportCsv() async {
    final s = _db.sightings;
    final t = _db.taxa;
    final rows =
        await (_db.select(s).join([leftOuterJoin(t, t.id.equalsExp(s.taxonId))])
              ..where(s.deletedAt.isNull())
              ..orderBy([OrderingTerm.asc(s.observedAt)]))
            .get();
    final data = <List<Object?>>[
      csvColumns,
      for (final row in rows) _csvRow(row.readTable(s), row.readTableOrNull(t)),
    ];
    return Csv(lineDelimiter: '\n').encode(data);
  }

  List<Object?> _csvRow(SightingRow s, TaxonRow? taxon) => [
    s.id,
    taxon?.scientificName ?? s.recordedName,
    taxon?.commonName ?? s.recordedCommonName ?? '',
    taxon?.rank ?? s.recordedRank ?? '',
    eventDate(s),
    s.latitude ?? '',
    s.longitude ?? '',
    s.accuracyM?.round() ?? '',
    s.individualCount ?? '',
    s.placeLabel ?? '',
    s.notes ?? '',
    s.recordedName,
    s.evidence,
    if (s.isWild) 'true' else 'false',
    s.taxonId ?? '',
    s.recordedTaxonRef ?? '',
  ];

  /// ISO 8601 at the recorded precision, with the UTC offset where it was seen.
  static String eventDate(SightingRow s) {
    final local = s.observedLocal;
    String two(int n) => n.toString().padLeft(2, '0');
    final date = '${local.year.toString().padLeft(4, '0')}-${two(local.month)}-${two(local.day)}';
    return switch (s.precision) {
      DatePrecision.year => local.year.toString().padLeft(4, '0'),
      DatePrecision.month => '${local.year.toString().padLeft(4, '0')}-${two(local.month)}',
      DatePrecision.day => date,
      DatePrecision.minute => () {
        final offset = s.observedOffsetMin;
        final sign = offset < 0 ? '-' : '+';
        final abs = offset.abs();
        return '${date}T${two(local.hour)}:${two(local.minute)}$sign${two(abs ~/ 60)}:${two(abs % 60)}';
      }(),
    };
  }

  /// Everything needed to restore your records on a new phone, offline:
  /// sightings, places, taxonomy changes and settings, plus the taxa they
  /// point at with their ancestors, names and default photos. Checklists
  /// come without their species, which are downloaded again, but with the
  /// place each tick was made in.
  Future<Map<String, Object?>> exportJson() async {
    final sightings = await _db.select(_db.sightings).get();
    final referenced = {
      for (final s in sightings) ...[?s.taxonId, ?s.recordedTaxonRef],
    };
    final changes = await _db.select(_db.taxonomyChanges).get();
    final closure = referenced.isEmpty
        ? <TaxonAncestorRow>[]
        : await (_db.select(
            _db.taxonAncestors,
          )..where((a) => a.descendantId.isIn(referenced))).get();
    final taxonIds = {...referenced, for (final row in closure) row.ancestorId};
    final taxa = taxonIds.isEmpty
        ? <TaxonRow>[]
        : await (_db.select(_db.taxa)..where((t) => t.id.isIn(taxonIds))).get();
    final names = taxonIds.isEmpty
        ? <TaxonNameRow>[]
        : await (_db.select(_db.taxonNames)..where((n) => n.taxonId.isIn(taxonIds))).get();
    final photos = taxonIds.isEmpty
        ? <TaxonPhotoRow>[]
        : await (_db.select(
            _db.taxonPhotos,
          )..where((p) => p.taxonId.isIn(taxonIds) & p.position.equals(0))).get();
    return {
      'format': format,
      'formatVersion': formatVersion,
      'schemaVersion': _db.schemaVersion,
      'app': '${AppConfig.appId} ${AppConfig.version}',
      'exportedAt': _now().toUtc().toIso8601String(),
      'sightings': [for (final row in sightings) row.toJson()],
      'places': [for (final row in await _db.select(_db.places).get()) row.toJson()],
      'sightingPlaces': [
        for (final row in await _db.select(_db.sightingPlaces).get()) row.toJson(),
      ],
      'checklists': [for (final row in await _db.select(_db.checklists).get()) row.toJson()],
      'taxonomyChanges': [for (final row in changes) row.toJson()],
      'settings': [for (final row in await _db.select(_db.settings).get()) row.toJson()],
      'taxa': [for (final row in taxa) row.toJson()],
      'taxonAncestors': [for (final row in closure) row.toJson()],
      'taxonNames': [for (final row in names) row.toJson()],
      'taxonPhotos': [for (final row in photos) row.toJson()],
    };
  }

  /// Checks that [json] is a backup this version can restore, and says
  /// what it holds.
  static BackupSummary describe(Object? json) {
    if (json is! Map<String, dynamic> || json['format'] != format) {
      throw const BackupFormatException("This file isn't a Lifer backup.");
    }
    final version = json['formatVersion'];
    if (version is! int || version > formatVersion) {
      throw const BackupFormatException('This backup was made by a newer version of Lifer.');
    }
    final exportedAt = json['exportedAt'];
    return BackupSummary(
      sightings: _list(json, 'sightings').where((s) => s['deleted_at'] == null).length,
      checklists: _list(json, 'checklists').length,
      exportedAt: exportedAt is String ? DateTime.tryParse(exportedAt)?.toLocal() : null,
    );
  }

  static List<Map<String, dynamic>> _list(Map<String, dynamic> json, String key) => [
    for (final item in (json[key] as List<dynamic>? ?? const []))
      if (item is Map<String, dynamic>) item,
  ];

  /// Restores a backup made by [exportJson]. Records already on this phone
  /// are kept unless the backup's copy is newer.
  Future<ImportResult> importJson(Map<String, dynamic> json) async {
    describe(json);
    List<Map<String, dynamic>> list(String key) => _list(json, key);

    var sightingCount = 0;
    var checklistCount = 0;
    final taxa = list('taxa');
    await _db.transaction(() async {
      for (final row in taxa) {
        await _db.into(_db.taxa).insert(TaxonRow.fromJson(row), mode: InsertMode.insertOrIgnore);
      }
      for (final row in list('taxonAncestors')) {
        await _db
            .into(_db.taxonAncestors)
            .insert(TaxonAncestorRow.fromJson(row), mode: InsertMode.insertOrIgnore);
      }
      for (final row in list('taxonNames')) {
        await _db
            .into(_db.taxonNames)
            .insert(TaxonNameRow.fromJson(row), mode: InsertMode.insertOrIgnore);
      }
      for (final row in list('taxonPhotos')) {
        await _db
            .into(_db.taxonPhotos)
            .insert(TaxonPhotoRow.fromJson(row), mode: InsertMode.insertOrIgnore);
      }
      for (final row in list('places')) {
        await _db.into(_db.places).insert(PlaceRow.fromJson(row), mode: InsertMode.insertOrIgnore);
      }
      for (final row in list('sightings')) {
        final incoming = SightingRow.fromJson(row);
        final existing = await (_db.select(
          _db.sightings,
        )..where((s) => s.id.equals(incoming.id))).getSingleOrNull();
        if (existing == null) {
          await _db.into(_db.sightings).insert(incoming);
          sightingCount++;
        } else if (incoming.updatedAt > existing.updatedAt) {
          await _db.update(_db.sightings).replace(incoming);
          sightingCount++;
        }
      }
      // Where each tick was made, for the sightings now on this phone.
      final restored = {for (final row in list('sightings')) row['id']};
      for (final row in list('sightingPlaces')) {
        final place = SightingPlaceRow.fromJson(row);
        if (!restored.contains(place.sightingId)) continue;
        await _db.into(_db.sightingPlaces).insert(place, mode: InsertMode.insertOrIgnore);
      }
      // Checklists come back empty, to be downloaded again.
      for (final row in list('checklists')) {
        final checklist = ChecklistRow.fromJson(row);
        final existing = await (_db.select(
          _db.checklists,
        )..where((c) => c.id.equals(checklist.id))).getSingleOrNull();
        if (existing != null) continue;
        await _db
            .into(_db.checklists)
            .insert(
              checklist.copyWith(
                speciesCount: 0,
                recordCount: 0,
                seasonMonth: const Value(null),
                seasonRecords: const Value(null),
                builtAt: const Value(null),
              ),
            );
        checklistCount++;
      }
      for (final row in list('taxonomyChanges')) {
        await _db
            .into(_db.taxonomyChanges)
            .insert(TaxonomyChangeRow.fromJson(row), mode: InsertMode.insertOrIgnore);
      }
      for (final row in list('settings')) {
        await _db.into(_db.settings).insertOnConflictUpdate(SettingRow.fromJson(row));
      }
    });
    return ImportResult(sightings: sightingCount, taxa: taxa.length, checklists: checklistCount);
  }
}
