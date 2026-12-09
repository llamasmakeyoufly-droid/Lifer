import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:lifer/core/clock.dart';

typedef Sleep = Future<void> Function(Duration duration);

/// Limits for one host: a sustained rate with a small burst allowance, a cap
/// on concurrent requests and an optional daily safety cap.
class HostLimit {
  const new({required this.perSecond, this.burst = 1, this.maxConcurrent = 2, this.dailyCap});

  /// Sustained requests per second.
  final double perSecond;

  /// Requests that may go at once after a quiet spell.
  final int burst;

  /// Requests in flight at the same time.
  final int maxConcurrent;

  /// Requests per UTC day from this device, if limited.
  final int? dailyCap;
}

/// The limits Lifer uses (docs/03-architecture.md, "Networking").
const defaultHostLimits = <String, HostLimit>{
  // iNaturalist asks for 60 requests a minute or fewer and under 10,000 a day.
  'api.inaturalist.org': HostLimit(perSecond: 1, dailyCap: 5000),
  // Wikimedia: at most 3 concurrent requests for identified clients.
  'en.wikipedia.org': HostLimit(perSecond: 2, burst: 2, maxConcurrent: 3),
  'commons.wikimedia.org': HostLimit(perSecond: 2, burst: 2, maxConcurrent: 3),
  'www.wikidata.org': HostLimit(perSecond: 2, burst: 2, maxConcurrent: 3),
  'api.gbif.org': HostLimit(perSecond: 2, burst: 2),
  'api.checklistbank.org': HostLimit(perSecond: 2, burst: 2),
  'api.opentreeoflife.org': HostLimit(perSecond: 1),
};

/// Thrown when a host's daily safety cap has been reached.
class DailyCapReached implements Exception {
  const new(this.host);

  final String host;

  @override
  String toString() => 'DailyCapReached: $host';
}

/// A token-bucket rate limiter, one bucket per host. Requests to a host are
/// granted in the order they asked.
class RateLimiter {
  new({
    this._limits = defaultHostLimits,
    this.fallback = const HostLimit(perSecond: 2, burst: 2),
    Now? now,
    Sleep? sleep,
  }) : _now = now ?? DateTime.now,
       _sleep = sleep ?? Future<void>.delayed;

  final Map<String, HostLimit> _limits;

  /// The limit for hosts without their own entry.
  final HostLimit fallback;

  final Now _now;
  final Sleep _sleep;
  final _buckets = <String, _Bucket>{};

  /// Waits until a request to [host] may start. Call the returned function
  /// when the request has finished.
  Future<void Function()> acquire(String host) {
    final bucket = _buckets.putIfAbsent(host, () => _Bucket(host, _limits[host] ?? fallback, _now));
    return bucket.acquire(_sleep);
  }
}

class _Bucket {
  new(this.host, this.limit, this.now) : tokens = limit.burst.toDouble(), last = now();

  final String host;
  final HostLimit limit;
  final Now now;
  double tokens;
  DateTime last;
  int active = 0;
  int usedToday = 0;
  DateTime? day;
  Future<void> queue = Future<void>.value();
  final waitingForSlot = Queue<Completer<void>>();

  Future<void Function()> acquire(Sleep sleep) {
    final grant = Completer<void Function()>();
    queue = queue.then((_) async {
      try {
        _countDay();
        final cap = limit.dailyCap;
        if (cap != null && usedToday >= cap) throw DailyCapReached(host);

        while (active >= limit.maxConcurrent) {
          final slot = Completer<void>();
          waitingForSlot.add(slot);
          await slot.future;
        }
        while (true) {
          _refill();
          if (tokens >= 1) break;
          final waitMicros = ((1 - tokens) / limit.perSecond * 1e6).ceil();
          await sleep(Duration(microseconds: waitMicros));
        }
        tokens -= 1;
        usedToday++;
        active++;
        var released = false;
        grant.complete(() {
          if (released) return;
          released = true;
          active--;
          if (waitingForSlot.isNotEmpty) waitingForSlot.removeFirst().complete();
        });
      } on Object catch (error, stack) {
        grant.completeError(error, stack);
      }
    });
    return grant.future;
  }

  void _refill() {
    final current = now();
    final elapsed = current.difference(last).inMicroseconds / 1e6;
    last = current;
    if (elapsed > 0) tokens = math.min(limit.burst.toDouble(), tokens + elapsed * limit.perSecond);
  }

  void _countDay() {
    final utc = now().toUtc();
    final today = DateTime.utc(utc.year, utc.month, utc.day);
    if (day != today) {
      day = today;
      usedToday = 0;
    }
  }
}
