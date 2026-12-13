import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:lifer/data/db/database.steps.dart';

part 'database.g.dart';

/// The on-device database: the single source of truth for the UI.
@DriftDatabase(include: {'schema.drift'})
class LiferDatabase extends _$LiferDatabase {
  new(super.e);

  /// Opens (or creates) the database in the app's documents directory.
  factory open() => LiferDatabase(driftDatabase(name: 'lifer'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // Each step works against the schema as it was at that version
    // (database.steps.dart, from `dart run drift_dev make-migrations`).
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        // Version 2 replaces the never-used local packs with checklists.
        await m.deleteTable('local_pack_members');
        await m.deleteTable('local_packs');
        await m.createTable(schema.checklists);
        await m.createTable(schema.checklistSpecies);
        await m.createIndex(schema.checklistSpeciesTaxon);
        await m.createTable(schema.sightingPlaces);
        await m.createTable(schema.placeMonths);
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
