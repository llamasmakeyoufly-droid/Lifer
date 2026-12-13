import 'package:lifer/app/format.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/checklist_repository.dart';
import 'package:lifer/data/sources/inaturalist/inat_models.dart';
import 'package:lifer/domain/checklist_groups.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/domain/taxonomy.dart';

/// Words and marks shared by the checklist screens.
abstract final class ChecklistText {
  /// The everyday group a checklist covers, for its glyph and colour.
  static LifeGroup lifeGroup(ChecklistRow checklist) {
    final taxonId = TaxonIds.inatIdOf(checklist.groupTaxonId);
    final withoutId = switch (checklist.withoutTaxonId) {
      final id? => TaxonIds.inatIdOf(id),
      null => null,
    };
    final group = taxonId == null
        ? null
        : ChecklistGroups.forTaxon(taxonId, withoutTaxonId: withoutId);
    return group?.lifeGroup ?? LifeGroup.other;
  }

  /// "Downloading species, 120 of 343".
  static String progress(ChecklistProgress? progress) {
    final done = progress?.done ?? 0;
    final total = progress?.total ?? 0;
    final counted = total > 0 ? ', ${Format.count(done)} of ${Format.count(total)}' : '';
    return switch (progress?.stage) {
      null || ChecklistStage.species => 'Downloading species$counted',
      ChecklistStage.details => 'Checking what is introduced and in season',
      ChecklistStage.saving => 'Saving the list',
      ChecklistStage.photos => 'Finding photos$counted',
    };
  }

  /// "12 of 35 seen here".
  static String seenHere(int seen, int total) =>
      '${Format.count(seen)} of ${Format.count(total)} seen here';

  /// What kind of place it is: "County", "Country"… or a place drawn by the
  /// iNaturalist community, such as a nature reserve or vice-county.
  static String placeKind(INatPlace place) => switch (place.adminLevel) {
    null => 'Community place',
    -10 => 'Continent',
    0 => 'Country',
    10 => 'Region',
    20 => 'County',
    30 => 'Town',
    100 => 'Park',
    _ => 'Place',
  };
}
