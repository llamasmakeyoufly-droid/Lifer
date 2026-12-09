import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';

import '../helpers/fakes.dart';
import '../helpers/tree.dart';

void main() {
  late LiferDatabase db;

  setUp(() => db = memoryDatabase());
  tearDown(() => db.close());

  test('the repository keeps what you recorded unless you change the taxon', () async {
    await seedTaxa(db, {blackbirdLineage: 'Eurasian Blackbird', songThrushLineage: 'Song Thrush'});
    final sightings = seedSightings(db);
    await sightings.add(
      SightingDraft(
        taxonId: 'inat:${blackbird.$1}',
        recordedName: 'Merula merula',
        recordedCommonName: 'Blackbird',
        observedAt: DateTime(2026, 6),
      ),
    );
    Future<SightingRow> row() => sightings.sighting('s1').then((s) => s!);

    // Same taxon, under its current name: the recorded name stays.
    await sightings.update(
      's1',
      SightingDraft(
        taxonId: 'inat:${blackbird.$1}',
        recordedName: 'Turdus merula',
        observedAt: DateTime(2026, 6),
        notes: 'By the pond',
      ),
    );
    expect((await row()).recordedName, 'Merula merula');
    expect((await row()).recordedCommonName, 'Blackbird');
    expect((await row()).notes, 'By the pond');

    // A different taxon is a new identification.
    await sightings.update(
      's1',
      SightingDraft(
        taxonId: 'inat:${songThrush.$1}',
        recordedName: 'Turdus philomelos',
        recordedRank: 'species',
        observedAt: DateTime(2026, 6),
      ),
    );
    expect((await row()).recordedName, 'Turdus philomelos');
    expect((await row()).recordedTaxonRef, 'inat:${songThrush.$1}');

    // Unidentified, the name is all there is, so changing it counts.
    await sightings.reidentify('s1', taxonId: null, recordedName: 'thrush sp.');
    await sightings.update(
      's1',
      SightingDraft(recordedName: 'large thrush sp.', observedAt: DateTime(2026, 6)),
    );
    expect((await row()).taxonId, isNull);
    expect((await row()).recordedName, 'large thrush sp.');
    expect((await row()).recordedTaxonRef, isNull);

    // Deleting is soft and can be undone.
    await sightings.delete('s1');
    expect((await row()).deletedAt, isNotNull);
    await sightings.restore('s1');
    expect((await row()).deletedAt, isNull);
  });
}
