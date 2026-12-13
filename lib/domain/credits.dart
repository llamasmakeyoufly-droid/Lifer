import 'package:lifer/domain/licences.dart';
import 'package:lifer/domain/place_names.dart';

/// Credits and labels for content shown from open sources.
abstract final class Credits {
  /// "© Luiz Lapa, CC BY, iNaturalist" from an iNaturalist attribution
  /// such as "(c) Luiz Lapa, some rights reserved (CC BY)".
  static String photo({
    required String attribution,
    required String license,
    String source = 'iNaturalist',
  }) {
    final author = photographer(attribution);
    return [if (author != null) '© $author', PhotoLicences.label(license), source].join(', ');
  }

  /// The photographer's name inside an iNaturalist attribution, if any.
  static String? photographer(String attribution) {
    var text = attribution.trim();
    text = text.replaceFirst(RegExp(r'^(\(c\)|©)\s*', caseSensitive: false), '');
    final cut = RegExp(r',\s*(some|no|all) rights reserved.*$', caseSensitive: false);
    text = text.replaceFirst(cut, '').trim();
    if (text.isEmpty || text.toLowerCase().startsWith('no rights reserved')) return null;
    return text;
  }

  /// "LC" → "Least Concern".
  static String? iucnLabel(String? code) => switch (code?.toUpperCase()) {
    'LC' => 'Least Concern',
    'NT' => 'Near Threatened',
    'VU' => 'Vulnerable',
    'EN' => 'Endangered',
    'CR' => 'Critically Endangered',
    'EW' => 'Extinct in the Wild',
    'EX' => 'Extinct',
    'DD' => 'Data Deficient',
    _ => null,
  };

  /// A status on the IUCN scale, as iNaturalist gives it for any authority
  /// (20 → "Near Threatened"). Least concern and unknown give null.
  static String? iucnLevelLabel(int? level) => switch (level) {
    20 => 'Near Threatened',
    30 => 'Vulnerable',
    40 => 'Endangered',
    50 => 'Critically Endangered',
    60 => 'Extinct in the Wild',
    70 => 'Extinct',
    _ => null,
  };

  /// "native" → "Native to the United Kingdom".
  static String? establishment(String? means, String regionName) {
    if (means == null || means.isEmpty) return null;
    final place = placeInSentence(regionName);
    return switch (means) {
      'native' => 'Native to $place',
      'endemic' => 'Endemic to $place',
      'introduced' => 'Introduced to $place',
      _ => '${means[0].toUpperCase()}${means.substring(1)} in $place',
    };
  }
}
