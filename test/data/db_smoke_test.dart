import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/data/db/database.dart';

void main() {
  test('opens, writes and searches names with FTS5', () async {
    final db = LiferDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db
        .into(db.taxa)
        .insert(
          TaxaCompanion.insert(
            id: 'inat:12716',
            source: 'inat',
            sourceId: '12716',
            scientificName: 'Turdus merula',
            rank: 'species',
            rankLevel: 10,
            fetchedAt: 0,
          ),
        );
    await db
        .into(db.taxonNames)
        .insert(
          TaxonNamesCompanion.insert(
            taxonId: 'inat:12716',
            name: 'Eurasian Blackbird',
            kind: 'common',
            source: 'inat',
            locale: const Value('en'),
          ),
        );
    final hits = await db.searchNames(query: '"blackb"*', max: 10).get();
    expect(hits.single.taxonId, 'inat:12716');
    final version = await db.customSelect('select sqlite_version() as v').getSingle();
    // Reports the bundled SQLite version in the test log.
    // ignore: avoid_print
    print('SQLite ${version.read<String>('v')}');
  });
}
