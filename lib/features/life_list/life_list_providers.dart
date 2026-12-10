import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/life_list_repository.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/features/species/species_providers.dart';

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

/// The latest sightings, for picking a species you saw again.
final recentSightingsProvider = StreamProvider<List<SightingWithTaxon>>(
  (ref) => ref.watch(sightingRepositoryProvider).watchAll(limit: 5),
);

/// The latest sightings for the home screen: the newest large, the rest in
/// a strip.
final latestSightingsProvider = StreamProvider<List<SightingWithTaxon>>(
  (ref) => ref.watch(sightingRepositoryProvider).watchAll(limit: 9),
);

/// The entry on your list for the species that a taxon is, or is beneath,
/// and its number there by when you first saw it: 1 is your first species.
/// Null when it isn't on your list, or until its classification is cached.
final ProviderFamily<({LifeListEntry entry, int number})?, String> listPlaceProvider = Provider
    .autoDispose
    .family<({LifeListEntry entry, int number})?, String>((ref, taxonId) {
      final entries = ref.watch(lifeListProvider).value;
      final ancestors = ref.watch(taxonAncestorsProvider(taxonId)).value;
      if (entries == null || ancestors == null) return null;
      final lineage = {taxonId, for (final ancestor in ancestors) ancestor.id};
      final index = entries.indexWhere((entry) => lineage.contains(entry.species.id));
      // Newest lifer first.
      return index < 0 ? null : (entry: entries[index], number: entries.length - index);
    });

/// The highest group, such as a family, that a sighting was your first
/// of. Null when it added no new group.
final StreamProviderFamily<TaxonRow?, String> newGroupProvider = StreamProvider.autoDispose
    .family<TaxonRow?, String>(
      (ref, id) => ref
          .watch(lifeListRepositoryProvider)
          .watchNewGroup(id, ref.watch(countingRulesProvider), treeRanks),
    );

/// Sightings still waiting for a name.
final unidentifiedSightingsProvider = StreamProvider<List<SightingWithTaxon>>(
  (ref) => ref.watch(sightingRepositoryProvider).watchUnidentified(),
);
