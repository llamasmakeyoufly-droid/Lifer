import 'package:lifer/domain/life_group.dart';
import 'package:material_ui/material_ui.dart';

/// Lifer's colour roles (see DESIGN.md), available from any widget as
/// `context.colors`.
///
/// The app is a walker's map sheet: a white sheet under an Explorer-orange
/// cover, printed in a map's inks. Grid blue marks links and selection,
/// footpath green draws routes through the tree, and access-land yellow
/// washes first-time ground. Each group of life has its own ink, for its tab
/// down the sheet's edge and its branches in the tree.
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
    required this.cover,
    required this.onCover,
    required this.coverMark,
    required this.coverSoft,
    required this.action,
    required this.onAction,
    required this.link,
    required this.linkSoft,
    required this.path,
    required this.access,
    required this.accessEdge,
    required this.error,
    required this.groupFills,
    required this.onGroupFills,
    required this.groupLines,
    required this.groupCovers,
    required this.onGroupCovers,
  });

  /// The map sheet: the page itself.
  final Color sheet;

  /// The second neutral: the navigation bar, wells and empty photo slots.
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

  /// The cover band across the top of the main screens.
  final Color cover;

  /// Text and icons on [cover].
  final Color onCover;

  /// The wordmark on [cover].
  final Color coverMark;

  /// Behind the selected destination in the navigation bar.
  final Color coverSoft;

  /// The main action: the Log sighting button and filled buttons.
  final Color action;

  /// Text and icons on [action].
  final Color onAction;

  /// Grid blue: links, selection and focus.
  final Color link;

  /// Behind a selected chip, segment or row.
  final Color linkSoft;

  /// Footpath green: the route a species' lineage walks.
  final Color path;

  /// Access-land yellow: ground broken for the first time, such as a lifer.
  final Color access;

  /// The edge of an [access] wash.
  final Color accessEdge;

  /// Errors, and only errors.
  final Color error;

  /// One ink per [LifeGroup], in [LifeGroup.values] order: the fill of the
  /// group's tab.
  final List<Color> groupFills;

  /// Text on each of [groupFills].
  final List<Color> onGroupFills;

  /// Each group's ink for lines and glyphs on the sheet: [groupFills] where
  /// that reads on the sheet, a darker cut where it does not.
  final List<Color> groupLines;

  /// The band across the top of each group's pages: its tab's fill by day;
  /// by night, a deep shade of it, as the cover burns down to umber.
  final List<Color> groupCovers;

  /// Text and icons on each of [groupCovers].
  final List<Color> onGroupCovers;

  /// The fill of [group]'s tab. Always pair it with a label.
  Color groupFill(LifeGroup group) => groupFills[group.index];

  /// Text on [groupFill].
  Color onGroupFill(LifeGroup group) => onGroupFills[group.index];

  /// [group]'s ink for lines, glyphs and text on the sheet.
  Color groupLine(LifeGroup group) => groupLines[group.index];

  /// The band across the top of [group]'s pages.
  Color groupCover(LifeGroup group) => groupCovers[group.index];

  /// Text and icons on [groupCover].
  Color onGroupCover(LifeGroup group) => onGroupCovers[group.index];

  // Map inks, in LifeGroup order. Light fills take white labels, except the
  // minor-road yellow of the insects, which takes ink.
  static const _ink = Color(0xFF1C1B19);
  static const _white = Color(0xFFFFFFFF);

  static const light = LiferColors(
    sheet: Color(0xFFFFFFFF),
    sheet2: Color(0xFFF3F2EF),
    sheet3: Color(0xFFE7E5E0),
    ink: _ink,
    ink2: Color(0xFF45423C),
    muted: Color(0xFF5E5A52),
    rule: Color(0xFFE2E0DA),
    rule2: Color(0xFF8A867D),
    cover: Color(0xFFF28A1E),
    onCover: _ink,
    coverMark: _ink,
    coverSoft: Color(0xFFFFDDB4),
    action: Color(0xFFF28A1E),
    onAction: _ink,
    link: Color(0xFF1F64B4),
    linkSoft: Color(0xFFDCE8F7),
    path: Color(0xFF2F8F3A),
    access: Color(0xFFFFF0A6),
    accessEdge: Color(0xFFCC6E00),
    error: Color(0xFFC8281A),
    groupFills: _lightFills,
    onGroupFills: _onLightFills,
    groupLines: [
      Color(0xFF2B4CC4),
      Color(0xFFB8460F),
      Color(0xFF66751B),
      Color(0xFF6A3FA6),
      Color(0xFF0A6FA8),
      Color(0xFF8F6700), // the yellow, cut darker to read on white
      Color(0xFFB32D5E),
      Color(0xFF0E7C7E),
      Color(0xFF55606E),
      Color(0xFF3A7D1E),
      Color(0xFF8A4420),
      Color(0xFF7A5C12),
      Color(0xFFA3478F),
      Color(0xFF6B6862),
    ],
    groupCovers: _lightFills,
    onGroupCovers: _onLightFills,
  );

  static const List<Color> _lightFills = [
    Color(0xFF2B4CC4), // birds: lake blue
    Color(0xFFB8460F), // mammals: road oxide
    Color(0xFF66751B), // reptiles: heath olive
    Color(0xFF6A3FA6), // amphibians: boundary violet
    Color(0xFF0A6FA8), // fish: river blue
    Color(0xFFE8A800), // insects: minor-road yellow
    Color(0xFFB32D5E), // arachnids: tourist magenta
    Color(0xFF0E7C7E), // molluscs: tide teal
    Color(0xFF55606E), // other animals: slate
    Color(0xFF3A7D1E), // plants: woodland green
    Color(0xFF8A4420), // fungi: contour brown
    Color(0xFF7A5C12), // kelp and diatoms: kelp
    Color(0xFFA3478F), // protozoa: heather
    Color(0xFF6B6862), // other life: pencil
  ];

  static const List<Color> _onLightFills = [
    _white, _white, _white, _white, _white, _ink, _white, //
    _white, _white, _white, _white, _white, _white, _white,
  ];

  /// The night sheet: a dark ground, the cover burnt down to umber with an
  /// orange wordmark, and the inks lifted so they read on it.
  static const dark = LiferColors(
    sheet: Color(0xFF141312),
    sheet2: Color(0xFF1E1D1B),
    sheet3: Color(0xFF2A2926),
    ink: Color(0xFFF2F0EB),
    ink2: Color(0xFFD2CEC6),
    muted: Color(0xFFA9A49A),
    rule: Color(0xFF34322E),
    rule2: Color(0xFF77736B),
    cover: Color(0xFF3D2408),
    onCover: Color(0xFFFFE7CC),
    coverMark: Color(0xFFFF9E3D),
    coverSoft: Color(0xFF5A3510),
    action: Color(0xFFFF9E3D),
    onAction: _ink,
    link: Color(0xFF8DB8F2),
    linkSoft: Color(0xFF1E3350),
    path: Color(0xFF6CC77A),
    access: Color(0xFF4A4012),
    accessEdge: Color(0xFFE0A040),
    error: Color(0xFFFF8A7A),
    groupFills: _darkInks,
    onGroupFills: [
      _ink, _ink, _ink, _ink, _ink, _ink, _ink, //
      _ink, _ink, _ink, _ink, _ink, _ink, _ink,
    ],
    groupLines: _darkInks,
    // Each fill a third of the way up from the night sheet: 6.8:1 or more
    // under its lifted ink, the yellow 5.3:1.
    groupCovers: [
      Color(0xFF1C2750),
      Color(0xFF4D2511),
      Color(0xFF313515),
      Color(0xFF322246),
      Color(0xFF103346),
      Color(0xFF5E470C),
      Color(0xFF4C1C2D),
      Color(0xFF123838),
      Color(0xFF2B2E32),
      Color(0xFF213816),
      Color(0xFF3D2417),
      Color(0xFF382D12),
      Color(0xFF46253E),
      Color(0xFF32312E),
    ],
    onGroupCovers: _darkInks,
  );

  static const _darkInks = [
    Color(0xFF9DB0FF),
    Color(0xFFFFA477),
    Color(0xFFC3D36A),
    Color(0xFFC9A8F5),
    Color(0xFF7FC6F0),
    Color(0xFFF2C341),
    Color(0xFFF59ABB),
    Color(0xFF6FD0CF),
    Color(0xFFB4BECB),
    Color(0xFF9BD27A),
    Color(0xFFE0A784),
    Color(0xFFD9BD72),
    Color(0xFFEBA3DA),
    Color(0xFFC4C0B8),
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
    Color? cover,
    Color? onCover,
    Color? coverMark,
    Color? coverSoft,
    Color? action,
    Color? onAction,
    Color? link,
    Color? linkSoft,
    Color? path,
    Color? access,
    Color? accessEdge,
    Color? error,
    List<Color>? groupFills,
    List<Color>? onGroupFills,
    List<Color>? groupLines,
    List<Color>? groupCovers,
    List<Color>? onGroupCovers,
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
      cover: cover ?? this.cover,
      onCover: onCover ?? this.onCover,
      coverMark: coverMark ?? this.coverMark,
      coverSoft: coverSoft ?? this.coverSoft,
      action: action ?? this.action,
      onAction: onAction ?? this.onAction,
      link: link ?? this.link,
      linkSoft: linkSoft ?? this.linkSoft,
      path: path ?? this.path,
      access: access ?? this.access,
      accessEdge: accessEdge ?? this.accessEdge,
      error: error ?? this.error,
      groupFills: groupFills ?? this.groupFills,
      onGroupFills: onGroupFills ?? this.onGroupFills,
      groupLines: groupLines ?? this.groupLines,
      groupCovers: groupCovers ?? this.groupCovers,
      onGroupCovers: onGroupCovers ?? this.onGroupCovers,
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
      cover: mix(cover, other.cover),
      onCover: mix(onCover, other.onCover),
      coverMark: mix(coverMark, other.coverMark),
      coverSoft: mix(coverSoft, other.coverSoft),
      action: mix(action, other.action),
      onAction: mix(onAction, other.onAction),
      link: mix(link, other.link),
      linkSoft: mix(linkSoft, other.linkSoft),
      path: mix(path, other.path),
      access: mix(access, other.access),
      accessEdge: mix(accessEdge, other.accessEdge),
      error: mix(error, other.error),
      groupFills: mixAll(groupFills, other.groupFills),
      onGroupFills: mixAll(onGroupFills, other.onGroupFills),
      groupLines: mixAll(groupLines, other.groupLines),
      groupCovers: mixAll(groupCovers, other.groupCovers),
      onGroupCovers: mixAll(onGroupCovers, other.onGroupCovers),
    );
  }
}
