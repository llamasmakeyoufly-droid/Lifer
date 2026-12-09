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

/// A line under the species. A lifer is said in green and nothing else; a
/// sighting that will not count gets a muted mark and the reason.
class StatusNote extends StatelessWidget {
  const new(this.message, {required this.lifer, super.key});

  final String message;
  final bool lifer;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    if (lifer) return Text(message, style: text.titleSmall?.copyWith(color: colors.accent));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(Icons.info_outline, size: 18, color: colors.muted),
        ),
        const SizedBox(width: Insets.xs),
        Expanded(
          child: Text(message, style: text.bodyMedium?.copyWith(color: colors.ink2)),
        ),
      ],
    );
  }
}
