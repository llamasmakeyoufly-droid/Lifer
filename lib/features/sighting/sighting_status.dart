import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/domain/settings.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:material_ui/material_ui.dart';

/// Why a sighting adds no species to your list under [rules], or null when
/// it does. The add, edit and detail screens all explain it the same way.
String? notCountedReason({
  required TaxonRow? taxon,
  required bool isWild,
  required Evidence evidence,
  required CountingRules rules,
}) {
  if (taxon == null) {
    return 'Saved as unidentified. It joins your list once you choose a species.';
  }
  if (!isWild && !rules.countCaptive) {
    return "Captive and planted sightings don't count towards your list.";
  }
  if (evidence == Evidence.heard && !rules.countHeardOnly) {
    return "Heard-only sightings don't count, as set in Settings.";
  }
  if (taxon.rank == 'hybrid' && !rules.countHybrids) {
    return "Hybrids don't count as species, as set in Settings.";
  }
  if (!taxon.isSpeciesOrBelow) {
    return 'Identified to ${rankLabel(taxon.rank).toLowerCase()}. '
        'It adds a species once you choose one.';
  }
  return null;
}

/// "Seen", "Heard only", "Signs" or "Other".
String evidenceLabel(Evidence evidence) => switch (evidence) {
  Evidence.seen => 'Seen',
  Evidence.heard => 'Heard only',
  Evidence.sign => 'Signs',
  Evidence.other => 'Other',
};

/// A note under the species: amber for a lifer, plain for anything else.
class StatusNote extends StatelessWidget {
  const new(this.message, {required this.lifer, super.key});

  final String message;
  final bool lifer;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Insets.sm, vertical: Insets.xs),
      decoration: BoxDecoration(
        color: lifer ? colors.amberSoft : colors.ground,
        borderRadius: BorderRadius.circular(Radii.thumb),
      ),
      child: Text(
        message,
        style: (lifer ? text.titleSmall : text.bodySmall)?.copyWith(
          color: lifer ? colors.amber : colors.ink2,
        ),
      ),
    );
  }
}
