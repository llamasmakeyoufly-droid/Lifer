import 'package:lifer/app/theme/colors.dart';
import 'package:material_ui/material_ui.dart';

export 'package:lifer/app/theme/colors.dart';

/// Spacing and sizes from the design system (docs/06-design.md): a 4 px
/// rhythm, tight within a group and generous between groups.
abstract final class Insets {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 40.0;

  /// Horizontal screen margin.
  static const screen = 20.0;

  /// Minimum touch target.
  static const touch = 48.0;
}

/// One small radius for everything with corners (photos, wells, fields,
/// buttons, chips) and a softer one for sheets and dialogs that rise over
/// the page. Round things are circles.
abstract final class Radii {
  static const box = 4.0;
  static const sheet = 12.0;
}

/// Motion is for state, never decoration: a press, a selection, a sheet
/// rising. Durations stay short so the app keeps up with the person.
abstract final class Motion {
  /// Small state changes, such as a thumbnail's photo arriving.
  static const micro = Duration(milliseconds: 120);

  /// Selection, such as the tab marker; expanding a row; a value changing.
  static const short = Duration(milliseconds: 220);

  /// Larger changes: the species photo arriving, anything that crosses the
  /// screen.
  static const long = Duration(milliseconds: 420);

  /// A strong ease-out: quick to answer, gentle to settle.
  static const easeOut = Cubic(0.16, 1, 0.3, 1);

  /// For something moving from one place on screen to another.
  static const easeInOut = Cubic(0.65, 0, 0.35, 1);

  /// [duration], or nothing when the person has asked for less motion.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

/// Vollkorn: headings, species names and the life-list figure, in its
/// lining figures: its own are old-style, where 0 reads as o and 1 as I.
/// Its italic is kept for scientific names.
const _serif = 'Vollkorn';

/// Hanken Grotesk: labels, controls and running text. Its figures are all
/// one width, so counts line up in columns.
const _sans = 'HankenGrotesk';

TextStyle _style(
  String family,
  FontWeight weight,
  double size,
  double lineHeight, {
  double tracking = 0,
  bool italic = false,
}) {
  return TextStyle(
    fontFamily: family,
    fontWeight: weight,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    fontSize: size,
    height: lineHeight / size,
    letterSpacing: size * tracking,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: family == _serif ? const [FontFeature.liningFigures()] : null,
  );
}

/// The type scale: steps of about 1.2 from a 16 px body, fixed rather than
/// fluid, and scaled with the system text size.
TextTheme _textTheme(LiferColors c) {
  return TextTheme(
    // The life-list figure.
    displayLarge: _style(_serif, FontWeight.w600, 104, 100, tracking: -0.02),
    // Large figures elsewhere, such as the count at the top of the tree.
    displayMedium: _style(_serif, FontWeight.w600, 56, 56, tracking: -0.015),
    displaySmall: _style(_serif, FontWeight.w600, 40, 44, tracking: -0.012),
    // Titles: the home screen, the species name, screen headers.
    headlineLarge: _style(_serif, FontWeight.w600, 33, 38, tracking: -0.012),
    headlineMedium: _style(_serif, FontWeight.w600, 28, 32, tracking: -0.012),
    headlineSmall: _style(_serif, FontWeight.w600, 23, 28, tracking: -0.008),
    // Section headings.
    titleLarge: _style(_serif, FontWeight.w600, 19, 24, tracking: -0.004),
    // Species names in rows.
    titleMedium: _style(_serif, FontWeight.w600, 17, 22),
    // Small emphasis in running text.
    titleSmall: _style(_sans, FontWeight.w600, 14, 20),
    bodyLarge: _style(_sans, FontWeight.w400, 16, 24),
    bodyMedium: _style(_sans, FontWeight.w400, 14, 20),
    bodySmall: _style(_sans, FontWeight.w400, 13, 18),
    // Buttons.
    labelLarge: _style(_sans, FontWeight.w500, 16, 20),
    // Field labels, chips, tags and dates.
    labelMedium: _style(_sans, FontWeight.w500, 14, 18),
    // Captions, credits and tab labels.
    labelSmall: _style(_sans, FontWeight.w500, 12, 16, tracking: 0.01),
  ).apply(bodyColor: c.ink, displayColor: c.ink);
}

/// Extra text styles that have no slot in [TextTheme].
extension LiferTextStyles on TextTheme {
  /// A scientific name under a common name: italic, by convention.
  TextStyle get scientific => _style(_serif, FontWeight.w400, 15, 20, italic: true);

  /// Counts in rows and tables, in figures of one width.
  TextStyle get number => _style(_sans, FontWeight.w500, 16, 20);
}

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.light ? LiferColors.light : LiferColors.dark;
  final isLight = brightness == Brightness.light;
  final other = isLight ? LiferColors.dark : LiferColors.light;
  final text = _textTheme(c);
  final box = RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.box));
  final error = isLight ? const Color(0xFFBE2323) : const Color(0xFFF6857A);

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.accent,
    onPrimary: c.onAccent,
    primaryContainer: c.accentSoft,
    onPrimaryContainer: c.ink,
    secondary: c.ink2,
    onSecondary: c.paper,
    // Material uses these for selected chips and segments.
    secondaryContainer: c.accentSoft,
    onSecondaryContainer: c.ink,
    tertiary: c.muted,
    onTertiary: c.paper,
    tertiaryContainer: c.paper3,
    onTertiaryContainer: c.ink,
    error: error,
    onError: c.paper,
    errorContainer: isLight ? const Color(0xFFFFE6E2) : const Color(0xFF53211D),
    onErrorContainer: isLight ? const Color(0xFF6F1916) : const Color(0xFFF8D9D5),
    surface: c.paper,
    onSurface: c.ink,
    onSurfaceVariant: c.muted,
    surfaceDim: c.paper3,
    surfaceBright: c.paper,
    surfaceContainerLowest: c.paper,
    surfaceContainerLow: c.paper,
    surfaceContainer: c.paper2,
    surfaceContainerHigh: c.paper2,
    surfaceContainerHighest: c.paper3,
    surfaceTint: const Color(0x00000000),
    outline: c.rule2,
    outlineVariant: c.rule,
    shadow: const Color(0xFF000000),
    scrim: const Color(0xFF000000),
    inverseSurface: c.ink,
    onInverseSurface: c.paper,
    inversePrimary: other.accent,
  );

  // A pressed control darkens a step at once, with no ripple: paper takes a
  // press the way a page takes a pen.
  final press = WidgetStateProperty.resolveWith<Color?>(
    (states) => states.contains(WidgetState.pressed) ? c.ink.withValues(alpha: 0.10) : null,
  );
  final pressOnAccent = WidgetStateProperty.resolveWith<Color?>(
    (states) => states.contains(WidgetState.pressed) ? c.ink.withValues(alpha: 0.18) : null,
  );

  OutlineInputBorder fieldBorder(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(Radii.box),
    borderSide: BorderSide(color: color, width: width),
  );

  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.paper,
    canvasColor: c.paper,
    dividerColor: c.rule,
    fontFamily: _sans,
    textTheme: text,
    extensions: [c],
    splashFactory: NoSplash.splashFactory,
    highlightColor: c.ink.withValues(alpha: 0.07),
    hoverColor: c.ink.withValues(alpha: 0.04),
    focusColor: c.accent.withValues(alpha: 0.16),
    appBarTheme: AppBarThemeData(
      backgroundColor: c.paper,
      foregroundColor: c.ink,
      surfaceTintColor: const Color(0x00000000),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.headlineSmall,
    ),
    cardTheme: CardThemeData(
      color: c.paper2,
      surfaceTintColor: const Color(0x00000000),
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: box,
    ),
    dividerTheme: DividerThemeData(color: c.rule, thickness: 1, space: 1),
    listTileTheme: ListTileThemeData(
      iconColor: c.muted,
      textColor: c.ink,
      titleTextStyle: text.bodyLarge?.copyWith(color: c.ink, fontWeight: FontWeight.w500),
      subtitleTextStyle: text.bodyMedium?.copyWith(color: c.muted),
      leadingAndTrailingTextStyle: text.bodyMedium?.copyWith(color: c.muted),
      minTileHeight: 56,
      contentPadding: const EdgeInsets.symmetric(horizontal: Insets.screen),
    ),
    chipTheme: ChipThemeData(
      color: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.accentSoft : c.paper,
      ),
      side: WidgetStateBorderSide.resolveWith(
        (states) => BorderSide(color: states.contains(WidgetState.selected) ? c.accent : c.rule2),
      ),
      labelStyle: text.labelMedium?.copyWith(color: c.ink),
      secondaryLabelStyle: text.labelMedium?.copyWith(color: c.ink),
      checkmarkColor: c.accent,
      iconTheme: IconThemeData(color: c.ink, size: 18),
      shape: box,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
      labelPadding: const EdgeInsets.symmetric(horizontal: 6),
      elevation: 0,
      pressElevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(Insets.touch, Insets.touch)),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: Insets.lg)),
        shape: WidgetStatePropertyAll(box),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? c.paper3 : c.accent,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? c.muted : c.onAccent,
        ),
        overlayColor: pressOnAccent,
        textStyle: WidgetStatePropertyAll(text.labelLarge),
        elevation: const WidgetStatePropertyAll(0),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(Insets.touch, Insets.touch)),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: Insets.md)),
        shape: WidgetStatePropertyAll(box),
        side: WidgetStateProperty.resolveWith(
          (states) => BorderSide(color: states.contains(WidgetState.disabled) ? c.rule : c.rule2),
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? c.muted : c.ink,
        ),
        overlayColor: press,
        textStyle: WidgetStatePropertyAll(text.labelLarge),
      ),
    ),
    // Text buttons read as links: ink, underlined, never coloured.
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(Insets.touch, Insets.touch)),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: Insets.xs)),
        shape: WidgetStatePropertyAll(box),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? c.muted : c.ink,
        ),
        overlayColor: press,
        textStyle: WidgetStatePropertyAll(
          text.labelLarge?.copyWith(
            fontSize: 15,
            decoration: TextDecoration.underline,
            decorationColor: c.rule2,
            decorationThickness: 1,
          ),
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? c.rule2 : c.ink,
        ),
        overlayColor: press,
        minimumSize: const WidgetStatePropertyAll(Size(Insets.touch, Insets.touch)),
        shape: WidgetStatePropertyAll(box),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(box),
        side: WidgetStatePropertyAll(BorderSide(color: c.rule2)),
        textStyle: WidgetStatePropertyAll(text.labelMedium),
        overlayColor: press,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: c.paper,
      hintStyle: text.bodyLarge?.copyWith(color: c.muted),
      labelStyle: text.labelMedium?.copyWith(color: c.muted),
      floatingLabelStyle: text.labelMedium?.copyWith(color: c.ink2),
      helperStyle: text.bodySmall?.copyWith(color: c.muted),
      errorStyle: text.bodySmall?.copyWith(color: error),
      prefixIconColor: c.muted,
      suffixIconColor: c.muted,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: fieldBorder(c.rule2),
      enabledBorder: fieldBorder(c.rule2),
      disabledBorder: fieldBorder(c.rule),
      focusedBorder: fieldBorder(c.accent, 2),
      errorBorder: fieldBorder(error),
      focusedErrorBorder: fieldBorder(error, 2),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.accent,
      selectionColor: c.accent.withValues(alpha: 0.22),
      selectionHandleColor: c.accent,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.onAccent : c.rule2,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.accent : c.paper3,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.accent : c.rule2,
      ),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.accent : c.rule2,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(2))),
      side: BorderSide(color: c.rule2, width: 1.5),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.paper,
      surfaceTintColor: const Color(0x00000000),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.sheet)),
      titleTextStyle: text.headlineSmall,
      contentTextStyle: text.bodyLarge,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.paper,
      surfaceTintColor: const Color(0x00000000),
      elevation: 0,
      dragHandleColor: c.rule2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.paper,
      surfaceTintColor: const Color(0x00000000),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.box),
        side: BorderSide(color: c.rule),
      ),
      textStyle: text.bodyLarge?.copyWith(color: c.ink),
      labelTextStyle: WidgetStatePropertyAll(text.bodyLarge?.copyWith(color: c.ink)),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: c.paper,
      surfaceTintColor: const Color(0x00000000),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.sheet)),
      headerForegroundColor: c.ink,
      headerHeadlineStyle: text.headlineMedium,
      headerHelpStyle: text.labelMedium,
      dividerColor: c.rule,
      todayBorder: BorderSide(color: c.accent),
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: c.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.sheet)),
      hourMinuteShape: box,
      dayPeriodShape: box,
      helpTextStyle: text.labelMedium,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.ink,
      contentTextStyle: text.bodyMedium?.copyWith(color: c.paper),
      // The other theme's green, which reads on the inverted bar.
      actionTextColor: other.accent,
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: box,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(Radii.box)),
      textStyle: text.labelSmall?.copyWith(color: c.paper),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.accent,
      linearTrackColor: c.rule,
      circularTrackColor: const Color(0x00000000),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(c.muted.withValues(alpha: 0.5)),
    ),
  );
}

extension LiferThemeContext on BuildContext {
  LiferColors get colors => Theme.of(this).extension<LiferColors>()!;
  TextTheme get textStyles => Theme.of(this).textTheme;
}
