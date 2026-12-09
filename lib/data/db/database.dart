import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// The on-device database: the single source of truth for the UI.
@DriftDatabase(include: {'schema.drift'})
class LiferDatabase extends _$LiferDatabase {
  new(super.e);

  /// Opens (or creates) the database in the app's documents directory.
  factory open() => LiferDatabase(driftDatabase(name: 'lifer'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
