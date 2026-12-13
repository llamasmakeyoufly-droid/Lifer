// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Lifer';

  @override
  String get tabHome => 'Home';

  @override
  String get tabTree => 'Tree';

  @override
  String get tabLists => 'Lists';

  @override
  String get tabProfile => 'Profile';

  @override
  String get addSighting => 'Log sighting';

  @override
  String get searchSpecies => 'Search species';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get goHome => 'Go to Home';
}

/// The translations for English, as used in the United Kingdom (`en_GB`).
class AppLocalizationsEnGb extends AppLocalizationsEn {
  AppLocalizationsEnGb() : super('en_GB');
}
