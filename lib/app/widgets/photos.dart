import 'dart:async';

import 'package:lifer/app/links.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/group_icon.dart';
import 'package:lifer/app/widgets/remote_photo.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/domain/credits.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:material_ui/material_ui.dart';

/// A taxon's photo filling its box, such as the picture at the top of a
/// page. Without one, its group's glyph on the second neutral.
///
/// Decorative: the page around it names what it shows.
class LargePhoto extends StatelessWidget {
  const new({required this.photo, required this.group, super.key, this.glyphSize = 64});

  final TaxonPhotoRow? photo;
  final LifeGroup group;
  final double glyphSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget blank({bool glyph = true}) => ColoredBox(
      color: colors.paper2,
      child: glyph ? Center(child: GroupIcon(group, size: glyphSize)) : null,
    );
    final photo = this.photo;
    final url = photo == null ? null : photo.urlLarge ?? photo.urlMedium ?? photo.urlSquare;
    return ExcludeSemantics(
      child: url == null
          ? blank()
          : RemotePhoto(
              url: url,
              fadeIn: Motion.long,
              // Plain while it loads, so the glyph doesn't flash up first.
              placeholder: blank(glyph: false),
              error: blank(),
            ),
    );
  }
}

/// Who took a photo, its licence and where it is from, on one line. Opens
/// the photo's page when it has one.
class PhotoCredit extends StatelessWidget {
  const new({required this.photo, super.key});

  final TaxonPhotoRow photo;

  @override
  Widget build(BuildContext context) {
    final credit = Credits.photo(attribution: photo.attribution, license: photo.license);
    final source = photo.sourceUrl;
    return Semantics(
      container: true,
      link: source != null,
      label: 'Photo credit: $credit',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: source == null ? null : () => unawaited(openLink(context, source)),
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Insets.touch),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                credit,
                style: context.textStyles.bodySmall?.copyWith(color: context.colors.muted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The paper tag pinned to a lifer's photo, like the label on a museum
/// specimen: "Lifer", and its number on your list when that is known.
class LiferLabel extends StatelessWidget {
  const new({required this.number, super.key});

  /// Its number on your list, by when you first saw it.
  final int? number;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textStyles;
    final number = this.number;
    return Semantics(
      label: number == null ? 'Lifer' : 'Lifer, number $number on your list',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.paper,
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: colors.rule2),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Insets.sm, 6, Insets.md, Insets.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Lifer',
                  style: text.labelSmall?.copyWith(
                    color: colors.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (number != null)
                  Text('No. $number', style: text.headlineSmall?.copyWith(height: 1.1)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
