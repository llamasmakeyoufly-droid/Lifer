/// Round numbers of species to aim for: 10, 25, 50, 100, 150… then every
/// 500 to 5,000 and every 1,000 after that.
abstract final class Milestones {
  static const _early = [10, 25, 50, 100, 150, 200, 250, 300, 400, 500, 750, 1000];

  /// The first milestone above [total].
  static int next(int total) {
    for (final milestone in _early) {
      if (milestone > total) return milestone;
    }
    final step = total < 5000 ? 500 : 1000;
    return (total ~/ step + 1) * step;
  }

  /// The last milestone at or below [total], or 0 before the first.
  static int previous(int total) {
    if (total < _early.first) return 0;
    if (total < _early.last) return _early.lastWhere((milestone) => milestone <= total);
    final step = total < 5000 ? 500 : 1000;
    return total ~/ step * step;
  }
}
