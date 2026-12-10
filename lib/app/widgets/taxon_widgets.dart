import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/group_icon.dart';
import 'package:lifer/app/widgets/remote_photo.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:material_ui/material_ui.dart';

/// A taxon's photo in a square slot with a hairline edge, or its group's
/// glyph on the second neutral when there is no photo.
///
/// Decorative: the row it sits in carries the name for screen readers.
class TaxonThumb extends StatelessWidget {
  const new({required this.photo, required this.group, super.key, this.size = 52});

  final TaxonPhotoRow? photo;
  final LifeGroup group;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final placeholder = ColoredBox(
      color: colors.sheet2,
      child: Center(child: GroupIcon(group, size: size * 0.5)),
    );
    final url = _urlFor(photo, size * MediaQuery.devicePixelRatioOf(context));
    const radius = BorderRadius.all(Radius.circular(Radii.box));
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: colors.rule),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: url == null ? placeholder : RemotePhoto(url: url, placeholder: placeholder),
          ),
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

/// A taxon's names, set as a field guide sets them: the common name first
/// (or the scientific name, if you prefer that in Settings), then the other
/// beneath it, after the rank when the taxon is not a species.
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

  /// Shown after the primary name, such as a "Lifer" tag.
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
        fontStyle: names.primaryItalic ? FontStyle.italic : FontStyle.normal,
      ),
    );
    final rank = showRank && taxon.rank != 'species' ? rankLabel(taxon.rank) : null;
    final secondary = names.secondary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (trailing == null)
          primary
        else
          // The tag follows the name, or goes under it when there's no room,
          // so that it never cuts the name short.
          Wrap(
            spacing: Insets.xs,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [primary, trailing!],
          ),
        if (secondary != null || rank != null)
          Text.rich(
            TextSpan(
              children: [
                if (rank != null)
                  TextSpan(
                    text: secondary == null ? rank : '$rank ',
                    style: text.labelMedium?.copyWith(color: colors.muted),
                  ),
                if (secondary != null)
                  TextSpan(
                    text: secondary,
                    style: names.secondaryScientific
                        ? text.scientific.copyWith(
                            color: colors.muted,
                            fontStyle: names.secondaryItalic ? FontStyle.italic : FontStyle.normal,
                          )
                        : text.bodyMedium?.copyWith(color: colors.muted),
                  ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }
}

/// Which name goes first, which is the scientific one, and which are italic.
class NamesForDisplay {
  const new({
    required this.primary,
    required this.primaryItalic,
    this.secondary,
    this.secondaryItalic = false,
    this.secondaryScientific = false,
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
            secondaryScientific: true,
          );
  }

  final String primary;
  final bool primaryItalic;
  final String? secondary;
  final bool secondaryItalic;

  /// Whether [secondary] is the scientific name, set in italic where the
  /// rank calls for it.
  final bool secondaryScientific;
}

/// A word of status beside a record, such as "Lifer" or "To identify", set
/// as a small map label: first-time ground on access-land yellow, anything
/// else in a plain outline.
class Tag extends StatelessWidget {
  const new(this.label, {super.key, this.good = false});

  final String label;

  /// First-time ground, such as a lifer, rather than something to sort out.
  final bool good;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: good ? colors.access : null,
        borderRadius: BorderRadius.circular(Radii.box),
        border: Border.all(color: good ? colors.accessEdge : colors.rule2, width: good ? 1.5 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        child: Text(
          label,
          style: context.textStyles.labelSmall?.copyWith(
            fontSize: 13,
            color: good ? colors.ink : colors.ink2,
            fontWeight: good ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// A tick for species you have seen, in footpath green: ground you have
/// walked.
class SeenMark extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'On your list',
      child: Icon(Icons.check, size: 20, color: context.colors.path),
    );
  }
}
