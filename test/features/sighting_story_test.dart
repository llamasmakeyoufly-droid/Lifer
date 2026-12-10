import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:lifer/features/sighting/sighting_story.dart';

/// Noon on Wednesday 9 December 2026, the test clock's time.
final _now = DateTime(2026, 12, 9, 12);

String _story(
  DateTime at, {
  LifeGroup group = LifeGroup.birds,
  DatePrecision precision = DatePrecision.minute,
  Evidence evidence = Evidence.seen,
  bool wild = true,
  int? count,
  String? place,
}) {
  final sighting = SightingRow(
    id: 's1',
    recordedName: 'Turdus merula',
    observedAt: DateTime.utc(at.year, at.month, at.day, at.hour, at.minute).millisecondsSinceEpoch,
    observedOffsetMin: 0,
    datePrecision: precision.name,
    evidence: evidence.name,
    isWild: wild,
    individualCount: count,
    placeLabel: place,
    createdAt: 0,
    updatedAt: 0,
  );
  return sightingStory(sighting, group: group, now: _now);
}

void main() {
  setUpAll(initializeDateFormatting);

  test('says how many, how, where and when', () {
    expect(
      _story(DateTime(2026, 12, 9, 8, 15), count: 2, evidence: Evidence.heard, place: 'Garden'),
      'Two birds heard at Garden this morning.',
    );
    expect(_story(DateTime(2026, 12, 9, 8), count: 12), '12 birds seen this morning.');
    expect(_story(DateTime(2026, 12, 9, 8), count: 1400), '1,400 birds seen this morning.');
    expect(
      _story(DateTime(2026, 12, 9, 8), count: 4, evidence: Evidence.other),
      'Four birds recorded this morning.',
    );
  });

  test('one, the form’s starting count, goes unsaid', () {
    expect(
      _story(DateTime(2026, 12, 9, 8), count: 1, place: 'Garden'),
      'Seen at Garden this morning.',
    );
    expect(_story(DateTime(2026, 12, 9, 8)), 'Seen this morning.');
    expect(_story(DateTime(2026, 12, 9, 8), evidence: Evidence.heard), 'Heard this morning.');
  });

  test('says when something was captive or cultivated', () {
    expect(_story(DateTime(2026, 12, 9, 8), wild: false), 'Seen in captivity this morning.');
    expect(
      _story(DateTime(2026, 12, 8, 15), group: LifeGroup.plants, wild: false, count: 3),
      'Three cultivated plants seen yesterday afternoon.',
    );
    expect(
      _story(DateTime(2026, 12, 8, 15), group: LifeGroup.fungi, wild: false),
      'Seen in cultivation yesterday afternoon.',
    );
    expect(
      _story(DateTime(2026, 12, 8, 15), group: LifeGroup.chromista, wild: false, count: 2),
      'Two seen in captivity or cultivation yesterday afternoon.',
    );
  });

  test('signs are found', () {
    expect(
      _story(
        DateTime(2026, 12, 5, 19),
        group: LifeGroup.mammals,
        evidence: Evidence.sign,
        count: 2,
        place: 'Wood',
      ),
      'Signs of two mammals found at Wood on Saturday evening, 5 December.',
    );
    expect(
      _story(DateTime(2026, 12, 8, 4, 30), evidence: Evidence.sign),
      'Signs found early yesterday morning.',
    );
  });

  test('a group without an everyday word just gets the number', () {
    expect(
      _story(DateTime(2026, 12, 9, 22), group: LifeGroup.protozoa, count: 4),
      'Four seen tonight.',
    );
  });

  test('times read from today back', () {
    expect(_story(DateTime(2026, 12, 9, 4)), 'Seen early this morning.');
    expect(_story(DateTime(2026, 12, 9, 18)), 'Seen this evening.');
    expect(_story(DateTime(2026, 12, 8, 23)), 'Seen last night.');
    expect(_story(DateTime(2026, 12, 8, 9)), 'Seen yesterday morning.');
    expect(_story(DateTime(2026, 12, 1, 2)), 'Seen early on Tuesday morning, 1 December.');
    expect(_story(DateTime(2025, 6, 1, 9, 30)), 'Seen on Sunday morning, 1 June 2025.');
  });

  test('a date is as precise as it was recorded', () {
    expect(_story(DateTime(2026, 12, 9), precision: DatePrecision.day), 'Seen today.');
    expect(_story(DateTime(2026, 12, 8), precision: DatePrecision.day), 'Seen yesterday.');
    expect(_story(DateTime(2026, 12), precision: DatePrecision.day), 'Seen on Tuesday 1 December.');
    expect(_story(DateTime(2026, 3), precision: DatePrecision.month), 'Seen in March.');
    expect(_story(DateTime(2025, 3), precision: DatePrecision.month), 'Seen in March 2025.');
    expect(_story(DateTime(2026), precision: DatePrecision.year), 'Seen this year.');
    expect(_story(DateTime(2024), precision: DatePrecision.year), 'Seen in 2024.');
  });
}
