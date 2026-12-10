import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/domain/taxonomy.dart';

TaxonRow _taxon(int id, String rank) => TaxonRow(
  id: 'inat:$id',
  source: 'inat',
  sourceId: '$id',
  scientificName: '$rank $id',
  rank: rank,
  rankLevel: 0,
  isActive: true,
  extinct: false,
  fetchedAt: 0,
);

void main() {
  final kingdom = _taxon(1, 'kingdom');
  final family = _taxon(2, 'family');
  final genus = _taxon(3, 'genus');
  final species = _taxon(4, 'species');

  test('a rank never shows fewer species than a rank beneath it', () {
    // The family's cached classification lags: it has not heard of a
    // species the genus holds.
    final seen = {'inat:1': 5, 'inat:2': 1, 'inat:3': 2, 'inat:4': 1};
    expect(seenAlong([kingdom, family, genus, species], seen), [5, 2, 2, 1]);
  });

  test('ranks with nothing seen beneath them stay at none', () {
    expect(seenAlong([kingdom, family, genus], const {'inat:1': 3}), [3, 0, 0]);
  });
}
