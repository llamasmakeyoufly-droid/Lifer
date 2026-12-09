/// Build-time configuration for Lifer.
abstract final class AppConfig {
  /// The bundle / application ID on both platforms.
  static const appId = 'com.foundry.lifer';

  /// Keep in step with `version:` in pubspec.yaml (a test checks this).
  static const version = '0.1.0';

  /// Contact details sent to API providers in the User-Agent.
  ///
  /// Passed in at build time with
  /// `--dart-define-from-file=config/contact.json`. That file is git-ignored,
  /// so the contact is never committed to the public repository.
  static const contact = String.fromEnvironment('LIFER_CONTACT');

  /// Lifer is free and non-commercial, so photos under non-commercial (NC)
  /// licences may be shown. If the app ever earns money, set this to false.
  static const allowNonCommercialPhotos = true;

  /// The User-Agent sent with every API request, for example
  /// `Lifer/0.1.0 (Android; com.foundry.lifer; you@example.com)`.
  static String userAgent(String platform, {String contact = contact}) {
    final trimmed = contact.trim();
    final parts = [platform, appId, if (trimmed.isNotEmpty) trimmed];
    return 'Lifer/$version (${parts.join('; ')})';
  }
}
