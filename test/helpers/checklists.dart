import 'package:lifer/core/location.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/checklist_repository.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/data/repositories/taxon_repository.dart';
import 'package:lifer/data/sources/inaturalist/inat_models.dart';
import 'package:lifer/domain/checklist_groups.dart';

import 'fakes.dart';

/// Norfolk, as iNaturalist describes it in the fixtures.
const norfolk = INatPlace(
  id: 30379,
  name: 'Norfolk',
  displayName: 'Norfolk, England, GB',
  ancestorPlaceIds: [97391, 6857, 6858, 30379],
  adminLevel: 20,
);

/// The middle of Norwich, where the places around you were recorded.
const Fix norwich = (latitude: 52.6309, longitude: 1.2974, accuracy: 12);

/// The ID [seedDragonflies] gives its checklist.
const dragonfliesId = 'dragonflies';

/// Species of Norfolk dragonflies in the fixtures.
const commonDarter = 'inat:55625';
const azureDamselfly = 'inat:51678';

/// Downloads the dragonflies and damselflies of Norfolk from the fixtures
/// into [db], as at noon on 9 December 2026, the app tests' time, and ticks
/// off [ticked]. Returns the checklist's ID, [dragonfliesId].
Future<String> seedDragonflies(LiferDatabase db, {List<String> ticked = const []}) async {
  final clock = FakeClock(DateTime(2026, 12, 9, 12));
  final clients = fixtureClients(clock: clock);
  final taxa = TaxonRepository(db, clients.inat, clients.gbif, now: clock.call);
  final checklists = ChecklistRepository(
    db,
    clients.inat,
    taxa,
    SightingRepository(db, now: clock.call),
    now: clock.call,
    newId: () => dragonfliesId,
  );
  final id = await checklists.create(
    place: norfolk,
    group: ChecklistGroups.dragonflies,
    names: ukNames,
  );
  final checklist = (await checklists.checklist(id))!;
  for (final species in ticked) {
    await checklists.tick(checklist, species);
  }
  return id;
}

/// A phone that is always in [fix], or has location turned off when it is
/// null.
class FakeLocator implements Locator {
  new([this.fix = norwich]);

  Fix? fix;

  @override
  Future<Fix> current() async =>
      fix ?? (throw const LocationUnavailable('Location services are turned off.'));
}
