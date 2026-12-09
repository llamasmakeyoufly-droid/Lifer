import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/group_icon.dart';
import 'package:lifer/app/widgets/remote_photo.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:material_ui/material_ui.dart';

/// A rounded square photo of a taxon, or its group's icon when there is none.
///
/// Decorative: the row it sits in carries the name for screen readers.
class TaxonThumb extends StatelessWidget {
  const new({
    required this.photo,
    required this.group,
    super.key,
    this.size = 52,
    this.radius = Radii.thumb,
  });

  final TaxonPhotoRow? photo;
  final LifeGroup group;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: groupTint(context, group),
      child: Center(child: GroupIcon(group, size: size * 0.46)),
    );
    final url = _urlFor(photo, size * MediaQuery.devicePixelRatioOf(context));
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox.square(
          dimension: size,
          child: url == null ? placeholder : RemotePhoto(url: url, placeholder: placeholder),
        ),
      ),
    );
  }

  /// iNaturalist serves square (75 px), small (240), medium (500) and large
  /// (1024) sizes; pick the smallest that stays sharp.
  static String? _urlFor(TaxonPhotoRow? photo, double pixels) {
    final square = photo?.urlSquare;
    if (photo == null || square == null) return photo?.urlMedium;
    if (pixels <= 75) return square;
    if (pixels <= 240 && square.contains('/square.')) {
      return square.replaceFirst('/square.', '/small.');
    }
    return photo.urlMedium ?? square;
  }
}

/// A taxon's names: the common name first (or the scientific name, if you
/// prefer that in Settings), then the other with its rank.
class TaxonNameText extends ConsumerWidget {
  const new({
    required this.taxon,
    super.key,
    this.showRank = true,
    this.trailing,
    this.primaryStyle,
    this.maxLines = 1,
  });

  final TaxonRow taxon;
  final bool showRank;

  /// Shown after the primary name, such as a "LIFER" badge.
  final Widget? trailing;
  final TextStyle? primaryStyle;
  final int maxLines;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scientificFirst = ref.watch(settingsProvider.select((s) => s.scientificNamesFirst));
    final text = context.textStyles;
    final colors = context.colors;
    final names = NamesForDisplay.of(taxon, scientificFirst: scientificFirst);
    final primary = Text(
      names.primary,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: (primaryStyle ?? text.titleMedium)?.copyWith(
        fontStyle: names.primaryItalic ? FontStyle.italic : null,
      ),
    );
    final secondaryStyle = text.bodySmall?.copyWith(color: colors.ink2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (trailing == null)
          primary
        else
          // The badge follows the name, or goes under it when there's no room,
          // so that it never cuts the name short.
          Wrap(
            spacing: 6,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [primary, trailing!],
          ),
        if (names.secondary != null || showRank)
          Text.rich(
            TextSpan(
              children: [
                if (names.secondary != null)
                  TextSpan(
                    text: names.secondary,
                    style: TextStyle(fontStyle: names.secondaryItalic ? FontStyle.italic : null),
                  ),
                if (names.secondary != null && showRank) const TextSpan(text: ' · '),
                if (showRank) TextSpan(text: rankLabel(taxon.rank)),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: secondaryStyle,
          ),
      ],
    );
  }
}

/// Which name goes first, and which are italic.
class NamesForDisplay {
  const new({
    required this.primary,
    required this.primaryItalic,
    this.secondary,
    this.secondaryItalic = false,
  });

  factory of(TaxonRow taxon, {bool scientificFirst = false}) {
    final italic = taxon.isItalic;
    if (!taxon.hasCommonName) {
      return NamesForDisplay(primary: taxon.scientificName, primaryItalic: italic);
    }
    final common = taxon.displayName;
    return scientificFirst
        ? NamesForDisplay(primary: taxon.scientificName, primaryItalic: italic, secondary: common)
        : NamesForDisplay(
            primary: common,
            primaryItalic: false,
            secondary: taxon.scientificName,
            secondaryItalic: italic,
          );
  }

  final String primary;
  final bool primaryItalic;
  final String? secondary;
  final bool secondaryItalic;
}

/// A small amber pill: "LIFER", "NEW FOR YOU".
class LiferBadge extends StatelessWidget {
  const new(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(color: colors.amberSoft, borderRadius: BorderRadius.circular(999)),
      child: Text(
        label,
        style: context.textStyles.overline.copyWith(color: colors.amber, height: 16 / 11),
      ),
    );
  }
}

/// A green tick for species you have seen.
class SeenMark extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'On your list',
      child: Icon(Icons.check_circle, size: 18, color: context.colors.accent),
    );
  }
}
