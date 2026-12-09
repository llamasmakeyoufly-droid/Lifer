import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/data/repositories/life_list_repository.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';

/// Every species on your list, newest lifer first.
final lifeListProvider = StreamProvider<List<LifeListEntry>>(
  (ref) => ref.watch(lifeListRepositoryProvider).watchEntries(ref.watch(countingRulesProvider)),
);

/// The numbers on the home screen.
final lifeListSummaryProvider = StreamProvider<LifeListSummary>(
  (ref) => ref
      .watch(lifeListRepositoryProvider)
      .watchSummary(ref.watch(countingRulesProvider), now: ref.watch(clockProvider)),
);

/// Species seen beneath each taxon, for the tree and the species page.
final seenCountsProvider = StreamProvider<Map<String, int>>(
  (ref) => ref.watch(lifeListRepositoryProvider).watchSeenCounts(ref.watch(countingRulesProvider)),
);

/// Each counted sighting's number within its species (1 = lifer).
final sightingOrdinalsProvider = StreamProvider<Map<String, int>>(
  (ref) =>
      ref.watch(lifeListRepositoryProvider).watchSightingOrdinals(ref.watch(countingRulesProvider)),
);

/// The latest sightings for the home screen.
final recentSightingsProvider = StreamProvider<List<SightingWithTaxon>>(
  (ref) => ref.watch(sightingRepositoryProvider).watchAll(limit: 5),
);

/// Sightings still waiting for a name.
final unidentifiedSightingsProvider = StreamProvider<List<SightingWithTaxon>>(
  (ref) => ref.watch(sightingRepositoryProvider).watchUnidentified(),
);
