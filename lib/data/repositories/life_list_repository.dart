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

  Selectable<SeenPerAncestorResult> _seen(CountingRules rules) => _db.seenPerAncestor(
    countHeard: rules.countHeardOnly,
    countCaptive: rules.countCaptive,
    countHybrids: rules.countHybrids,
  );
}
