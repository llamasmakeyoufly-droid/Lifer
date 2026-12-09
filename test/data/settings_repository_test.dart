import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/settings_repository.dart';
import 'package:lifer/domain/settings.dart';

import '../helpers/fakes.dart';

void main() {
  late LiferDatabase db;
  late SettingsRepository settings;

  setUp(() {
    db = memoryDatabase();
    settings = SettingsRepository(db);
  });
  tearDown(() => db.close());

  test(
    'defaults: United Kingdom, English, heard-only counts, captive and hybrids do not',
    () async {
      final defaults = await settings.get();
      expect(defaults.regionPlaceId, 6857);
      expect(defaults.region.name, 'United Kingdom');
      expect(defaults.nameLocale, 'en');
      expect(defaults.rules, const CountingRules());
      expect(defaults.rules.countHeardOnly, isTrue);
      expect(defaults.rules.countCaptive, isFalse);
      expect(defaults.rules.countHybrids, isFalse);
      expect(defaults.theme, ThemePreference.system);
    },
  );

  test('saves every setting, including worldwide (no region)', () async {
    const changed = AppSettings(
      regionPlaceId: null,
      nameLocale: 'fr',
      rules: CountingRules(countHeardOnly: false, countCaptive: true, countHybrids: true),
      scientificNamesFirst: true,
      theme: ThemePreference.dark,
    );
    await settings.save(changed);
    final read = await settings.get();
    expect(read.regionPlaceId, isNull);
    expect(read.region.name, 'Worldwide');
    expect(read.nameLocale, 'fr');
    expect(read.rules, changed.rules);
    expect(read.scientificNamesFirst, isTrue);
    expect(read.theme, ThemePreference.dark);
  });

  test('changes are pushed to watchers', () async {
    final themes = settings.watch().map((s) => s.theme);
    final expectation = expectLater(
      themes,
      emitsInOrder([ThemePreference.system, ThemePreference.light]),
    );
    await Future<void>.delayed(Duration.zero);
    await settings.save(const AppSettings(theme: ThemePreference.light));
    await expectation;
  });

  test('remembers when the taxonomy was last refreshed', () async {
    expect(await settings.lastTaxonomyRefresh(), isNull);
    final at = DateTime(2026, 12, 9, 8, 30);
    await settings.setLastTaxonomyRefresh(at);
    expect(await settings.lastTaxonomyRefresh(), at);
  });
}
