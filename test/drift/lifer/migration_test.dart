import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/data/db/database.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

/// Upgrades from every earlier schema (snapshots in drift_schemas/, made with
/// `dart run drift_dev make-migrations`).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  // Every upgrade path must end in exactly the schema a fresh install gets.
  for (final (i, from) in GeneratedHelper.versions.indexed) {
    for (final to in GeneratedHelper.versions.skip(i + 1)) {
      test('upgrades from v$from to v$to', () async {
        final schema = await verifier.schemaAt(from);
        final db = LiferDatabase(schema.newConnection());
        await verifier.migrateAndValidate(db, to);
        await db.close();
      });
    }
  }

  test('v1 to v2 keeps your sightings and drops the unused local packs', () async {
    const taxon = v1.TaxaData(
      id: 'inat:12716',
      source: 'inat',
      sourceId: '12716',
      scientificName: 'Turdus merula',
      commonName: 'Eurasian Blackbird',
      rank: 'species',
      rankLevel: 10,
      isActive: 1,
      extinct: 0,
      fetchedAt: 1765000000000,
    );
    const sighting = v1.SightingsData(
      id: '019b0000-0000-7000-8000-000000000001',
      taxonId: 'inat:12716',
      recordedName: 'Turdus merula',
      observedAt: 1765000000000,
      observedOffsetMin: 0,
      datePrecision: 'minute',
      evidence: 'seen',
      isWild: 1,
      createdAt: 1765000000000,
      updatedAt: 1765000000000,
    );
    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: LiferDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insert(oldDb.taxa, taxon)
          ..insert(oldDb.sightings, sighting)
          ..insert(
            oldDb.localPacks,
            const v1.LocalPacksData(
              id: 'pack',
              name: 'Norwich',
              centerLat: 52.63,
              centerLng: 1.3,
              radiusKm: 10,
              speciesCount: 0,
              builtAt: 1765000000000,
            ),
          );
      },
      validateItems: (newDb) async {
        expect((await newDb.select(newDb.taxa).get()).single.scientificName, 'Turdus merula');
        expect((await newDb.select(newDb.sightings).get()).single.id, sighting.id);
        final tables = await newDb
            .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
            .map((row) => row.read<String>('name'))
            .get();
        expect(
          tables,
          containsAll(['checklists', 'checklist_species', 'sighting_places', 'place_months']),
        );
        expect(tables, isNot(contains('local_packs')));
        expect(tables, isNot(contains('local_pack_members')));
      },
    );
  });
}
