import 'package:lifer/app/format.dart';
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

/// How many times you have logged a species, and how many of those were
/// heard only, signs or captive: "2 sightings, 1 heard only".
String sightingsLine(List<SightingRow> sightings) {
  final n = sightings.length;
  String share(int k, String what) => switch (k) {
    _ when k == n && n == 1 => what,
    _ when k == n && n == 2 => 'both $what',
    _ when k == n => 'all $what',
    _ => '${Format.count(k)} $what',
  };
  final heard = sightings.where((s) => s.evidenceKind == Evidence.heard).length;
  final signs = sightings.where((s) => s.evidenceKind == Evidence.sign).length;
  final captive = sightings.where((s) => !s.isWild).length;
  return [
    if (n == 1) '1 sighting' else '${Format.count(n)} sightings',
    if (heard > 0) share(heard, 'heard only'),
    if (signs > 0) share(signs, 'signs only'),
    if (captive > 0) share(captive, 'captive'),
  ].join(', ');
}

/// "Seen", "Heard only", "Signs" or "Other".
String evidenceLabel(Evidence evidence) => switch (evidence) {
  Evidence.seen => 'Seen',
  Evidence.heard => 'Heard only',
  Evidence.sign => 'Signs',
  Evidence.other => 'Other',
};

/// A line under the species. A lifer is marked as new ground, in the yellow
/// the map gives open access land; a sighting that will not count gets a
/// muted mark and the reason.
class StatusNote extends StatelessWidget {
  const new(this.message, {required this.lifer, super.key});

  final String message;
  final bool lifer;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    if (lifer) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.access,
            borderRadius: BorderRadius.circular(Radii.box),
            border: Border.all(color: colors.accessEdge, width: 1.5),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.xs, vertical: Insets.xxs),
            child: Text(message, style: text.titleSmall?.copyWith(color: colors.ink)),
          ),
        ),
      );
    }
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
