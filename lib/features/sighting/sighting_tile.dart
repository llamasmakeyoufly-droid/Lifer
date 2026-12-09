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

/// One sighting in a list: photo, names, a LIFER badge for the first of its
/// species, then when, where and how many times you have seen it.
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
    final meta = [
      Format.shortDate(
        sighting.observedLocal,
        precision: sighting.precision,
        now: ref.watch(clockProvider)(),
      ),
      ?sighting.placeLabel,
      if (sighting.evidenceKind == Evidence.heard) 'Heard',
      if (!sighting.isWild) 'Captive',
      if (ordinal != null && ordinal! > 1) '${Format.ordinal(ordinal!)} sighting',
    ].join(' · ');

    return PressableSurface(
      onTap:
          onTap ??
          () => context.push(taxon == null ? Routes.sighting(sighting.id) : Routes.taxon(taxon.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Insets.sm, vertical: Insets.xs),
        child: Row(
          children: [
            TaxonThumb(photo: item.photo, group: taxon?.group ?? LifeGroup.other),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (taxon == null)
                    Wrap(
                      spacing: 6,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          sighting.recordedName,
                          style: text.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const LiferBadge('TO IDENTIFY'),
                      ],
                    )
                  else
                    TaxonNameText(
                      taxon: taxon,
                      showRank: !taxon.isSpeciesOrBelow,
                      trailing: ordinal == 1 ? const LiferBadge('LIFER') : null,
                    ),
                  Text(
                    meta,
                    style: text.labelSmall?.copyWith(color: colors.ink3),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: colors.ink3),
          ],
        ),
      ),
    );
  }
}
