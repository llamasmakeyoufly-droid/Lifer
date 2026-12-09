import 'package:lifer/app/theme/colors.dart';
import 'package:material_ui/material_ui.dart';

export 'package:lifer/app/theme/colors.dart';

/// Spacing, radii and sizes from the design system (docs/06-design.md).
abstract final class Insets {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;

  /// Horizontal screen margin.
  static const screen = 20.0;

  /// Minimum touch target.
  static const touch = 44.0;
}

abstract final class Radii {
  static const chip = 10.0;
  static const thumb = 12.0;
  static const tile = 14.0;
  static const card = 18.0;
  static const summary = 20.0;
  static const sheet = 24.0;
}

const _inter = 'Inter';
const _interTight = 'InterTight';

TextStyle _style(
  String family,
  FontWeight weight,
  double size,
  double lineHeight, {
  double tracking = 0,
}) {
  return TextStyle(
    fontFamily: family,
    fontWeight: weight,
    fontSize: size,
    height: lineHeight / size,
    letterSpacing: size * tracking,
    leadingDistribution: TextLeadingDistribution.even,
  );
}

/// The type scale. Inter Tight for headings and numbers, Inter for the rest.
TextTheme _textTheme(LiferColors c) {
  return TextTheme(
    // Display: the big life-list number.
    displayLarge: _style(_interTight, FontWeight.w800, 52, 52, tracking: -0.03),
    displayMedium: _style(_interTight, FontWeight.w800, 40, 44, tracking: -0.03),
    displaySmall: _style(_interTight, FontWeight.w700, 32, 36, tracking: -0.02),
    // Title: screen titles.
    headlineMedium: _style(_interTight, FontWeight.w700, 28, 32, tracking: -0.02),
    headlineSmall: _style(_interTight, FontWeight.w700, 22, 28, tracking: -0.01),
    // Section headings.
    titleLarge: _style(_interTight, FontWeight.w700, 18, 24),
    // Row labels (common names).
    titleMedium: _style(_inter, FontWeight.w600, 15, 20),
    titleSmall: _style(_inter, FontWeight.w600, 14, 20),
    bodyLarge: _style(_inter, FontWeight.w400, 16, 24),
    bodyMedium: _style(_inter, FontWeight.w400, 14, 20),
    // Scientific names (italicised by the name widget where the rank needs it).
    bodySmall: _style(_inter, FontWeight.w400, 13, 18),
    labelLarge: _style(_inter, FontWeight.w600, 16, 20),
    labelMedium: _style(_inter, FontWeight.w600, 13, 18),
    // Captions and metadata.
    labelSmall: _style(_inter, FontWeight.w400, 12, 16),
  ).apply(bodyColor: c.ink, displayColor: c.ink);
}

/// Extra text styles that have no slot in [TextTheme].
extension LiferTextStyles on TextTheme {
  /// Small capitals above a value, for example "KINGDOM".
  TextStyle get overline => _style(_inter, FontWeight.w700, 11, 16, tracking: 0.05);

  /// Numbers inside tiles and rows.
  TextStyle get number => _style(_interTight, FontWeight.w700, 17, 20);
}

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.light ? LiferColors.light : LiferColors.dark;
  final isLight = brightness == Brightness.light;
  final text = _textTheme(c);

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.accent,
    onPrimary: c.onAccent,
    primaryContainer: c.accentSoft,
    onPrimaryContainer: c.accent,
    secondary: c.ink2,
    onSecondary: c.surface,
    secondaryContainer: c.accentSoft,
    onSecondaryContainer: c.accent,
    tertiary: c.amber,
    onTertiary: c.surface,
    tertiaryContainer: c.amberSoft,
    onTertiaryContainer: c.amber,
    error: isLight ? const Color(0xFFB3261E) : const Color(0xFFF2B8B5),
    onError: isLight ? const Color(0xFFFFFFFF) : const Color(0xFF601410),
    errorContainer: isLight ? const Color(0xFFF9DEDC) : const Color(0xFF8C1D18),
    onErrorContainer: isLight ? const Color(0xFF410E0B) : const Color(0xFFF9DEDC),
    surface: c.surface,
    onSurface: c.ink,
    onSurfaceVariant: c.ink2,
    surfaceContainerLowest: c.surface,
    surfaceContainerLow: c.surface,
    surfaceContainer: c.surface,
    surfaceContainerHigh: c.surface,
    surfaceContainerHighest: c.ground,
    outline: c.ink3,
    outlineVariant: c.line,
    shadow: const Color(0xFF000000),
    scrim: const Color(0xFF000000),
    inverseSurface: c.ink,
    onInverseSurface: c.surface,
    inversePrimary: isLight ? LiferColors.dark.accent : LiferColors.light.accent,
  );

  final pill = WidgetStatePropertyAll<OutlinedBorder>(
    RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
  );

  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.ground,
    canvasColor: c.ground,
    fontFamily: _inter,
    textTheme: text,
    extensions: [c],
    appBarTheme: AppBarThemeData(
      backgroundColor: c.ground,
      foregroundColor: c.ink,
      surfaceTintColor: const Color(0x00000000),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge,
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      surfaceTintColor: const Color(0x00000000),
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.card)),
    ),
    dividerTheme: DividerThemeData(color: c.divider, thickness: 1, space: 1),
    listTileTheme: ListTileThemeData(
      iconColor: c.ink2,
      textColor: c.ink,
      titleTextStyle: text.titleMedium,
      subtitleTextStyle: text.bodyMedium?.copyWith(color: c.ink2),
      minTileHeight: 56,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.surface,
      selectedColor: c.accentSoft,
      side: BorderSide(color: c.line),
      labelStyle: text.labelMedium?.copyWith(color: c.ink),
      secondaryLabelStyle: text.labelMedium?.copyWith(color: c.accent),
      checkmarkColor: c.accent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(Insets.touch, 52)),
        shape: pill,
        textStyle: WidgetStatePropertyAll(text.labelLarge),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(Insets.touch, 48)),
        shape: pill,
        side: WidgetStatePropertyAll(BorderSide(color: c.line)),
        foregroundColor: WidgetStatePropertyAll(c.ink),
        textStyle: WidgetStatePropertyAll(text.labelLarge),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(Insets.touch, Insets.touch)),
        foregroundColor: WidgetStatePropertyAll(c.accent),
        textStyle: WidgetStatePropertyAll(text.titleSmall),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: c.surface,
      hintStyle: text.bodyLarge?.copyWith(color: c.ink3),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.thumb),
        borderSide: BorderSide(color: c.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.thumb),
        borderSide: BorderSide(color: c.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.thumb),
        borderSide: BorderSide(color: c.accent, width: 2),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.ink,
      contentTextStyle: text.bodyMedium?.copyWith(color: c.surface),
      actionTextColor: isLight ? LiferColors.dark.accent : LiferColors.light.accent,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.thumb)),
    ),
    switchTheme: SwitchThemeData(trackOutlineColor: WidgetStatePropertyAll(c.line)),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.accent,
      linearTrackColor: c.divider,
    ),
  );
}

extension LiferThemeContext on BuildContext {
  LiferColors get colors => Theme.of(this).extension<LiferColors>()!;
  TextTheme get textStyles => Theme.of(this).textTheme;
}
