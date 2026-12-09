import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';

final StreamProviderFamily<TaxonRow?, String> taxonProvider = StreamProvider.autoDispose
    .family<TaxonRow?, String>((ref, id) => ref.watch(taxonRepositoryProvider).watchTaxon(id));

final StreamProviderFamily<List<TaxonPhotoRow>, String> taxonPhotosProvider = StreamProvider
    .autoDispose
    .family<List<TaxonPhotoRow>, String>(
      (ref, id) => ref.watch(taxonRepositoryProvider).watchPhotos(id),
    );

final StreamProviderFamily<TaxonPhotoRow?, String> defaultPhotoProvider = StreamProvider.autoDispose
    .family<TaxonPhotoRow?, String>(
      (ref, id) => ref.watch(taxonRepositoryProvider).watchPhotos(id).map((p) => p.firstOrNull),
    );

final StreamProviderFamily<TaxonSummaryRow?, String> taxonSummaryProvider = StreamProvider
    .autoDispose
    .family<TaxonSummaryRow?, String>(
      (ref, id) => ref.watch(taxonRepositoryProvider).watchSummary(id),
    );

/// Root first, down to the parent.
final StreamProviderFamily<List<TaxonRow>, String> taxonAncestorsProvider = StreamProvider
    .autoDispose
    .family<List<TaxonRow>, String>(
      (ref, id) => ref.watch(taxonRepositoryProvider).watchAncestors(id),
    );

final StreamProviderFamily<List<TaxonRow>, String> taxonChildrenProvider = StreamProvider
    .autoDispose
    .family<List<TaxonRow>, String>(
      (ref, id) => ref.watch(taxonRepositoryProvider).watchChildren(id),
    );

final StreamProviderFamily<List<TaxonNameRow>, String> taxonNamesProvider = StreamProvider
    .autoDispose
    .family<List<TaxonNameRow>, String>(
      (ref, id) => ref.watch(taxonRepositoryProvider).watchNames(id),
    );

final StreamProviderFamily<List<ExternalIdRow>, String> taxonExternalIdsProvider = StreamProvider
    .autoDispose
    .family<List<ExternalIdRow>, String>(
      (ref, id) => ref.watch(taxonRepositoryProvider).watchExternalIds(id),
    );

/// Your sightings of a taxon and everything beneath it.
final StreamProviderFamily<List<SightingWithTaxon>, String> taxonSightingsProvider = StreamProvider
    .autoDispose
    .family<List<SightingWithTaxon>, String>(
      (ref, id) => ref.watch(sightingRepositoryProvider).watchForTaxon(id),
    );

/// Fetches the full record (and the Catalogue of Life match) unless the
/// cached copy is fresh. The page shows the cache meanwhile.
final FutureProviderFamily<void, String> refreshTaxonProvider = FutureProvider.autoDispose
    .family<void, String>((ref, id) async {
      final taxa = ref.read(taxonRepositoryProvider);
      await taxa.refreshDetails(id, names: ref.read(namePreferencesProvider));
      try {
        await taxa.refreshColId(id);
      } on Object {
        // The cross-reference is a nicety; the page works without it.
      }
    });
