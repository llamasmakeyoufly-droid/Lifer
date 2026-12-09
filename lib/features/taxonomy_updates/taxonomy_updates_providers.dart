import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  /// Checks now, asking for names in [names] (your settings by default).
  Future<void> run({NamePreferences? names}) async {
    if (state.running) return;
    state = const TaxonomySyncState(running: true);
    try {
      final report = await ref
          .read(taxonomyRefresherProvider)
          .refresh(names: names ?? ref.read(namePreferencesProvider));
      if (ref.mounted) state = TaxonomySyncState(report: report);
    } on Object catch (error) {
      if (ref.mounted) state = TaxonomySyncState(error: error);
    }
  }
}

final taxonomySyncProvider = NotifierProvider<TaxonomySync, TaxonomySyncState>(TaxonomySync.new);
