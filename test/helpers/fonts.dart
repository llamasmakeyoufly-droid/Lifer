import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the app's real fonts, so screenshots and layout tests measure real
/// glyphs rather than test boxes.
Future<void> loadFonts() async {
  final families = {
    'FiraSans': [
      'FiraSans-Regular',
      'FiraSans-Italic',
      'FiraSans-Medium',
      'FiraSans-SemiBold',
      'FiraSans-SemiBoldItalic',
      'FiraSans-Bold',
      'FiraSans-BoldItalic',
      'FiraSans-ExtraBold',
    ],
    'FiraSansCondensed': [
      'FiraSansCondensed-Regular',
      'FiraSansCondensed-Italic',
      'FiraSansCondensed-Medium',
      'FiraSansCondensed-SemiBold',
    ],
  };
  for (final MapEntry(key: family, value: files) in families.entries) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(rootBundle.load('assets/fonts/$file.ttf'));
    }
    await loader.load();
  }
  await (FontLoader(
    'MaterialIcons',
  )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}
