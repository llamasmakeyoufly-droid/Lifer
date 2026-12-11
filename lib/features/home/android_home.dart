import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:lifer/app/format.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/group_icon.dart';
import 'package:lifer/app/widgets/photos.dart';
import 'package:lifer/app/widgets/remote_photo.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/domain/milestones.dart';
import 'package:material_ui/material_ui.dart';

/// The date shares the title line when space permits. Search stays at the
/// trailing edge even with large text or a long date.
class AndroidHomeHeader extends StatelessWidget {
  const new({required this.now, super.key});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textStyles;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        Insets.screen,
        Insets.xs,
        Insets.xxs,
        Insets.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: Insets.md,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomPaint(size: const Size(32, 32), painter: _Swift(colors.link)),
                    const SizedBox(width: Insets.xxs),
                    Flexible(
                      child: Semantics(
                        header: true,
                        child: Text(
                          'Lifer',
                          style: text.wordmark.copyWith(
                            color: colors.link,
                            fontSize: 29,
                            letterSpacing: -0.9,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  DateFormat('EEEE d MMMM', Format.locale).format(now),
                  style: text.bodyMedium?.copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search species',
            onPressed: () => unawaited(context.push(Routes.search)),
          ),
        ],
      ),
    );
  }
}

/// A small silhouette in the same ink as the wordmark.
class _Swift extends CustomPainter {
  const new(this.ink);
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final bird = Path()
      ..moveTo(31, 7)
      ..quadraticBezierTo(27, 5, 23, 9)
      ..cubicTo(17, 9, 13, 3, 1, 4)
      ..quadraticBezierTo(10, 7, 16, 15)
      ..lineTo(3, 23)
      ..lineTo(14, 20)
      ..lineTo(9, 27)
      ..lineTo(21, 18)
      ..quadraticBezierTo(24, 22, 24, 31)
      ..quadraticBezierTo(29, 23, 26, 13)
      ..quadraticBezierTo(27, 9, 31, 7)
      ..close();
    canvas.drawPath(bird, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_Swift oldDelegate) => ink != oldDelegate.ink;
}

/// Decorative artwork, bundled only for Android. It never represents
/// photographic evidence, a location or a species identification.
class Riverbank extends StatelessWidget {
  const new({super.key});

  static const asset = 'assets/illustrations/riverbank.webp';

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      color: Theme.of(context).brightness == Brightness.dark ? const Color(0x420E211C) : null,
      colorBlendMode: BlendMode.srcATop,
    );
  }
}

/// The credit belongs to the downloaded image only. Both the artwork and
/// the photo open the sighting, including while a download is pending.
class AndroidSightingMedia extends StatelessWidget {
  const new({required this.photo, required this.name, required this.onTap, super.key});

  final TaxonPhotoRow? photo;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final photo = this.photo;
    Widget media(Widget image, {TaxonPhotoRow? credit}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PressableSurface(
            radius: Radii.sheet,
            label: credit == null ? 'Open latest sighting, $name' : 'Photo of $name',
            onTap: onTap,
            child: AspectRatio(aspectRatio: 16 / 9, child: image),
          ),
          if (credit != null) PhotoCredit(photo: credit, linked: false),
          SizedBox(height: credit == null ? Insets.md : Insets.xxs),
        ],
      );
    }

    final art = media(const Riverbank());
    if (photo == null) return art;
    final url = photo.urlLarge ?? photo.urlMedium ?? photo.urlSquare;
    if (url == null || url.isEmpty) return art;
    return RemotePhoto(
      key: ValueKey(url),
      url: url,
      fadeIn: Motion.long,
      placeholder: art,
      imageBuilder: (context, provider) => media(
        Image(image: provider, fit: BoxFit.cover, excludeFromSemantics: true),
        credit: photo,
      ),
    );
  }
}

/// A first visit offers both ways into Lifer without inventing records.
class AndroidWelcome extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textStyles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ClipRRect(
          borderRadius: BorderRadius.all(Radius.circular(Radii.sheet)),
          child: AspectRatio(aspectRatio: 1.45, child: Riverbank()),
        ),
        const SizedBox(height: Insets.xl),
        Semantics(header: true, child: Text('Start your list', style: text.headlineLarge)),
        const SizedBox(height: Insets.xs),
        Text(
          'You can save a sighting offline and give it a name later. Each new species grows your tree.',
          style: text.bodyLarge?.copyWith(color: colors.ink2),
        ),
        const SizedBox(height: Insets.md),
        Text(
          'Your first milestone is ${Format.count(Milestones.next(0))} species.',
          style: text.bodyMedium?.copyWith(color: colors.muted),
        ),
        const SizedBox(height: Insets.lg),
        PressableSurface(
          radius: Radii.sheet,
          color: colors.linkSoft,
          onTap: () => unawaited(context.push(Routes.add)),
          child: Padding(
            padding: const EdgeInsets.all(Insets.md),
            child: Row(
              children: [
                Icon(Icons.search, color: colors.link),
                const SizedBox(width: Insets.sm),
                Expanded(child: Text('What did you see?', style: text.titleMedium)),
                Icon(Icons.arrow_forward, size: 20, color: colors.link),
              ],
            ),
          ),
        ),
        const SizedBox(height: Insets.xl),
        const Divider(),
        const SizedBox(height: Insets.lg),
        Semantics(header: true, child: Text('Explore the tree', style: text.titleLarge)),
        const SizedBox(height: Insets.sm),
        Wrap(
          alignment: WrapAlignment.spaceAround,
          spacing: Insets.xs,
          runSpacing: Insets.xs,
          children: [
            for (final group in const [
              LifeGroup.birds,
              LifeGroup.plants,
              LifeGroup.fungi,
              LifeGroup.insects,
            ])
              TextButton(
                style: TextButton.styleFrom(padding: const EdgeInsets.all(Insets.xxs)),
                onPressed: () => context.go(Routes.treeAt(group.taxonId)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.groupFill(group),
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(Insets.sm),
                        child: GroupIcon(group, size: 28),
                      ),
                    ),
                    const SizedBox(height: Insets.xs),
                    Text(group.label, style: text.labelMedium),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// A visual key to the named shortcuts below. Each group occupies the
/// proportion of counted species it represents, including offscreen groups.
class GroupBreakdown extends StatelessWidget {
  const new({required this.groups, super.key});

  final List<({LifeGroup group, int count})> groups;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: Insets.xs, bottom: Insets.xxs),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Row(
          spacing: 2,
          children: [
            for (final (:group, :count) in groups)
              Expanded(
                flex: count,
                child: ColoredBox(
                  color: context.colors.groupLine(group).withValues(alpha: 0.8),
                  child: const SizedBox(height: 7),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
