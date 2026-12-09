import 'package:drift/drift.dart';
import 'package:lifer/core/http/rate_limiter.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/settings_repository.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/data/repositories/taxon_repository.dart';
import 'package:lifer/data/sources/inaturalist/inat_client.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/domain/taxonomy_changes.dart';
import 'package:uuid/uuid.dart';

/// The outcome of one refresh.
class RefreshReport {
  const new({required this.checked, required this.applied, required this.needsReview});

  final int checked;
  final int applied;
  final int needsReview;
}

/// Keeps your list in step with the reference taxonomy: renames (swaps) and
/// merges are applied automatically; splits and retirements wait for you.
class TaxonomyRefresher {
  new(this._db, this._taxa, this._sightings, this._settings, {Now? now, String Function()? newId})
    : _now = now ?? DateTime.now,
      _newId = newId ?? const Uuid().v7;

  final LiferDatabase _db;
  final TaxonRepository _taxa;
  final SightingRepository _sightings;
  final SettingsRepository _settings;
  final Now _now;
  final String Function() _newId;

  /// How often the app refreshes on its own.
  static const interval = Duration(days: 7);

  Future<bool> isDue() async {
    final last = await _settings.lastTaxonomyRefresh();
    return last == null || _now().difference(last) >= interval;
  }

  Future<RefreshReport> refresh({required NamePreferences names}) async {
    final ids = await _sightings.referencedTaxonIds();
    final fresh = await _taxa.fetchMany(ids, names: names);
    final moved = await _taxa.storeTaxa(fresh, names: names);
    final changes = detectChanges([
      for (final taxon in fresh)
        RefreshedTaxon(
          id: TaxonIds.inat(taxon.id),
          isActive: taxon.isActive,
          successorIds: [for (final s in taxon.currentSynonymousTaxonIds) TaxonIds.inat(s)],
        ),
    ], moved: moved);

    // Make sure every successor is cached, so it can be shown and counted.
    final successors = {for (final c in changes) ...c.newTaxonIds};
    final cached = {for (final t in await _taxa.taxaByIds(successors)) t.id};
    final missing = successors.difference(cached);
    if (missing.isNotEmpty) {
      await _taxa.storeTaxa(await _taxa.fetchMany(missing, names: names), names: names);
    }

    var applied = 0;
    var needsReview = 0;
    await _db.transaction(() async {
      for (final change in changes) {
        switch (change.kind) {
          case ChangeKind.swap || ChangeKind.merge:
            final count = await _sightings.repoint(
              from: change.oldTaxonId,
              to: change.newTaxonIds.single,
            );
            await _log(change, count, ChangeStatus.applied);
            applied++;
          case ChangeKind.reclassified:
            final count = await _affected(change.oldTaxonId);
            if (count > 0 && !await _hasRecent(change)) {
              await _log(change, count, ChangeStatus.applied);
              applied++;
            }
          case ChangeKind.split || ChangeKind.deactivated:
            if (!await _hasOpenReview(change.oldTaxonId)) {
              await _log(change, await _affected(change.oldTaxonId), ChangeStatus.needsReview);
              needsReview++;
            }
        }
      }
    });
    await _settings.setLastTaxonomyRefresh(_now());
    return RefreshReport(checked: ids.length, applied: applied, needsReview: needsReview);
  }

  /// Applies your choice for a split: [assignments] maps sighting IDs to the
  /// taxon each now belongs to. Sightings left out stay as they are.
  Future<void> resolve(String changeId, Map<String, String> assignments) async {
    final change = await (_db.select(
      _db.taxonomyChanges,
    )..where((c) => c.id.equals(changeId))).getSingleOrNull();
    if (change == null) return;
    await _db.transaction(() async {
      for (final MapEntry(key: sightingId, value: taxonId) in assignments.entries) {
        await _sightings.repoint(from: change.oldTaxonId, to: taxonId, onlyIds: [sightingId]);
      }
      final remaining = await _affected(change.oldTaxonId);
      await (_db.update(_db.taxonomyChanges)..where((c) => c.id.equals(changeId))).write(
        TaxonomyChangesCompanion(
          status: Value(
            remaining == 0 ? ChangeStatus.resolved.storage : ChangeStatus.needsReview.storage,
          ),
          resolvedAt: Value(remaining == 0 ? _now().millisecondsSinceEpoch : null),
        ),
      );
    });
  }

  /// Keeps sightings on the old taxon and stops asking.
  Future<void> dismiss(String changeId) {
    return (_db.update(_db.taxonomyChanges)..where((c) => c.id.equals(changeId))).write(
      TaxonomyChangesCompanion(
        status: Value(ChangeStatus.dismissed.storage),
        resolvedAt: Value(_now().millisecondsSinceEpoch),
      ),
    );
  }

  Stream<List<TaxonomyChangeRow>> watchChanges() =>
      (_db.select(_db.taxonomyChanges)..orderBy([(c) => OrderingTerm.desc(c.detectedAt)])).watch();

  Stream<int> watchOpenReviewCount() {
    final c = _db.taxonomyChanges;
    final count = c.id.count();
    final query = _db.selectOnly(c)
      ..addColumns([count])
      ..where(c.status.equals(ChangeStatus.needsReview.storage));
    return query.watchSingle().map((row) => row.read(count) ?? 0);
  }

  Future<int> _affected(String taxonId) {
    final s = _db.sightings;
    final count = s.id.count();
    final query = _db.selectOnly(s)
      ..addColumns([count])
      ..where(s.taxonId.equals(taxonId) & s.deletedAt.isNull());
    return query.map((row) => row.read(count) ?? 0).getSingle();
  }

  Future<bool> _hasOpenReview(String oldTaxonId) async {
    final c = _db.taxonomyChanges;
    final rows =
        await (_db.select(c)..where(
              (row) =>
                  row.oldTaxonId.equals(oldTaxonId) &
                  row.status.isIn(['needs_review', 'dismissed']),
            ))
            .get();
    return rows.isNotEmpty;
  }

  Future<bool> _hasRecent(DetectedChange change) async {
    final c = _db.taxonomyChanges;
    final since = _now().subtract(interval).millisecondsSinceEpoch;
    final rows =
        await (_db.select(c)..where(
              (row) =>
                  row.oldTaxonId.equals(change.oldTaxonId) &
                  row.kind.equals(change.kind.name) &
                  row.detectedAt.isBiggerThanValue(since),
            ))
            .get();
    return rows.isNotEmpty;
  }

  Future<void> _log(DetectedChange change, int affected, ChangeStatus status) {
    final now = _now().millisecondsSinceEpoch;
    return _db
        .into(_db.taxonomyChanges)
        .insert(
          TaxonomyChangesCompanion.insert(
            id: _newId(),
            kind: change.kind.name,
            oldTaxonId: change.oldTaxonId,
            newTaxonIds: encodeIdList(change.newTaxonIds),
            sightingsAffected: affected,
            status: status.storage,
            detectedAt: now,
            resolvedAt: Value(status == ChangeStatus.applied ? now : null),
          ),
        );
  }
}
