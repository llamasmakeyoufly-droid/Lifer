import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/life_list_repository.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/features/tree/your_tree.dart';
import 'package:lifer/features/tree/your_tree_view.dart';

TaxonRow _taxon(int id, String name, String rank, {String? common, String? group}) => TaxonRow(
  id: 'inat:$id',
  source: 'inat',
  sourceId: '$id',
  scientificName: name,
  commonName: common,
  rank: rank,
  rankLevel: 0,
  iconicGroup: group,
  isActive: true,
  extinct: false,
  fetchedAt: 0,
);

LifeListEntry _entry(TaxonRow species, {DateTime? firstSeen}) => LifeListEntry(
  species: species,
  photo: null,
  firstSeen: firstSeen ?? DateTime(2026),
  lastSeen: DateTime(2026, 12),
  sightingCount: 1,
);

final TaxonRow _animalia = _taxon(1, 'Animalia', 'kingdom', common: 'Animals');
final TaxonRow _aves = _taxon(3, 'Aves', 'class', common: 'Birds');
final TaxonRow _passeriformes = _taxon(7251, 'Passeriformes', 'order', common: 'Perching Birds');
final TaxonRow _turdidae = _taxon(15977, 'Turdidae', 'family', common: 'Thrushes');
final TaxonRow _muscicapidae = _taxon(
  12880,
  'Muscicapidae',
  'family',
  common: 'Old World Flycatchers',
);
final TaxonRow _plantae = _taxon(47126, 'Plantae', 'kingdom', common: 'Plants');
final TaxonRow _magnoliopsida = _taxon(47124, 'Magnoliopsida', 'class', common: 'Dicots');
final TaxonRow _lamiales = _taxon(48623, 'Lamiales', 'order');
final TaxonRow _lamiaceae = _taxon(53538, 'Lamiaceae', 'family', common: 'Mint Family');

final TaxonRow _blackbird = _taxon(
  12716,
  'Turdus merula',
  'species',
  common: 'Eurasian Blackbird',
  group: 'Aves',
);
final TaxonRow _songThrush = _taxon(
  12748,
  'Turdus philomelos',
  'species',
  common: 'Song Thrush',
  group: 'Aves',
);
final TaxonRow _robin = _taxon(
  13094,
  'Erithacus rubecula',
  'species',
  common: 'European Robin',
  group: 'Aves',
);
final TaxonRow _waterMint = _taxon(
  53327,
  'Mentha aquatica',
  'species',
  common: 'Water Mint',
  group: 'Plantae',
);
final TaxonRow _wren = _taxon(
  145363,
  'Troglodytes troglodytes',
  'species',
  common: 'Wren',
  group: 'Aves',
);

YourTree _tree() => YourTree.build(
  [
    for (final species in [_waterMint, _songThrush, _robin, _blackbird, _wren]) _entry(species),
  ],
  {
    _blackbird.id: [_animalia, _aves, _passeriformes, _turdidae],
    _songThrush.id: [_animalia, _aves, _passeriformes, _turdidae],
    _robin.id: [_animalia, _aves, _passeriformes, _muscicapidae],
    _waterMint.id: [_plantae, _magnoliopsida, _lamiales, _lamiaceae],
    // The wren's classification hasn't downloaded.
  },
);

/// Each line as text: groups by their names, species by theirs, indented
/// by depth.
List<String> _drawn(List<TreeLine> lines) => [
  for (final line in lines)
    '${'  ' * line.depth}${switch (line) {
      GroupLine(isRoot: true) => 'Life',
      final GroupLine group => group.chain.map((t) => t.scientificName).join(' › '),
      final SpeciesLine species => species.entry.species.displayName,
    }}',
];

void main() {
  test('branches from Life to each species, most species first', () {
    final tree = _tree();
    expect(tree.root.count, 4);
    expect(_drawn(tree.lines()), [
      'Life',
      // Nothing else branches off between Animalia and the perching birds.
      '  Animalia › Aves › Passeriformes',
      '    Turdidae',
      '      Eurasian Blackbird',
      '      Song Thrush',
      '    Muscicapidae',
      '      European Robin',
      '  Plantae › Magnoliopsida › Lamiales › Lamiaceae',
      '    Water Mint',
    ]);
  });

  test('species without a classification wait outside the tree', () {
    expect([for (final entry in _tree().unplaced) entry.species.displayName], ['Wren']);
  });

  test('each line knows which branches pass by it', () {
    final lines = _tree().lines();
    // The blackbird: Animals carries on to Plants, and Thrushes to Flycatchers.
    expect(lines[3].trail, [true, true]);
    expect(lines[3].last, isFalse);
    // The robin: Animals carries on; Flycatchers is the last of the perching birds.
    expect(lines[6].trail, [true, false]);
    expect(lines[6].last, isTrue);
    // Water mint: the last of everything.
    expect(lines[8].trail, [false]);
  });

  test("your latest lifer's new ground is the groups it was your first of", () {
    final tree = YourTree.build(
      [
        _entry(_blackbird, firstSeen: DateTime(2026, 1, 10)),
        _entry(_songThrush, firstSeen: DateTime(2026, 2)),
        _entry(_robin, firstSeen: DateTime(2026, 4)),
        _entry(_waterMint, firstSeen: DateTime(2026, 3)),
      ],
      {
        _blackbird.id: [_animalia, _aves, _passeriformes, _turdidae],
        _songThrush.id: [_animalia, _aves, _passeriformes, _turdidae],
        _robin.id: [_animalia, _aves, _passeriformes, _muscicapidae],
        _waterMint.id: [_plantae, _magnoliopsida, _lamiales, _lamiaceae],
      },
    );
    expect(tree.latest?.species, _robin);
    final drawn = _drawn(tree.lines());
    final fresh = [
      for (final (i, line) in tree.lines().indexed)
        if (line.isNew) drawn[i].trim(),
    ];
    // The robin was your first flycatcher, but not your first perching bird.
    expect(fresh, ['Muscicapidae', 'European Robin']);
  });

  test('a first species breaks new ground all the way from Life', () {
    final tree = YourTree.build(
      [_entry(_waterMint)],
      {
        _waterMint.id: [_plantae, _magnoliopsida, _lamiales, _lamiaceae],
      },
    );
    expect([for (final line in tree.lines()) line.isNew], [false, true, true]);
  });

  test('a folded group hides what is beneath it', () {
    final lines = _tree().lines(collapsed: {_turdidae.id});
    expect(_drawn(lines), [
      'Life',
      '  Animalia › Aves › Passeriformes',
      '    Turdidae',
      '    Muscicapidae',
      '      European Robin',
      '  Plantae › Magnoliopsida › Lamiales › Lamiaceae',
      '    Water Mint',
    ]);
    final thrushes = lines[2] as GroupLine;
    expect(thrushes.open, isFalse);
    expect(thrushes.collapsible, isTrue);
    expect((lines[0] as GroupLine).collapsible, isFalse);
  });

  test('a species missing a level hangs from the one above', () {
    final tree = YourTree.build(
      [_entry(_blackbird), _entry(_robin)],
      {
        _blackbird.id: [_animalia, _aves, _passeriformes, _turdidae],
        _robin.id: [_animalia, _aves],
      },
    );
    expect(_drawn(tree.lines()), [
      'Life',
      '  Animalia › Aves',
      '    Passeriformes › Turdidae',
      '      Eurasian Blackbird',
      '    European Robin',
    ]);
  });

  test('the intro counts the groups at each level', () {
    expect(
      yourTreeIntro(_tree()),
      'Your 5 species, and how they branch: 2 kingdoms, 2 classes, 2 orders and 3 families.',
    );
    expect(yourTreeIntro(null), "The species you've seen, and how they're related.");
    expect(
      yourTreeIntro(YourTree.build([_entry(_wren)], const {})),
      "Your 1 species, and how they're related.",
    );
  });
}
