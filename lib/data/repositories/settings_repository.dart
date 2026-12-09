import 'package:drift/drift.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/domain/settings.dart';

/// Settings live in the database, so they travel with backups.
class SettingsRepository {
  new(this._db);

  final LiferDatabase _db;

  static const _region = 'region_place_id';
  static const _locale = 'name_locale';
  static const _heard = 'count_heard_only';
  static const _captive = 'count_captive';
  static const _hybrids = 'count_hybrids';
  static const _scientificFirst = 'scientific_names_first';
  static const _theme = 'theme';
  static const _lastRefresh = 'taxonomy_refreshed_at';

  Stream<AppSettings> watch() => _db.select(_db.settings).watch().map(_parse);

  Future<AppSettings> get() async => _parse(await _db.select(_db.settings).get());

  Future<void> save(AppSettings settings) {
    return _db.transaction(() async {
      await _put(_region, settings.regionPlaceId?.toString() ?? 'none');
      await _put(_locale, settings.nameLocale);
      await _put(_heard, '${settings.rules.countHeardOnly}');
      await _put(_captive, '${settings.rules.countCaptive}');
      await _put(_hybrids, '${settings.rules.countHybrids}');
      await _put(_scientificFirst, '${settings.scientificNamesFirst}');
      await _put(_theme, settings.theme.name);
    });
  }

  Future<DateTime?> lastTaxonomyRefresh() async => _time(await _lastRefreshRow().getSingleOrNull());

  Stream<DateTime?> watchLastTaxonomyRefresh() => _lastRefreshRow().watchSingleOrNull().map(_time);

  SimpleSelectStatement<Settings, SettingRow> _lastRefreshRow() =>
      _db.select(_db.settings)..where((s) => s.name.equals(_lastRefresh));

  static DateTime? _time(SettingRow? row) {
    final ms = int.tryParse(row?.value ?? '');
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> setLastTaxonomyRefresh(DateTime at) =>
      _put(_lastRefresh, '${at.millisecondsSinceEpoch}');

  Future<void> _put(String name, String value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(name: name, value: value));

  static AppSettings _parse(List<SettingRow> rows) {
    final values = {for (final row in rows) row.name: row.value};
    const defaults = AppSettings();
    bool flag(String key, bool fallback) => switch (values[key]) {
      'true' => true,
      'false' => false,
      _ => fallback,
    };
    final region = values[_region];
    return AppSettings(
      regionPlaceId: region == null ? defaults.regionPlaceId : int.tryParse(region),
      nameLocale: values[_locale] ?? defaults.nameLocale,
      rules: CountingRules(
        countHeardOnly: flag(_heard, defaults.rules.countHeardOnly),
        countCaptive: flag(_captive, defaults.rules.countCaptive),
        countHybrids: flag(_hybrids, defaults.rules.countHybrids),
      ),
      scientificNamesFirst: flag(_scientificFirst, defaults.scientificNamesFirst),
      theme: ThemePreference.values.firstWhere(
        (t) => t.name == values[_theme],
        orElse: () => defaults.theme,
      ),
    );
  }
}
