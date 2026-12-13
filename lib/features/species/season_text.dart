import 'package:intl/intl.dart' show DateFormat;
import 'package:lifer/app/format.dart';
import 'package:lifer/domain/season.dart';

abstract final class SeasonText {
  /// Fewer records than this make a shaky season, and the sentence says so.
  static const fewRecords = 20;

  /// "Recorded from June to November, most often in September.", from the
  /// records in each month, January first. Null when there are none.
  static String? describe(List<int> counts) {
    final span = Season.span(counts);
    final peak = Season.peak(counts);
    if (span == null || peak == null) return null;
    final month = DateFormat('MMMM', Format.locale);
    String name(int m) => month.format(DateTime(2000, m));
    final when = switch (span) {
      (from: 1, to: 12) => 'Recorded all year, most often in ${name(peak)}.',
      (:final from, :final to) when from == to => 'Recorded only in ${name(from)}.',
      (:final from, :final to) =>
        'Recorded from ${name(from)} to ${name(to)}, most often in ${name(peak)}.',
    };
    final total = counts.fold(0, (sum, count) => sum + count);
    if (total >= fewRecords) return when;
    return '$when That is from only ${total == 1 ? 'one record' : '$total records'}.';
  }
}
