import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifer/core/clock.dart';
import 'package:lifer/core/config.dart';
import 'package:lifer/core/files.dart';
import 'package:lifer/core/http/http_client.dart';
import 'package:lifer/core/http/rate_limiter.dart';
import 'package:lifer/core/location.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/backup_service.dart';
import 'package:lifer/data/repositories/checklist_repository.dart';
import 'package:lifer/data/repositories/life_list_repository.dart';
import 'package:lifer/data/repositories/search_repository.dart';
import 'package:lifer/data/repositories/settings_repository.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/data/repositories/taxon_repository.dart';
import 'package:lifer/data/repositories/taxonomy_refresher.dart';
import 'package:lifer/data/sources/gbif/gbif_client.dart';
import 'package:lifer/data/sources/inaturalist/inat_client.dart';
import 'package:lifer/domain/settings.dart';

// ------------------------------------------------------------ infrastructure

/// The time now. Tests fix it, so that "Today" and "lifers this year" don't
/// depend on when they run.
final clockProvider = Provider<Now>((ref) => DateTime.now);

/// The on-device database. Tests override this with an in-memory one.
final databaseProvider = Provider<LiferDatabase>((ref) {
  final db = LiferDatabase.open();
  ref.onDispose(db.close);
  return db;
});

/// The share sheet and file picker. Tests swap in a fake.
final filesProvider = Provider<FileGateway>((ref) => const PlatformFiles());

/// Where the phone is. Tests swap in a fake.
final locatorProvider = Provider<Locator>((ref) => const DeviceLocator());

/// Whether Lifer checks for taxonomy changes by itself when it starts.
/// Widget tests turn this off, so it only runs when a test asks.
final autoTaxonomyRefreshProvider = Provider<bool>((ref) => true);

/// One limiter for the whole app, so every screen shares each API's budget.
final rateLimiterProvider = Provider<RateLimiter>((ref) => RateLimiter());

final httpClientProvider = Provider<Dio>((ref) {
  final dio = createHttpClient(
    userAgent: AppConfig.userAgent(_platformName(defaultTargetPlatform)),
    limiter: ref.watch(rateLimiterProvider),
  );
  ref.onDispose(dio.close);
  return dio;
});

String _platformName(TargetPlatform platform) => switch (platform) {
  TargetPlatform.android => 'Android',
  TargetPlatform.iOS => 'iOS',
  TargetPlatform.macOS => 'macOS',
  TargetPlatform.windows => 'Windows',
  TargetPlatform.linux => 'Linux',
  TargetPlatform.fuchsia => 'Fuchsia',
};

final inatClientProvider = Provider<INatClient>((ref) => INatClient(ref.watch(httpClientProvider)));

final gbifClientProvider = Provider<GbifClient>((ref) => GbifClient(ref.watch(httpClientProvider)));

// --------------------------------------------------------------- repositories

final taxonRepositoryProvider = Provider<TaxonRepository>(
  (ref) => TaxonRepository(
    ref.watch(databaseProvider),
    ref.watch(inatClientProvider),
    ref.watch(gbifClientProvider),
    now: ref.watch(clockProvider),
  ),
);

final sightingRepositoryProvider = Provider<SightingRepository>(
  (ref) => SightingRepository(ref.watch(databaseProvider), now: ref.watch(clockProvider)),
);

final lifeListRepositoryProvider = Provider<LifeListRepository>(
  (ref) => LifeListRepository(ref.watch(databaseProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

final searchRepositoryProvider = Provider<SearchRepository>(
  (ref) => SearchRepository(
    ref.watch(databaseProvider),
    ref.watch(inatClientProvider),
    ref.watch(taxonRepositoryProvider),
  ),
);

final taxonomyRefresherProvider = Provider<TaxonomyRefresher>(
  (ref) => TaxonomyRefresher(
    ref.watch(databaseProvider),
    ref.watch(taxonRepositoryProvider),
    ref.watch(sightingRepositoryProvider),
    ref.watch(settingsRepositoryProvider),
    now: ref.watch(clockProvider),
  ),
);

final checklistRepositoryProvider = Provider<ChecklistRepository>(
  (ref) => ChecklistRepository(
    ref.watch(databaseProvider),
    ref.watch(inatClientProvider),
    ref.watch(taxonRepositoryProvider),
    ref.watch(sightingRepositoryProvider),
    now: ref.watch(clockProvider),
  ),
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(databaseProvider), now: ref.watch(clockProvider)),
);

// ------------------------------------------------------------------ settings

/// Your settings, live from the database.
final settingsStreamProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);

/// Your settings now; the defaults until the database has answered.
final settingsProvider = Provider<AppSettings>(
  (ref) => ref.watch(settingsStreamProvider).value ?? const AppSettings(),
);

/// Which names to ask iNaturalist for, from your region and language.
final namePreferencesProvider = Provider<NamePreferences>((ref) {
  final settings = ref.watch(settingsProvider);
  return NamePreferences(locale: settings.nameLocale, placeId: settings.regionPlaceId);
});

/// What counts towards your list.
final countingRulesProvider = Provider<CountingRules>((ref) => ref.watch(settingsProvider).rules);
