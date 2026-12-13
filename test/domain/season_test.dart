import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifer/domain/season.dart';
import 'package:lifer/features/species/season_text.dart';

/// Common Darter in Norfolk (test/fixtures/inat/histogram_55625_30379.json).
const _darter = [0, 0, 0, 0, 0, 25, 112, 263, 272, 159, 25, 0];

/// Blackbird in the United Kingdom (histogram_12716_6857.json).
const _blackbird = [2505, 2235, 3020, 7011, 5275, 4052, 2567, 1135, 807, 888, 1622, 1795];

/// A winter visitor, with a stray in May.
const _fieldfare = [300, 280, 150, 40, 2, 0, 0, 0, 0, 60, 250, 320];

void main() {
  setUpAll(initializeDateFormatting);

  group('Season', () {
    test('runs between the quiet months', () {
      expect(Season.span(_darter), (from: 6, to: 11));
      expect(Season.peak(_darter), 9);
    });

    test('can run over the new year, and leaves out a stray', () {
      expect(Season.span(_fieldfare), (from: 10, to: 4));
      expect(Season.peak(_fieldfare), 12);
    });

    test('lasts all year when no month is quiet', () {
      expect(Season.span(_blackbird), (from: 1, to: 12));
      expect(Season.peak(_blackbird), 4);
    });

    test('has no span or peak without records', () {
      expect(Season.span(List.filled(12, 0)), isNull);
      expect(Season.peak(List.filled(12, 0)), isNull);
    });

    test('peaks in the earliest of tied months', () {
      expect(Season.peak(const [0, 5, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0]), 2);
    });
  });

  group('SeasonText', () {
    test('says when a species is recorded, and when most often', () {
      expect(
        SeasonText.describe(_darter),
        'Recorded from June to November, most often in September.',
      );
      expect(
        SeasonText.describe(_fieldfare),
        'Recorded from October to April, most often in December.',
      );
      expect(SeasonText.describe(_blackbird), 'Recorded all year, most often in April.');
      expect(
        SeasonText.describe(const [0, 0, 0, 0, 0, 0, 0, 30, 0, 0, 0, 0]),
        'Recorded only in August.',
      );
    });

    test('warns when there are too few records to go on', () {
      expect(
        SeasonText.describe(const [0, 0, 0, 0, 0, 0, 3, 4, 0, 0, 0, 0]),
        'Recorded from July to August, most often in August. That is from only 7 records.',
      );
      expect(SeasonText.describe(List.filled(12, 0)), isNull);
    });
  });
}
