import 'package:drift/drift.dart';
import 'package:lifer/core/clock.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/domain/kingdom.dart';
import 'package:lifer/domain/settings.dart';

/// One species on your life list.
class LifeListEntry {
  const new({
    required this.species,
    required this.photo,
    required this.firstSeen,
    required this.lastSeen,
    required this.sightingCount,
  });

  final TaxonRow species;
  final TaxonPhotoRow? photo;
  final DateTime firstSeen;
  final DateTime lastSeen;
  final int sightingCount;
}

/// The numbers on the home screen.
class LifeListSummary {
  const new({
    required this.total,
    required this.thisYear,
    required this.orders,
    required this.families,
    required this.kingdoms,
    required this.topGroups,
  });

  static const empty = LifeListSummary(
    total: 0,
    thisYear: 0,
    orders: 0,
    families: 0,
    kingdoms: {},
    topGroups: [],
  );

  final int total;

  /// Lifers this calendar year.
  final int thisYear;
  final int orders;
  final int families;
  final Map<Kingdom, int> kingdoms;

  /// iNaturalist "iconic" groups (Aves, Plantae, Insecta…) by species seen.
  final List<({String group, int count})> topGroups;
}

/// Whether a sighting of a taxon would be a lifer.
class LiferCheck {
  const new({required this.speciesId, required this.isLifer, required this.number});

  /// The species the taxon rolls up to, if any.
  final String? speciesId;
  final bool isLifer;

  /// Your species number if it is a lifer (e.g. 249).
  final int number;
}

/// The life list is a query over your sightings, never a stored table.
class LifeListRepository {
  new(this._db);

  final LiferDatabase _db;

  Stream<List<LifeListEntry>> watchEntries(CountingRules rules) {
    return _db
        .lifeListEntries(
          countHeard: rules.countHeardOnly,
          countCaptive: rules.countCaptive,
          countHybrids: rules.countHybrids,
        )
        .watch()
        .map(
          (rows) => [
            for (final row in rows)
              LifeListEntry(
                species: row.t,
                photo: row.p,
                firstSeen: DateTime.fromMillisecondsSinceEpoch(row.firstSeenAt ?? 0),
                lastSeen: DateTime.fromMillisecondsSinceEpoch(row.lastSeenAt ?? 0),
                sightingCount: row.sightingCount,
              ),
          ],
        );
  }

  /// Species seen beneath each taxon, keyed by taxon ID.
  Stream<Map<String, int>> watchSeenCounts(CountingRules rules) {
    return _seen(rules).watch().map((rows) => {for (final row in rows) row.taxonId: row.seen});
  }

  /// Each counted sighting's place among the sightings of its species,
  /// keyed by sighting ID: 1 marks the lifer.
  Stream<Map<String, int>> watchSightingOrdinals(CountingRules rules) {
    return _db
        .sightingOrdinals(
          countHeard: rules.countHeardOnly,
          countCaptive: rules.countCaptive,
          countHybrids: rules.countHybrids,
        )
        .watch()
        .map((rows) => {for (final row in rows) row.sightingId: row.ordinal});
  }

  Stream<LifeListSummary> watchSummary(CountingRules rules, {Now? now}) {
    final clock = now ?? DateTime.now;
    return watchEntries(rules).asyncMap((entries) async {
      final seen = await _seen(rules).get();
      final startOfYear = DateTime(clock().year);
      final groups = <String, int>{};
      for (final entry in entries) {
        final group = entry.species.iconicGroup ?? 'Other';
        groups[group] = (groups[group] ?? 0) + 1;
      }
      final top = groups.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      return LifeListSummary(
        total: entries.length,
        thisYear: entries.where((e) => !e.firstSeen.isBefore(startOfYear)).length,
        orders: seen.where((row) => row.rank == 'order').length,
        families: seen.where((row) => row.rank == 'family').length,
        kingdoms: {
          for (final row in seen)
            if (Kingdom.fromTaxonId(row.taxonId) case final kingdom when kingdom != Kingdom.other)
              kingdom: row.seen,
        },
        topGroups: [for (final g in top) (group: g.key, count: g.value)],
      );
    });
  }

  /// Checks, before saving, whether a sighting of [taxonId] would be new.
  Future<LiferCheck> check(String taxonId, CountingRules rules) async {
    final speciesRow = await _db
        .customSelect(
          'SELECT t.id FROM taxon_ancestors a INNER JOIN taxa t ON t.id = a.ancestor_id '
          "WHERE a.descendant_id = ? AND (t.rank = 'species' OR (? AND t.rank = 'hybrid')) "
          'ORDER BY a.depth LIMIT 1',
          variables: [Variable.withString(taxonId), Variable.withBool(rules.countHybrids)],
          readsFrom: {_db.taxonAncestors, _db.taxa},
        )
        .getSingleOrNull();
    final entries = await _db
        .lifeListEntries(
          countHeard: rules.countHeardOnly,
          countCaptive: rules.countCaptive,
          countHybrids: rules.countHybrids,
        )
        .get();
    final speciesId = speciesRow?.read<String>('id');
    if (speciesId == null) {
      return LiferCheck(speciesId: null, isLifer: false, number: entries.length);
    }
    final already = entries.any((e) => e.t.id == speciesId);
    return LiferCheck(
      speciesId: speciesId,
      isLifer: !already,
      number: already ? entries.length : entries.length + 1,
    );
  }

  /// The highest group at [ranks] that the species of sighting [id] was
  /// the first on your list to belong to, such as its family when you had
  /// seen nothing else in that family before. Null when the sighting adds
  /// no new group, or its classification isn't cached.
  Stream<TaxonRow?> watchNewGroup(String id, CountingRules rules, Set<String> ranks) {
    const counted =
        "(sp.rank = 'species' OR (?2 AND sp.rank = 'hybrid')) "
        'AND (s.is_wild OR ?3) '
        "AND (s.evidence <> 'heard' OR ?4)";
    final rankList = List.filled(ranks.length, '?').join(', ');
    // `me` is the sighting's species; `earlier`, every group that anything
    // seen before it, this species included, already belongs to.
    final sql =
        '''
WITH me AS (
  SELECT s.observed_at, s.created_at, sp.id AS species_id
  FROM sightings s
  INNER JOIN taxon_ancestors sa ON sa.descendant_id = s.taxon_id
  INNER JOIN taxa sp ON sp.id = sa.ancestor_id
  WHERE s.id = ?1 AND s.deleted_at IS NULL AND $counted
), earlier AS (
  SELECT DISTINCT a.ancestor_id AS id
  FROM me, sightings s
  INNER JOIN taxon_ancestors sa ON sa.descendant_id = s.taxon_id
  INNER JOIN taxa sp ON sp.id = sa.ancestor_id
  INNER JOIN taxon_ancestors a ON a.descendant_id = sp.id
  WHERE s.deleted_at IS NULL AND $counted
    AND (s.observed_at < me.observed_at
      OR (s.observed_at = me.observed_at AND s.created_at < me.created_at))
)
SELECT t.* FROM me
INNER JOIN taxon_ancestors a ON a.descendant_id = me.species_id AND a.depth > 0
INNER JOIN taxa t ON t.id = a.ancestor_id
WHERE t.rank IN ($rankList) AND t.id NOT IN (SELECT id FROM earlier)
ORDER BY t.rank_level DESC
LIMIT 1''';
    return _db
        .customSelect(
          sql,
          variables: [
            Variable.withString(id),
            Variable.withBool(rules.countHybrids),
            Variable.withBool(rules.countCaptive),
            Variable.withBool(rules.countHeardOnly),
            for (final rank in ranks) Variable.withString(rank),
          ],
          readsFrom: {_db.sightings, _db.taxonAncestors, _db.taxa},
        )
        .watchSingleOrNull()
        .map((row) => row == null ? null : _db.taxa.map(row.data));
  }

  Selectable<SeenPerAncestorResult> _seen(CountingRules rules) => _db.seenPerAncestor(
    countHeard: rules.countHeardOnly,
    countCaptive: rules.countCaptive,
    countHybrids: rules.countHybrids,
  );
}
