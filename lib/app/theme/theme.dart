import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';
import 'package:lifer/app/theme/colors.dart';
import 'package:material_ui/material_ui.dart';

export 'package:lifer/app/theme/colors.dart';

/// Spacing and sizes (see DESIGN.md): one 4 dp unit, used in whole
/// multiples, tight within a group and generous between groups.
abstract final class Insets {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 40.0;

  /// Horizontal screen margin.
  static const screen = 16.0;

  /// Minimum touch target.
  static const touch = 48.0;

  /// The widest a column of content runs: about 70 characters of body
  /// text. A wider screen centres the column.
  static const measure = 600.0;

  /// The margin to add at each side of content [width] wide, beyond
  /// [screen], that holds its column to [measure]. Zero on a phone.
  static double extra(double width) => math.max(0, (width - measure) / 2 - screen);

  /// From this width the tabs move from the bar at the bottom to a rail at
  /// the side: tablets, and phones on their side.
  static const railFrom = 600.0;
}

/// Corners: one small radius for everything that sits on the sheet (photos,
/// fields, buttons, chips, labels), twice that for sheets and dialogs that
/// rise over it. Round things are circles.
abstract final class Radii {
  static const box = 4.0;
  static const sheet = 8.0;
}

/// Motion is for state, never decoration: a press, a selection, a page
/// arriving. One curve, short durations, and nothing at all when the person
/// has asked for less motion.
abstract final class Motion {
  /// Small state changes, such as a thumbnail's photo arriving.
  static const micro = Duration(milliseconds: 100);

  /// Selection, a tab opening, a value changing.
  static const short = Duration(milliseconds: 200);

  /// Larger changes: the species photo arriving, a page.
  static const long = Duration(milliseconds: 300);

  /// Material's standard ease: quick to answer, gentle to settle.
  static const easeOut = Cubic(0.2, 0, 0, 1);

  /// For something moving from one place on screen to another.
  static const easeInOut = Cubic(0.65, 0, 0.35, 1);

  /// [duration], or nothing when the person has asked for less motion.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

/// Fira Sans: everything, from the wordmark to the credits. A humanist sans
/// cut for small screens, close kin to the lettering of a walker's map.
/// Its italic sets scientific names.
const _sans = 'FiraSans';

/// Fira Sans Condensed: the map's own labels, where words must fit beside
/// a mark: waypoints on a route, tabs down the sheet's edge, a scale.
const _condensed = 'FiraSansCondensed';

TextStyle _style(
  String family,
  FontWeight weight,
  double size,
  double lineHeight, {
  double tracking = 0,
  bool italic = false,
  bool tabular = false,
}) {
  return TextStyle(
    fontFamily: family,
    fontWeight: weight,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    fontSize: size,
    height: lineHeight / size,
    letterSpacing: size * tracking,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
  );
}

/// The type scale. Hierarchy comes from size and weight alone, in steps
/// big enough to see: 34, 30, 26, 22, 19, 16, 14, 12. Sizes are in sp, so
/// they follow the system text size.
TextTheme _textTheme(LiferColors c) {
  return TextTheme(
    displayLarge: _style(_sans, FontWeight.w700, 48, 52, tracking: -0.02),
    displayMedium: _style(_sans, FontWeight.w700, 40, 44, tracking: -0.015),
    displaySmall: _style(_sans, FontWeight.w700, 34, 40, tracking: -0.01),
    // The title on a cover band.
    headlineLarge: _style(_sans, FontWeight.w700, 30, 36, tracking: -0.01),
    // A species' name at the top of its page or your latest sighting.
    headlineMedium: _style(_sans, FontWeight.w700, 26, 32, tracking: -0.005),
    // Screen headers.
    headlineSmall: _style(_sans, FontWeight.w600, 22, 28),
    // Section headings.
    titleLarge: _style(_sans, FontWeight.w600, 19, 24),
    // Names in rows.
    titleMedium: _style(_sans, FontWeight.w600, 16, 22),
    // Small emphasis in running text.
    titleSmall: _style(_sans, FontWeight.w600, 14, 20),
    bodyLarge: _style(_sans, FontWeight.w400, 16, 24),
    bodyMedium: _style(_sans, FontWeight.w400, 14, 20),
    bodySmall: _style(_sans, FontWeight.w400, 13, 18),
    // Buttons.
    labelLarge: _style(_sans, FontWeight.w500, 15, 20, tracking: 0.005),
    // Field labels, chips, status labels and dates.
    labelMedium: _style(_sans, FontWeight.w500, 14, 18),
    // Captions, credits and navigation labels.
    labelSmall: _style(_sans, FontWeight.w500, 12, 16, tracking: 0.01),
  ).apply(bodyColor: c.ink, displayColor: c.ink);
}

/// Extra text styles that have no slot in [TextTheme].
extension LiferTextStyles on TextTheme {
  /// A scientific name under a common name: italic, by convention.
  TextStyle get scientific => _style(_sans, FontWeight.w400, 16, 22, italic: true);

  /// Counts in rows and tables, in figures of one width.
  TextStyle get number => _style(_sans, FontWeight.w500, 16, 20, tabular: true);

  /// The wordmark on the home cover.
  TextStyle get wordmark => _style(_sans, FontWeight.w800, 28, 32, tracking: -0.01);

  /// A label set on the map: a waypoint's name, a tab, a scale's figures.
  TextStyle get mapLabel => _style(_condensed, FontWeight.w500, 13, 16);

  /// The smaller map label, for figures under a scale bar.
  TextStyle get mapFigure => _style(_condensed, FontWeight.w500, 12, 14, tabular: true);
}

/// The platform's own page transitions, cut instantly when the person has
/// turned animations off.
class _Transitions extends PageTransitionsBuilder {
  const new(this.inner);

  final PageTransitionsBuilder inner;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return inner.buildTransitions(route, context, animation, secondaryAnimation, child);
  }
}

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.light ? LiferColors.light : LiferColors.dark;
  final isLight = brightness == Brightness.light;
  final other = isLight ? LiferColors.dark : LiferColors.light;
  final text = _textTheme(c);
  final box = RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.box));
  const clear = Color(0x00000000);

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.action,
    onPrimary: c.onAction,
    primaryContainer: c.action,
    onPrimaryContainer: c.onAction,
    secondary: c.link,
    onSecondary: c.sheet,
    secondaryContainer: c.linkSoft,
    onSecondaryContainer: c.ink,
    tertiary: c.path,
    onTertiary: c.sheet,
    tertiaryContainer: c.access,
    onTertiaryContainer: c.ink,
    error: c.error,
    onError: isLight ? const Color(0xFFFFFFFF) : const Color(0xFF1C1B19),
    errorContainer: isLight ? const Color(0xFFFDE3DF) : const Color(0xFF4E1B15),
    onErrorContainer: isLight ? const Color(0xFF6E140C) : const Color(0xFFFFDAD4),
    surface: c.sheet,
    onSurface: c.ink,
    onSurfaceVariant: c.muted,
    surfaceDim: c.sheet3,
    surfaceBright: c.sheet,
    surfaceContainerLowest: c.sheet,
    surfaceContainerLow: c.sheet,
    surfaceContainer: c.sheet2,
    surfaceContainerHigh: c.sheet2,
    surfaceContainerHighest: c.sheet3,
    surfaceTint: clear,
    outline: c.rule2,
    outlineVariant: c.rule,
    shadow: const Color(0xFF000000),
    scrim: const Color(0xFF000000),
    inverseSurface: c.ink,
    onInverseSurface: c.sheet,
    inversePrimary: other.action,
  );

  OutlineInputBorder fieldBorder(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(Radii.box),
    borderSide: BorderSide(color: color, width: width),
  );

  // Status-bar icons that read on the sheet.
  final overlay = isLight ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light;

  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.sheet,
    canvasColor: c.sheet,
    dividerColor: c.rule,
    fontFamily: _sans,
    textTheme: text,
    extensions: [c],
    splashFactory: InkRipple.splashFactory,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    focusColor: c.link.withValues(alpha: 0.16),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: _Transitions(PredictiveBackPageTransitionsBuilder()),
        // The iPhone keeps its own push and edge-swipe back.
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: c.sheet,
      foregroundColor: c.ink,
      surfaceTintColor: clear,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.headlineSmall,
      systemOverlayStyle: overlay,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.sheet2,
      surfaceTintColor: clear,
      elevation: 0,
      height: 80,
      indicatorColor: c.coverSoft,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => text.labelSmall?.copyWith(
          fontSize: 13,
          color: states.contains(WidgetState.selected) ? c.ink : c.muted,
          fontWeight: states.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) =>
            IconThemeData(size: 24, color: states.contains(WidgetState.selected) ? c.ink : c.muted),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: c.sheet2,
      elevation: 0,
      indicatorColor: c.coverSoft,
      labelType: NavigationRailLabelType.all,
      groupAlignment: -1,
      selectedLabelTextStyle: text.labelSmall?.copyWith(
        fontSize: 13,
        color: c.ink,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelTextStyle: text.labelSmall?.copyWith(
        fontSize: 13,
        color: c.muted,
        fontWeight: FontWeight.w500,
      ),
      selectedIconTheme: IconThemeData(size: 24, color: c.ink),
      unselectedIconTheme: IconThemeData(size: 24, color: c.muted),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.action,
      foregroundColor: c.onAction,
      elevation: 3,
      focusElevation: 3,
      hoverElevation: 4,
      highlightElevation: 3,
      extendedTextStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600, fontSize: 16),
      extendedIconLabelSpacing: Insets.xs,
      extendedPadding: const EdgeInsetsDirectional.only(start: Insets.md, end: Insets.lg),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    cardTheme: CardThemeData(
      color: c.sheet2,
      surfaceTintColor: clear,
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
      selectedColor: c.link,
    ),
    chipTheme: ChipThemeData(
      color: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.linkSoft : c.sheet,
      ),
      side: WidgetStateBorderSide.resolveWith(
        (states) => BorderSide(color: states.contains(WidgetState.selected) ? c.link : c.rule2),
      ),
      labelStyle: text.labelMedium?.copyWith(color: c.ink),
      secondaryLabelStyle: text.labelMedium?.copyWith(color: c.ink),
      checkmarkColor: c.link,
      iconTheme: IconThemeData(color: c.ink, size: 18),
      shape: box,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
      elevation: 0,
      pressElevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(Insets.touch, Insets.touch)),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: Insets.lg)),
        shape: WidgetStatePropertyAll(box),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? c.sheet3 : c.action,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? c.muted : c.onAction,
        ),
        textStyle: WidgetStatePropertyAll(text.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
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
        textStyle: WidgetStatePropertyAll(text.labelLarge),
      ),
    ),
    // Text buttons are links: grid blue.
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(Insets.touch, Insets.touch)),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: Insets.xs)),
        shape: WidgetStatePropertyAll(box),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? c.muted : c.link,
        ),
        textStyle: WidgetStatePropertyAll(text.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? c.rule2 : c.ink,
        ),
        minimumSize: const WidgetStatePropertyAll(Size(Insets.touch, Insets.touch)),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(box),
        side: WidgetStatePropertyAll(BorderSide(color: c.rule2)),
        textStyle: WidgetStatePropertyAll(text.labelMedium),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? c.linkSoft : c.sheet,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? c.ink : c.ink2,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: c.sheet,
      hintStyle: text.bodyLarge?.copyWith(color: c.muted),
      labelStyle: text.labelMedium?.copyWith(color: c.muted),
      floatingLabelStyle: text.labelMedium?.copyWith(color: c.ink2),
      helperStyle: text.bodySmall?.copyWith(color: c.muted),
      errorStyle: text.bodySmall?.copyWith(color: c.error),
      prefixIconColor: c.muted,
      suffixIconColor: c.muted,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: fieldBorder(c.rule2),
      enabledBorder: fieldBorder(c.rule2),
      disabledBorder: fieldBorder(c.rule),
      focusedBorder: fieldBorder(c.link, 2),
      errorBorder: fieldBorder(c.error),
      focusedErrorBorder: fieldBorder(c.error, 2),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.link,
      selectionColor: c.link.withValues(alpha: 0.24),
      selectionHandleColor: c.link,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.sheet : c.rule2,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.link : c.sheet3,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.link : c.rule2,
      ),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.link : c.rule2,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(2))),
      side: BorderSide(color: c.rule2, width: 1.5),
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.link : null,
      ),
      checkColor: WidgetStatePropertyAll(c.sheet),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.sheet,
      surfaceTintColor: clear,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.sheet)),
      titleTextStyle: text.headlineSmall,
      contentTextStyle: text.bodyLarge?.copyWith(color: c.ink2),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.sheet,
      surfaceTintColor: clear,
      elevation: 3,
      dragHandleColor: c.rule2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.sheet,
      surfaceTintColor: clear,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.box),
        side: BorderSide(color: c.rule),
      ),
      textStyle: text.bodyLarge?.copyWith(color: c.ink),
      labelTextStyle: WidgetStatePropertyAll(text.bodyLarge?.copyWith(color: c.ink)),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: c.sheet,
      surfaceTintColor: clear,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.sheet)),
      headerBackgroundColor: c.cover,
      headerForegroundColor: c.onCover,
      headerHeadlineStyle: text.headlineMedium,
      headerHelpStyle: text.labelMedium,
      dividerColor: c.rule,
      todayBorder: BorderSide(color: c.link),
      todayForegroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.sheet : c.link,
      ),
      dayBackgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.link : null,
      ),
      dayForegroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.sheet : null,
      ),
      yearBackgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.link : null,
      ),
      yearForegroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.sheet : null,
      ),
      confirmButtonStyle: TextButton.styleFrom(foregroundColor: c.link),
      cancelButtonStyle: TextButton.styleFrom(foregroundColor: c.link),
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: c.sheet,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.sheet)),
      hourMinuteShape: box,
      dayPeriodShape: box,
      helpTextStyle: text.labelMedium,
      dialHandColor: c.link,
      hourMinuteColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.linkSoft : c.sheet2,
      ),
      confirmButtonStyle: TextButton.styleFrom(foregroundColor: c.link),
      cancelButtonStyle: TextButton.styleFrom(foregroundColor: c.link),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.ink,
      contentTextStyle: text.bodyMedium?.copyWith(color: c.sheet),
      // An orange that reads on the inverted bar.
      actionTextColor: isLight ? const Color(0xFFFFB066) : const Color(0xFFA64F00),
      behavior: SnackBarBehavior.floating,
      elevation: 3,
      shape: box,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(Radii.box)),
      textStyle: text.labelSmall?.copyWith(color: c.sheet),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.link,
      linearTrackColor: c.rule,
      circularTrackColor: clear,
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
