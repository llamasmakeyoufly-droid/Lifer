import 'package:meta/meta.dart';

/// A region whose local common names and species Lifer prefers.
class Region {
  const new(this.placeId, this.name);

  /// iNaturalist place ID; null means worldwide.
  final int? placeId;

  /// English name, shown in Settings.
  final String name;
}

/// Regions offered in Settings (iNaturalist place IDs checked against the
/// API on 9 December 2026).
const regions = <Region>[
  Region(6857, 'United Kingdom'),
  Region(6718, 'Ireland'),
  Region(97391, 'Europe'),
  Region(1, 'United States'),
  Region(6712, 'Canada'),
  Region(6744, 'Australia'),
  Region(6803, 'New Zealand'),
  Region(6986, 'South Africa'),
  Region(6681, 'India'),
  Region(null, 'Worldwide'),
];

/// What counts towards your life list.
@immutable
class CountingRules {
  const new({this.countHeardOnly = true, this.countCaptive = false, this.countHybrids = false});

  /// Heard-only sightings count by default and are marked as such.
  final bool countHeardOnly;

  /// Captive and cultivated sightings are excluded by default.
  final bool countCaptive;

  /// Hybrids are not counted as separate species by default.
  final bool countHybrids;

  @override
  bool operator ==(Object other) =>
      other is CountingRules &&
      other.countHeardOnly == countHeardOnly &&
      other.countCaptive == countCaptive &&
      other.countHybrids == countHybrids;

  @override
  int get hashCode => Object.hash(countHeardOnly, countCaptive, countHybrids);
}

enum ThemePreference { system, light, dark }

/// Everything you can change in Settings.
class AppSettings {
  const new({
    this.regionPlaceId = 6857,
    this.nameLocale = 'en',
    this.rules = const CountingRules(),
    this.scientificNamesFirst = false,
    this.theme = ThemePreference.system,
  });

  /// iNaturalist place for regional names; null means worldwide.
  final int? regionPlaceId;

  /// iNaturalist locale for common names.
  final String nameLocale;
  final CountingRules rules;
  final bool scientificNamesFirst;
  final ThemePreference theme;

  Region get region => regions.firstWhere(
    (r) => r.placeId == regionPlaceId,
    orElse: () => Region(regionPlaceId, 'iNaturalist place $regionPlaceId'),
  );

  AppSettings copyWith({
    int? Function()? regionPlaceId,
    String? nameLocale,
    CountingRules? rules,
    bool? scientificNamesFirst,
    ThemePreference? theme,
  }) {
    return AppSettings(
      regionPlaceId: regionPlaceId == null ? this.regionPlaceId : regionPlaceId(),
      nameLocale: nameLocale ?? this.nameLocale,
      rules: rules ?? this.rules,
      scientificNamesFirst: scientificNamesFirst ?? this.scientificNamesFirst,
      theme: theme ?? this.theme,
    );
  }
}
