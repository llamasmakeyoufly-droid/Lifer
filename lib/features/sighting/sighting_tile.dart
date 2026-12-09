import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifer/app/format.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/taxon_widgets.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:material_ui/material_ui.dart';

/// One sighting as a line in the register: photo, names, "Lifer" for the
/// first of its species, then where and how; the date sits in a column on
/// the right. Opens the sighting, which links on to the species.
class SightingTile extends ConsumerWidget {
  const new({required this.item, required this.ordinal, super.key, this.onTap});

  final SightingWithTaxon item;

  /// Its number within its species (1 = lifer); null when it does not count.
  final int? ordinal;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sighting = item.sighting;
    final taxon = item.taxon;
    final text = context.textStyles;
    final colors = context.colors;
    final date = Format.shortDate(
      sighting.observedLocal,
      precision: sighting.precision,
      now: ref.watch(clockProvider)(),
    );
    final details = [
      ?sighting.placeLabel,
      if (sighting.evidenceKind == Evidence.heard) 'heard',
      if (!sighting.isWild) 'captive',
      if (ordinal != null && ordinal! > 1) '${Format.ordinal(ordinal!)} sighting',
    ];

    return PressableSurface(
      onTap: onTap ?? () => context.push(Routes.sighting(sighting.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Insets.screen, vertical: Insets.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TaxonThumb(photo: item.photo, group: taxon?.group ?? LifeGroup.other, size: 48),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (taxon == null)
                    Wrap(
                      spacing: Insets.xs,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          sighting.recordedName,
                          style: text.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Tag('To identify'),
                      ],
                    )
                  else
                    TaxonNameText(
                      taxon: taxon,
                      showRank: !taxon.isSpeciesOrBelow,
                      trailing: ordinal == 1 ? const Tag('Lifer', good: true) : null,
                    ),
                  if (details.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      capitaliseFirst(details.join(', ')),
                      style: text.bodyMedium?.copyWith(color: colors.muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: Insets.sm),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(date, style: text.labelMedium?.copyWith(color: colors.muted)),
            ),
          ],
        ),
      ),
    );
  }
}
