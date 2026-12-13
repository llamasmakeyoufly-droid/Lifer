/// When in the year a species is recorded, read from its records in each
/// month, January first.
abstract final class Season {
  /// A month with less than this share of the year's records is quiet: a
  /// few strays rather than the season.
  static const quietShare = 0.01;

  /// The months, 1 to 12, that the season runs from and to: the months
  /// either side of the longest quiet spell, which may run over the new
  /// year, from October to March, say. January to December when no month is
  /// quiet. Null when there are no records.
  static ({int from, int to})? span(List<int> counts) {
    assert(counts.length == 12, 'one count for each month');
    final total = counts.fold(0, (sum, count) => sum + count);
    if (total == 0) return null;
    final quiet = [for (final count in counts) count < total * quietShare];
    var start = -1;
    var length = 0;
    for (var month = 0; month < 12; month++) {
      // Each quiet spell, starting from its first month.
      if (!quiet[month] || quiet[(month + 11) % 12]) continue;
      var run = 0;
      while (run < 12 && quiet[(month + run) % 12]) {
        run++;
      }
      if (run > length) {
        start = month;
        length = run;
      }
    }
    if (length == 0) return (from: 1, to: 12);
    return (from: (start + length) % 12 + 1, to: (start + 11) % 12 + 1);
  }

  /// The month, 1 to 12, with the most records: the earliest of any tie.
  /// Null when there are none.
  static int? peak(List<int> counts) {
    var best = 0;
    for (var month = 1; month < 12; month++) {
      if (counts[month] > counts[best]) best = month;
    }
    return counts[best] == 0 ? null : best + 1;
  }
}
