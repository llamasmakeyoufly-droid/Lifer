import 'package:lifer/domain/kingdom.dart';
import 'package:material_ui/material_ui.dart';

/// Lifer's colour roles (see docs/06-design.md), available from any widget as
/// `context.colors`.
@immutable
class LiferColors extends ThemeExtension<LiferColors> {
  const new({
    required this.ground,
    required this.surface,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.line,
    required this.divider,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.amber,
    required this.amberSoft,
    required this.kingdomColors,
  });

  /// App background.
  final Color ground;

  /// Cards, sheets and the tab bar.
  final Color surface;

  /// Primary text.
  final Color ink;

  /// Secondary text and scientific names.
  final Color ink2;

  /// Captions and metadata.
  final Color ink3;

  /// Borders and the tab bar's top edge.
  final Color line;

  /// Dividers between rows inside a card.
  final Color divider;

  /// Lifer green: actions and selection.
  final Color accent;

  /// Text and icons on [accent].
  final Color onAccent;

  /// Selected chips and "you are here" rows.
  final Color accentSoft;

  /// Lifer moments only.
  final Color amber;

  /// Lifer badges and banners.
  final Color amberSoft;

  /// One colour per [Kingdom], in [Kingdom.values] order.
  final List<Color> kingdomColors;

  /// The colour of [kingdom]. Always pair it with a label or icon.
  Color kingdom(Kingdom kingdom) => kingdomColors[kingdom.index];

  static const light = LiferColors(
    ground: Color(0xFFF2F5F1),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF13241D),
    ink2: Color(0xFF4A5C54),
    ink3: Color(0xFF5F6F68),
    line: Color(0xFFD9E2DC),
    divider: Color(0xFFE6ECE8),
    accent: Color(0xFF17643F),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFE2F0E6),
    amber: Color(0xFF8A4300),
    amberSoft: Color(0xFFFBE9D4),
    kingdomColors: [
      Color(0xFF2D5F99), // animals
      Color(0xFF2F7A43), // plants
      Color(0xFF9A5418), // fungi
      Color(0xFF7A4FA8), // chromista
      Color(0xFFA8396A), // protozoa
      Color(0xFF56636B), // bacteria
      Color(0xFF7A6A12), // archaea
      Color(0xFF5F6F68), // other
    ],
  );

  static const dark = LiferColors(
    ground: Color(0xFF0E1814),
    surface: Color(0xFF16231E),
    ink: Color(0xFFE6EEE9),
    ink2: Color(0xFFB4C3BB),
    ink3: Color(0xFF93A39B),
    line: Color(0xFF2A3832),
    divider: Color(0xFF22302A),
    accent: Color(0xFF7FD1A3),
    onAccent: Color(0xFF0E1814),
    accentSoft: Color(0xFF1D3A2B),
    amber: Color(0xFFF2B36B),
    amberSoft: Color(0xFF3A2A17),
    kingdomColors: [
      Color(0xFF7FA9DD),
      Color(0xFF7CC48E),
      Color(0xFFD9A06A),
      Color(0xFFB597DB),
      Color(0xFFE58BB3),
      Color(0xFFA3B0B8),
      Color(0xFFCDBB5E),
      Color(0xFF93A39B),
    ],
  );

  @override
  LiferColors copyWith({
    Color? ground,
    Color? surface,
    Color? ink,
    Color? ink2,
    Color? ink3,
    Color? line,
    Color? divider,
    Color? accent,
    Color? onAccent,
    Color? accentSoft,
    Color? amber,
    Color? amberSoft,
    List<Color>? kingdomColors,
  }) {
    return LiferColors(
      ground: ground ?? this.ground,
      surface: surface ?? this.surface,
      ink: ink ?? this.ink,
      ink2: ink2 ?? this.ink2,
      ink3: ink3 ?? this.ink3,
      line: line ?? this.line,
      divider: divider ?? this.divider,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentSoft: accentSoft ?? this.accentSoft,
      amber: amber ?? this.amber,
      amberSoft: amberSoft ?? this.amberSoft,
      kingdomColors: kingdomColors ?? this.kingdomColors,
    );
  }

  @override
  LiferColors lerp(LiferColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return LiferColors(
      ground: mix(ground, other.ground),
      surface: mix(surface, other.surface),
      ink: mix(ink, other.ink),
      ink2: mix(ink2, other.ink2),
      ink3: mix(ink3, other.ink3),
      line: mix(line, other.line),
      divider: mix(divider, other.divider),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      accentSoft: mix(accentSoft, other.accentSoft),
      amber: mix(amber, other.amber),
      amberSoft: mix(amberSoft, other.amberSoft),
      kingdomColors: [
        for (var i = 0; i < kingdomColors.length; i++)
          mix(kingdomColors[i], other.kingdomColors[i]),
      ],
    );
  }
}
