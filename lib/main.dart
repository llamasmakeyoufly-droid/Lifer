import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifer/app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  LicenseRegistry.addLicense(_fontLicences);
  runApp(
    ProviderScope(
      // Network retries are handled, with back-off, by the HTTP client.
      retry: (retryCount, error) => null,
      child: const LiferApp(),
    ),
  );
}

Stream<LicenseEntry> _fontLicences() async* {
  for (final (family, asset) in [
    ('Vollkorn', 'assets/fonts/OFL-Vollkorn.txt'),
    ('Hanken Grotesk', 'assets/fonts/OFL-HankenGrotesk.txt'),
  ]) {
    yield LicenseEntryWithLineBreaks([family], await rootBundle.loadString(asset));
  }
}
