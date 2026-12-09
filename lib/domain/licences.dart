import 'package:lifer/core/config.dart';

/// Which photo licences Lifer may show (docs/04-data-sources.md).
abstract final class PhotoLicences {
  /// Always allowed.
  static const open = {'cc0', 'pd', 'cc-by', 'cc-by-sa'};

  /// Allowed only while Lifer is non-commercial.
  static const nonCommercial = {'cc-by-nc', 'cc-by-nc-sa'};

  /// Never shown: "no derivatives" licences (thumbnails are cropped) and
  /// photos with no licence (all rights reserved) are rejected by omission.
  static bool isAllowed(
    String? code, {
    bool allowNonCommercial = AppConfig.allowNonCommercialPhotos,
  }) {
    if (code == null) return false;
    final normalised = code.toLowerCase();
    return open.contains(normalised) || (allowNonCommercial && nonCommercial.contains(normalised));
  }

  /// A short label such as "CC BY-NC".
  static String label(String code) => switch (code.toLowerCase()) {
    'cc0' => 'CC0',
    'pd' => 'Public domain',
    final other => other.toUpperCase().replaceFirst('CC-', 'CC '),
  };

  /// The licence deed, for linking from credits.
  static String? url(String code) => switch (code.toLowerCase()) {
    'cc0' => 'https://creativecommons.org/publicdomain/zero/1.0/',
    'pd' => 'https://creativecommons.org/publicdomain/mark/1.0/',
    'cc-by' => 'https://creativecommons.org/licenses/by/4.0/',
    'cc-by-sa' => 'https://creativecommons.org/licenses/by-sa/4.0/',
    'cc-by-nc' => 'https://creativecommons.org/licenses/by-nc/4.0/',
    'cc-by-nc-sa' => 'https://creativecommons.org/licenses/by-nc-sa/4.0/',
    _ => null,
  };
}
