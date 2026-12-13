import 'package:intl/intl.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/domain/place_names.dart';

/// Dates and numbers as people in the UK write them (en-GB by default).
abstract final class Format {
  static const locale = 'en_GB';

  /// "Today", "Yesterday", "6 Dec", "6 Dec 2024", "May 2024" or "2024".
  static String shortDate(
    DateTime local, {
    DatePrecision precision = DatePrecision.day,
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    switch (precision) {
      case DatePrecision.year:
        return '${local.year}';
      case DatePrecision.month:
        return DateFormat('MMM y', locale).format(local);
      case DatePrecision.day || DatePrecision.minute:
        final days = _dayNumber(today) - _dayNumber(local);
        if (days == 0) return 'Today';
        if (days == 1) return 'Yesterday';
        return DateFormat(local.year == today.year ? 'd MMM' : 'd MMM y', locale).format(local);
    }
  }

  /// "today", "yesterday" or "on 6 Dec": the day after a verb such as
  /// "checked".
  static String relativeDay(DateTime local, {DateTime? now}) {
    final day = shortDate(local, now: now);
    return day == 'Today' || day == 'Yesterday' ? day.toLowerCase() : 'on $day';
  }

  /// "3 Mar 2024".
  static String date(DateTime local) => DateFormat('d MMM y', locale).format(local);

  /// "Tuesday 9 December 2026, 09:41", to the recorded precision.
  static String longDate(DateTime local, DatePrecision precision) => switch (precision) {
    DatePrecision.year => '${local.year}',
    DatePrecision.month => DateFormat('MMMM y', locale).format(local),
    DatePrecision.day => DateFormat('EEEE d MMMM y', locale).format(local),
    DatePrecision.minute => DateFormat('EEEE d MMMM y, HH:mm', locale).format(local),
  };

  /// "09:41".
  static String time(DateTime local) => DateFormat('HH:mm', locale).format(local);

  /// "52.6219° N, 1.2392° E". Four decimals is about 10 m, finer than most
  /// phone fixes.
  static String coordinates(double latitude, double longitude) {
    String part(double value, String positive, String negative) =>
        '${value.abs().toStringAsFixed(4)}° ${value < 0 ? negative : positive}';
    return '${part(latitude, 'N', 'S')}, ${part(longitude, 'E', 'W')}';
  }

  /// "1,234".
  static String count(int value) => NumberFormat.decimalPattern(locale).format(value);

  /// "1st", "2nd", "14th".
  static String ordinal(int n) {
    final lastTwo = n % 100;
    final suffix = (lastTwo >= 11 && lastTwo <= 13)
        ? 'th'
        : switch (n % 10) {
            1 => 'st',
            2 => 'nd',
            3 => 'rd',
            _ => 'th',
          };
    return '$n$suffix';
  }

  /// "in Norfolk", "in the United Kingdom": a place's name after "in", with
  /// "the" before names that take it.
  static String inPlace(String name) => 'in ${placeInSentence(name)}';

  // Calendar days, ignoring the time and the time zone of the value.
  static int _dayNumber(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;
}
