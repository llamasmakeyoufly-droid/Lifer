import 'package:lifer/domain/kingdom.dart';
import 'package:material_ui/material_ui.dart';

/// Lifer's colour roles (see docs/06-design.md), available from any widget as
/// `context.colors`.
///
/// The interface is paper, ink and hairline rules; colour belongs to the
/// photographs, to one leaf-green signal and to the kingdoms of the tree.
/// Every neutral leans a little green, as ink and paper do outdoors.
@immutable
class LiferColors extends ThemeExtension<LiferColors> {
  const new({
    required this.paper,
    required this.paper2,
    required this.paper3,
    required this.ink,
    required this.ink2,
    required this.muted,
    required this.rule,
    required this.rule2,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.kingdomColors,
  });

  /// The page.
  final Color paper;

  /// The second neutral: the tab bar, wells, notes and empty photo slots.
  final Color paper2;

  /// Pressed rows, and anything that sits on [paper2].
  final Color paper3;

  /// Headings, species names and the main text.
  final Color ink;

  /// Running text and values.
  final Color ink2;

  /// Labels, dates, places and scientific names under a common name.
  final Color muted;

  /// Hairlines between rows and sections.
  final Color rule;

  /// The edges of controls: text fields, chips and outlined buttons.
  final Color rule2;

  /// Leaf green, kept for the main action, selection, focus and lifers.
  final Color accent;

  /// Text and icons on [accent].
  final Color onAccent;

  /// Behind a selected chip or the row you are on.
  final Color accentSoft;

  /// One colour per [Kingdom], in [Kingdom.values] order.
  final List<Color> kingdomColors;

  /// The colour of [kingdom]. Always pair it with a label or icon.
  Color kingdom(Kingdom kingdom) => kingdomColors[kingdom.index];

  static const light = LiferColors(
    paper: Color(0xFFFAFAF7),
    paper2: Color(0xFFF1F2EC),
    paper3: Color(0xFFE6E7DF),
    ink: Color(0xFF072311),
    ink2: Color(0xFF223C28),
    muted: Color(0xFF4D5D4C),
    rule: Color(0xFFD7D9CE),
    rule2: Color(0xFF7D8B78),
    accent: Color(0xFF1F6A19),
    onAccent: Color(0xFFFAFAF7),
    accentSoft: Color(0xFFDBEFD1),
    // Pigments from a field-guide plate, all at about the same weight.
    kingdomColors: [
      Color(0xFF386695), // animals: slate blue
      Color(0xFF3F7932), // plants: sap green
      Color(0xFF855831), // fungi: raw umber
      Color(0xFF756A24), // chromista: kelp olive
      Color(0xFF9D486C), // protozoa: rose madder
      Color(0xFF457179), // bacteria: grey teal
      Color(0xFF936D24), // archaea: yellow ochre
      Color(0xFF72726C), // other: pencil grey
    ],
  );

  static const dark = LiferColors(
    paper: Color(0xFF0F1410),
    paper2: Color(0xFF171E18),
    paper3: Color(0xFF1F2821),
    ink: Color(0xFFECEADE),
    ink2: Color(0xFFC9CDBE),
    muted: Color(0xFFA1AB9C),
    rule: Color(0xFF303830),
    rule2: Color(0xFF637060),
    accent: Color(0xFF99D079),
    onAccent: Color(0xFF0F1410),
    accentSoft: Color(0xFF1C3517),
    kingdomColors: [
      Color(0xFF84AFDC),
      Color(0xFF8BC27F),
      Color(0xFFCEA07B),
      Color(0xFFBDB372),
      Color(0xFFDD90AE),
      Color(0xFF8AB3BB),
      Color(0xFFD7B16F),
      Color(0xFFABABA4),
    ],
  );

  @override
  LiferColors copyWith({
    Color? paper,
    Color? paper2,
    Color? paper3,
    Color? ink,
    Color? ink2,
    Color? muted,
    Color? rule,
    Color? rule2,
    Color? accent,
    Color? onAccent,
    Color? accentSoft,
    List<Color>? kingdomColors,
  }) {
    return LiferColors(
      paper: paper ?? this.paper,
      paper2: paper2 ?? this.paper2,
      paper3: paper3 ?? this.paper3,
      ink: ink ?? this.ink,
      ink2: ink2 ?? this.ink2,
      muted: muted ?? this.muted,
      rule: rule ?? this.rule,
      rule2: rule2 ?? this.rule2,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentSoft: accentSoft ?? this.accentSoft,
      kingdomColors: kingdomColors ?? this.kingdomColors,
    );
  }

  @override
  LiferColors lerp(LiferColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return LiferColors(
      paper: mix(paper, other.paper),
      paper2: mix(paper2, other.paper2),
      paper3: mix(paper3, other.paper3),
      ink: mix(ink, other.ink),
      ink2: mix(ink2, other.ink2),
      muted: mix(muted, other.muted),
      rule: mix(rule, other.rule),
      rule2: mix(rule2, other.rule2),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      accentSoft: mix(accentSoft, other.accentSoft),
      kingdomColors: [
        for (var i = 0; i < kingdomColors.length; i++)
          mix(kingdomColors[i], other.kingdomColors[i]),
      ],
    );
  }
}
