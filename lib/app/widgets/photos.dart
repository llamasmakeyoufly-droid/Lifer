import 'dart:async';

import 'package:lifer/app/format.dart';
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
      color: colors.sheet2,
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

/// Who took a photo, its licence and where it is from, in full: it wraps
/// rather than cut the credit short. Opens the photo's page when it has one.
class PhotoCredit extends StatelessWidget {
  const new({required this.photo, super.key, this.linked = true});

  final TaxonPhotoRow photo;

  /// Opens the photo's page, at a full touch height. Off under a photo that
  /// is itself a link, where the credit is a plain caption.
  final bool linked;

  @override
  Widget build(BuildContext context) {
    final credit = Credits.photo(attribution: photo.attribution, license: photo.license);
    final source = linked ? photo.sourceUrl : null;
    final caption = Text(
      credit,
      style: context.textStyles.bodySmall?.copyWith(color: context.colors.muted),
    );
    if (source == null) {
      return Semantics(
        container: true,
        label: 'Photo credit: $credit',
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(top: Insets.xxs, bottom: Insets.xs),
            child: caption,
          ),
        ),
      );
    }
    return Semantics(
      container: true,
      link: true,
      label: 'Photo credit: $credit',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => unawaited(openLink(context, source)),
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Insets.touch),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Insets.xxs),
                child: caption,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The label on a lifer's photo, washed in access-land yellow like ground
/// opened to you for the first time: its number on your list, or "Lifer"
/// while that is still being worked out.
class LiferLabel extends StatelessWidget {
  const new({required this.number, super.key});

  /// Its number on your list, by when you first saw it.
  final int? number;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final number = this.number;
    return Semantics(
      label: number == null ? 'Lifer' : 'Lifer, number $number on your list',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.access,
            borderRadius: BorderRadius.circular(Radii.box),
            border: Border.all(color: colors.accessEdge, width: 1.5),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.xs, vertical: Insets.xxs),
            child: Text(
              number == null ? 'Lifer' : 'No. ${Format.count(number)} on your list',
              style: context.textStyles.labelMedium?.copyWith(
                color: colors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
