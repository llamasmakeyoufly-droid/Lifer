import 'package:drift/drift.dart';
import 'package:lifer/core/clock.dart';
import 'package:lifer/data/db/database.dart';
import 'package:uuid/uuid.dart';

/// How you detected what you saw.
enum Evidence {
  seen,
  heard,
  sign,
  other;

  static Evidence parse(String value) =>
      Evidence.values.firstWhere((e) => e.name == value, orElse: () => Evidence.seen);
}

/// How precisely the date is known.
enum DatePrecision {
  minute,
  day,
  month,
  year;

  static DatePrecision parse(String value) =>
      DatePrecision.values.firstWhere((e) => e.name == value, orElse: () => DatePrecision.minute);
}

/// What the add and edit screens save.
class SightingDraft {
  const new({
    required this.recordedName,
    required this.observedAt,
    this.taxonId,
    this.recordedCommonName,
    this.recordedRank,
    this.datePrecision = DatePrecision.minute,
    this.latitude,
    this.longitude,
    this.accuracyM,
    this.placeLabel,
    this.individualCount,
    this.evidence = Evidence.seen,
    this.isWild = true,
    this.notes,
  });

  /// The identified taxon, or null for an unidentified sighting.
  final String? taxonId;

  /// The name as you recorded it: a scientific name, or e.g. "wren sp.".
  final String recordedName;
  final String? recordedCommonName;
  final String? recordedRank;

  /// When you saw it, as a local time on the device.
  final DateTime observedAt;
  final DatePrecision datePrecision;
  final double? latitude;
  final double? longitude;
  final double? accuracyM;
  final String? placeLabel;
  final int? individualCount;
  final Evidence evidence;
  final bool isWild;
  final String? notes;
}

/// A sighting with its current taxon and that taxon's default photo.
class SightingWithTaxon {
  const new(this.sighting, this.taxon, this.photo);

  final SightingRow sighting;
  final TaxonRow? taxon;
  final TaxonPhotoRow? photo;
}

extension SightingRowX on SightingRow {
  Evidence get evidenceKind => Evidence.parse(evidence);
  DatePrecision get precision => DatePrecision.parse(datePrecision);
  bool get isUnidentified => taxonId == null;

  /// The time on the clock where you saw it.
  DateTime get observedLocal => DateTime.fromMillisecondsSinceEpoch(
    observedAt,
    isUtc: true,
  ).add(Duration(minutes: observedOffsetMin));

  bool get hasLocation => latitude != null && longitude != null;
}

class SightingRepository {
  new(this._db, {Now? now, String Function()? newId})
    : _now = now ?? DateTime.now,
      _newId = newId ?? const Uuid().v7;

  final LiferDatabase _db;
  final Now _now;
  final String Function() _newId;

  /// Saves a new sighting immediately; no network needed.
  Future<String> add(SightingDraft draft) async {
    final id = _newId();
    final now = _now().millisecondsSinceEpoch;
    await _db
        .into(_db.sightings)
        .insert(
          SightingsCompanion.insert(
            id: id,
            taxonId: Value(draft.taxonId),
            recordedName: draft.recordedName,
            recordedCommonName: Value(draft.recordedCommonName),
            recordedTaxonRef: Value(draft.taxonId),
            recordedRank: Value(draft.recordedRank),
            observedAt: draft.observedAt.toUtc().millisecondsSinceEpoch,
            observedOffsetMin: draft.observedAt.timeZoneOffset.inMinutes,
            datePrecision: Value(draft.datePrecision.name),
            latitude: Value(draft.latitude),
            longitude: Value(draft.longitude),
            accuracyM: Value(draft.accuracyM),
            placeLabel: Value(_clean(draft.placeLabel)),
            individualCount: Value(draft.individualCount),
            evidence: Value(draft.evidence.name),
            isWild: Value(draft.isWild),
            notes: Value(_clean(draft.notes)),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  /// Saves your edits. Changing the identification records the new name as
  /// what you recorded. Keeping it keeps the name you first recorded, even
  /// if the taxon has been renamed since: taxonomy updates never touch the
  /// recorded fields.
  Future<void> update(String id, SightingDraft draft) async {
    final current = await sighting(id);
    if (current == null) return;
    final reidentified =
        draft.taxonId != current.taxonId ||
        (draft.taxonId == null && draft.recordedName != current.recordedName);
    await (_db.update(_db.sightings)..where((s) => s.id.equals(id))).write(
      SightingsCompanion(
        taxonId: Value(draft.taxonId),
        recordedName: reidentified ? Value(draft.recordedName) : const Value.absent(),
        recordedCommonName: reidentified ? Value(draft.recordedCommonName) : const Value.absent(),
        recordedTaxonRef: reidentified ? Value(draft.taxonId) : const Value.absent(),
        recordedRank: reidentified ? Value(draft.recordedRank) : const Value.absent(),
        observedAt: Value(draft.observedAt.toUtc().millisecondsSinceEpoch),
        observedOffsetMin: Value(draft.observedAt.timeZoneOffset.inMinutes),
        datePrecision: Value(draft.datePrecision.name),
        latitude: Value(draft.latitude),
        longitude: Value(draft.longitude),
        accuracyM: Value(draft.accuracyM),
        placeLabel: Value(_clean(draft.placeLabel)),
        individualCount: Value(draft.individualCount),
        evidence: Value(draft.evidence.name),
        isWild: Value(draft.isWild),
        notes: Value(_clean(draft.notes)),
        updatedAt: Value(_now().millisecondsSinceEpoch),
      ),
    );
  }

  /// Changes only what the sighting is identified as: a taxon, or the name
  /// of an unidentified one.
  Future<void> reidentify(
    String id, {
    required String? taxonId,
    required String recordedName,
    String? recordedCommonName,
    String? recordedRank,
  }) {
    return (_db.update(_db.sightings)..where((s) => s.id.equals(id))).write(
      SightingsCompanion(
        taxonId: Value(taxonId),
        recordedName: Value(recordedName),
        recordedCommonName: Value(recordedCommonName),
        recordedTaxonRef: Value(taxonId),
        recordedRank: Value(recordedRank),
        updatedAt: Value(_now().millisecondsSinceEpoch),
      ),
    );
  }

  /// Soft delete, so it can be undone.
  Future<void> delete(String id) => _setDeleted(id, _now().millisecondsSinceEpoch);

  Future<void> restore(String id) => _setDeleted(id, null);

  Future<void> _setDeleted(String id, int? at) {
    return (_db.update(_db.sightings)..where((s) => s.id.equals(id))).write(
      SightingsCompanion(deletedAt: Value(at), updatedAt: Value(_now().millisecondsSinceEpoch)),
    );
  }

  /// Points sightings at a different taxon (taxonomy updates).
  Future<int> repoint({required String from, required String to, Iterable<String>? onlyIds}) {
    return (_db.update(_db.sightings)..where((s) {
          var condition = s.taxonId.equals(from) & s.deletedAt.isNull();
          if (onlyIds != null) condition = condition & s.id.isIn(onlyIds);
          return condition;
        }))
        .write(
          SightingsCompanion(taxonId: Value(to), updatedAt: Value(_now().millisecondsSinceEpoch)),
        );
  }

  Future<SightingRow?> sighting(String id) =>
      (_db.select(_db.sightings)..where((s) => s.id.equals(id))).getSingleOrNull();

  /// Every taxon your sightings currently point at.
  Future<List<String>> referencedTaxonIds() {
    final s = _db.sightings;
    final query = _db.selectOnly(s, distinct: true)
      ..addColumns([s.taxonId])
      ..where(s.taxonId.isNotNull() & s.deletedAt.isNull());
    return query.map((row) => row.read(s.taxonId)!).get();
  }

  JoinedSelectStatement<HasResultSet, dynamic> _joined() {
    final s = _db.sightings;
    final t = _db.taxa;
    final p = _db.taxonPhotos;
    return _db.select(s).join([
      leftOuterJoin(t, t.id.equalsExp(s.taxonId)),
      leftOuterJoin(p, p.taxonId.equalsExp(s.taxonId) & p.position.equals(0)),
    ]);
  }

  SightingWithTaxon _read(TypedResult row) => SightingWithTaxon(
    row.readTable(_db.sightings),
    row.readTableOrNull(_db.taxa),
    row.readTableOrNull(_db.taxonPhotos),
  );

  Stream<SightingWithTaxon?> watch(String id) {
    final query = _joined()..where(_db.sightings.id.equals(id));
    return query.watchSingleOrNull().map((row) => row == null ? null : _read(row));
  }

  /// Your sightings, newest first.
  Stream<List<SightingWithTaxon>> watchAll({int? limit}) {
    final s = _db.sightings;
    final query = _joined()
      ..where(s.deletedAt.isNull())
      ..orderBy([OrderingTerm.desc(s.observedAt), OrderingTerm.desc(s.createdAt)]);
    if (limit != null) query.limit(limit);
    return query.watch().map((rows) => rows.map(_read).toList());
  }

  /// Sightings of [taxonId] and everything beneath it, newest first.
  Stream<List<SightingWithTaxon>> watchForTaxon(String taxonId) {
    final s = _db.sightings;
    final a = _db.taxonAncestors;
    final query = _joined()
      ..join([
        innerJoin(
          a,
          a.descendantId.equalsExp(s.taxonId) & a.ancestorId.equals(taxonId),
          useColumns: false,
        ),
      ])
      ..where(s.deletedAt.isNull())
      ..orderBy([OrderingTerm.desc(s.observedAt)]);
    return query.watch().map((rows) => rows.map(_read).toList());
  }

  /// Sightings that point at exactly [taxonId], oldest first.
  Stream<List<SightingRow>> watchOnTaxon(String taxonId) {
    final query = _db.select(_db.sightings)
      ..where((s) => s.taxonId.equals(taxonId) & s.deletedAt.isNull())
      ..orderBy([(s) => OrderingTerm.asc(s.observedAt)]);
    return query.watch();
  }

  /// Sightings still waiting for an identification.
  Stream<List<SightingWithTaxon>> watchUnidentified() {
    final s = _db.sightings;
    final query = _joined()
      ..where(s.deletedAt.isNull() & s.taxonId.isNull())
      ..orderBy([OrderingTerm.desc(s.observedAt)]);
    return query.watch().map((rows) => rows.map(_read).toList());
  }

  /// Place labels you have used, most recent first.
  Stream<List<String>> watchPlaceLabels({int limit = 8}) {
    final s = _db.sightings;
    final last = s.observedAt.max();
    final query = _db.selectOnly(s)
      ..addColumns([s.placeLabel, last])
      ..where(s.placeLabel.isNotNull() & s.deletedAt.isNull())
      ..groupBy([s.placeLabel])
      ..orderBy([OrderingTerm.desc(last)])
      ..limit(limit);
    return query.watch().map((rows) => [for (final row in rows) row.read(s.placeLabel)!]);
  }

  static String? _clean(String? text) {
    final trimmed = text?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
