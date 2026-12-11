import 'package:lifer/domain/life_group.dart';
import 'package:material_ui/material_ui.dart';

/// Lifer's colour roles (see DESIGN.md), available from any widget as
/// `context.colors`.
///
/// Quiet paper and charcoal surfaces, with one green ink for actions and
/// selection. Group colours are muted annotations rather than page-sized
/// blocks. New branches use a light tonal wash and a filled node.
@immutable
class LiferColors extends ThemeExtension<LiferColors> {
  const new({
    required this.sheet,
    required this.sheet2,
    required this.sheet3,
    required this.ink,
    required this.ink2,
    required this.muted,
    required this.rule,
    required this.rule2,
    required this.action,
    required this.onAction,
    required this.link,
    required this.linkSoft,
    required this.path,
    required this.access,
    required this.error,
    required this.groupFills,
    required this.groupLines,
  });

  /// The map sheet: the page itself.
  final Color sheet;

  /// The second neutral for wells and empty photo slots.
  final Color sheet2;

  /// Pressed rows, and anything that sits on [sheet2].
  final Color sheet3;

  /// Headings, names and the main text.
  final Color ink;

  /// Running text and values.
  final Color ink2;

  /// Labels, dates, places and credits.
  final Color muted;

  /// Hairlines between rows and sections.
  final Color rule;

  /// The edges of controls: text fields, chips and outlined buttons.
  final Color rule2;

  /// The main action: the Log sighting button and filled buttons.
  final Color action;

  /// Text and icons on [action].
  final Color onAction;

  /// Links, selection and focus, in the same ink as the main action.
  final Color link;

  /// Behind a selected chip, segment or row.
  final Color linkSoft;

  /// The fine lines connecting taxonomic ranks.
  final Color path;

  /// A quiet wash for a new branch or lifer.
  final Color access;

  /// Errors, and only errors.
  final Color error;

  /// Muted node fills and the corresponding glyph colours in [LifeGroup.values] order.
  final List<Color> groupFills;
  final List<Color> groupLines;

  Color groupFill(LifeGroup group) => groupFills[group.index];
  Color groupLine(LifeGroup group) => groupLines[group.index];

  static const _ink = Color(0xFF28352E);
  static const _paper = Color(0xFFF8F9F6);
  static const _night = Color(0xFF19201D);
  static const _nightInk = Color(0xFFE4EAE3);

  static const light = LiferColors(
    sheet: _paper,
    sheet2: Color(0xFFEDF0EA),
    sheet3: Color(0xFFE1E6DD),
    ink: _ink,
    ink2: Color(0xFF4B5850),
    muted: Color(0xFF626E65),
    rule: Color(0xFFDCE2D9),
    rule2: Color(0xFF7B877D),
    action: Color(0xFF3D624E),
    onAction: Color(0xFFFFFFFF),
    link: Color(0xFF3D624E),
    linkSoft: Color(0xFFE3EBE1),
    path: Color(0xFF6A806F),
    access: Color(0xFFE8EEE4),
    error: Color(0xFFAC453C),
    groupFills: _lightFills,
    groupLines: _lightInks,
  );

  // LifeGroup order. Colour supports the group name, never replaces it.
  static const _lightFills = [
    Color(0xFFE4EBED), // birds
    Color(0xFFECE5DE), // mammals
    Color(0xFFE7EBDD), // reptiles
    Color(0xFFE9E5ED), // amphibians
    Color(0xFFE0EBEB), // fish
    Color(0xFFF0EBDD), // insects
    Color(0xFFEDE3E5), // arachnids
    Color(0xFFE0EBE6), // molluscs
    Color(0xFFE5E8E8), // other animals
    Color(0xFFE3EBDF), // plants
    Color(0xFFECE5DF), // fungi
    Color(0xFFEBE8DB), // kelp and diatoms
    Color(0xFFEAE3E9), // protozoa
    Color(0xFFE7E7E2), // other life
  ];

  static const _lightInks = [
    Color(0xFF4D6470),
    Color(0xFF755D4B),
    Color(0xFF5D6947),
    Color(0xFF6A5D76),
    Color(0xFF45696D),
    Color(0xFF756437),
    Color(0xFF795962),
    Color(0xFF476C5E),
    Color(0xFF586568),
    Color(0xFF526D46),
    Color(0xFF765E4C),
    Color(0xFF6F683F),
    Color(0xFF745C70),
    Color(0xFF62675C),
  ];

  /// Charcoal surfaces with the same hierarchy and a lifted green ink.
  static const dark = LiferColors(
    sheet: _night,
    sheet2: Color(0xFF242D27),
    sheet3: Color(0xFF303C33),
    ink: _nightInk,
    ink2: Color(0xFFC3CEC2),
    muted: Color(0xFFA2AFA3),
    rule: Color(0xFF354238),
    rule2: Color(0xFF7B8B7E),
    action: Color(0xFFB0CBB5),
    onAction: _night,
    link: Color(0xFFB0CBB5),
    linkSoft: Color(0xFF344A3B),
    path: Color(0xFF8CA590),
    access: Color(0xFF2C3C30),
    error: Color(0xFFF0A69C),
    groupFills: _darkFills,
    groupLines: _darkInks,
  );

  static const _darkFills = [
    Color(0xFF2B373D),
    Color(0xFF3B332C),
    Color(0xFF333B2B),
    Color(0xFF36313D),
    Color(0xFF293A3B),
    Color(0xFF3B3829),
    Color(0xFF3D3034),
    Color(0xFF293C32),
    Color(0xFF30393B),
    Color(0xFF2E3C2B),
    Color(0xFF3B332B),
    Color(0xFF3B392B),
    Color(0xFF3B3039),
    Color(0xFF343930),
  ];

  static const _darkInks = [
    Color(0xFFADC1CA),
    Color(0xFFCCB9A8),
    Color(0xFFB8C3A3),
    Color(0xFFC1B5CE),
    Color(0xFFA9C7C9),
    Color(0xFFCCBF95),
    Color(0xFFD0AFB8),
    Color(0xFFA6C9B8),
    Color(0xFFB3C1C3),
    Color(0xFFB3C9A5),
    Color(0xFFCCB8A5),
    Color(0xFFC8C197),
    Color(0xFFC9B0C4),
    Color(0xFFBFC4B5),
  ];

  @override
  LiferColors copyWith({
    Color? sheet,
    Color? sheet2,
    Color? sheet3,
    Color? ink,
    Color? ink2,
    Color? muted,
    Color? rule,
    Color? rule2,
    Color? action,
    Color? onAction,
    Color? link,
    Color? linkSoft,
    Color? path,
    Color? access,
    Color? error,
    List<Color>? groupFills,
    List<Color>? groupLines,
  }) {
    return LiferColors(
      sheet: sheet ?? this.sheet,
      sheet2: sheet2 ?? this.sheet2,
      sheet3: sheet3 ?? this.sheet3,
      ink: ink ?? this.ink,
      ink2: ink2 ?? this.ink2,
      muted: muted ?? this.muted,
      rule: rule ?? this.rule,
      rule2: rule2 ?? this.rule2,
      action: action ?? this.action,
      onAction: onAction ?? this.onAction,
      link: link ?? this.link,
      linkSoft: linkSoft ?? this.linkSoft,
      path: path ?? this.path,
      access: access ?? this.access,
      error: error ?? this.error,
      groupFills: groupFills ?? this.groupFills,
      groupLines: groupLines ?? this.groupLines,
    );
  }

  @override
  LiferColors lerp(LiferColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    List<Color> mixAll(List<Color> a, List<Color> b) => [
      for (var i = 0; i < a.length; i++) mix(a[i], b[i]),
    ];
    return LiferColors(
      sheet: mix(sheet, other.sheet),
      sheet2: mix(sheet2, other.sheet2),
      sheet3: mix(sheet3, other.sheet3),
      ink: mix(ink, other.ink),
      ink2: mix(ink2, other.ink2),
      muted: mix(muted, other.muted),
      rule: mix(rule, other.rule),
      rule2: mix(rule2, other.rule2),
      action: mix(action, other.action),
      onAction: mix(onAction, other.onAction),
      link: mix(link, other.link),
      linkSoft: mix(linkSoft, other.linkSoft),
      path: mix(path, other.path),
      access: mix(access, other.access),
      error: mix(error, other.error),
      groupFills: mixAll(groupFills, other.groupFills),
      groupLines: mixAll(groupLines, other.groupLines),
    );
  }
}
