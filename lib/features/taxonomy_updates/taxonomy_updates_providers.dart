import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/taxonomy_refresher.dart';
import 'package:lifer/data/sources/inaturalist/inat_client.dart';
import 'package:meta/meta.dart';

/// Taxonomy changes waiting for you to choose (splits and retirements).
final openReviewCountProvider = StreamProvider<int>(
  (ref) => ref.watch(taxonomyRefresherProvider).watchOpenReviewCount(),
);

/// Every taxonomy change, newest first.
final taxonomyChangesProvider = StreamProvider<List<TaxonomyChangeRow>>(
  (ref) => ref.watch(taxonomyRefresherProvider).watchChanges(),
);

/// Your sightings that point at exactly one taxon, oldest first.
final StreamProviderFamily<List<SightingRow>, String> sightingsOnTaxonProvider = StreamProvider
    .autoDispose
    .family<List<SightingRow>, String>(
      (ref, taxonId) => ref.watch(sightingRepositoryProvider).watchOnTaxon(taxonId),
    );

/// When your list was last checked against the reference taxonomy.
final lastTaxonomyCheckProvider = StreamProvider<DateTime?>(
  (ref) => ref.watch(settingsRepositoryProvider).watchLastTaxonomyRefresh(),
);

/// Where the taxonomy check stands.
@immutable
class TaxonomySyncState {
  const new({this.running = false, this.report, this.error});

  final bool running;

  /// The outcome of the last check this session.
  final RefreshReport? report;

  /// Why the last check this session failed.
  final Object? error;
}

/// Checks your list against iNaturalist's taxonomy: weekly by itself, after
/// you change your region or language, and whenever you ask. Renames apply
/// at once; splits wait in Taxonomy updates. One check runs at a time.
class TaxonomySync extends Notifier<TaxonomySyncState> {
  @override
  TaxonomySyncState build() => const TaxonomySyncState();

  /// Checks if a week has passed since the last check.
  Future<void> runIfDue() async {
    if (state.running) return;
    final due = await ref.read(taxonomyRefresherProvider).isDue();
    if (due && ref.mounted) await run();
  }

  /// Checks now, asking for names in [names] (your settings by default),
  /// and returns how it went. While a check runs, another call returns at
  /// once with the running state.
  Future<TaxonomySyncState> run({NamePreferences? names}) async {
    if (state.running) return state;
    state = const TaxonomySyncState(running: true);
    TaxonomySyncState outcome;
    try {
      final report = await ref
          .read(taxonomyRefresherProvider)
          .refresh(names: names ?? ref.read(namePreferencesProvider));
      outcome = TaxonomySyncState(report: report);
    } on Object catch (error) {
      outcome = TaxonomySyncState(error: error);
    }
    if (ref.mounted) state = outcome;
    return outcome;
  }
}

final taxonomySyncProvider = NotifierProvider<TaxonomySync, TaxonomySyncState>(TaxonomySync.new);
