import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/core/http/rate_limiter.dart';

import '../helpers/fakes.dart';

void main() {
  group('RateLimiter', () {
    test('keeps iNaturalist to 60 requests a minute or fewer', () async {
      final clock = FakeClock();
      final limiter = RateLimiter(now: clock.call, sleep: clock.sleep);
      final grantedAt = <DateTime>[];
      for (var i = 0; i < 150; i++) {
        final release = await limiter.acquire('api.inaturalist.org');
        grantedAt.add(clock.now);
        release();
      }
      for (var i = 0; i < grantedAt.length; i++) {
        final windowEnd = grantedAt[i].add(const Duration(minutes: 1));
        final inWindow = grantedAt.where((t) => !t.isBefore(grantedAt[i]) && t.isBefore(windowEnd));
        expect(inWindow.length, lessThanOrEqualTo(60), reason: 'window starting at request $i');
      }
      // …and does not dawdle either: about one a second.
      expect(clock.now.difference(grantedAt.first), lessThan(const Duration(seconds: 151)));
    });

    test('lets a burst through, then paces', () async {
      final clock = FakeClock();
      final limiter = RateLimiter(
        limits: const {'example.org': HostLimit(perSecond: 2, burst: 3, maxConcurrent: 10)},
        now: clock.call,
        sleep: clock.sleep,
      );
      final start = clock.now;
      for (var i = 0; i < 3; i++) {
        (await limiter.acquire('example.org'))();
      }
      expect(clock.now, start, reason: 'the burst should not wait');
      (await limiter.acquire('example.org'))();
      expect(clock.now.difference(start), const Duration(milliseconds: 500));
    });

    test('caps requests in flight and grants them in order', () async {
      final clock = FakeClock();
      final limiter = RateLimiter(
        // Two requests in flight at most, the default.
        limits: const {'example.org': HostLimit(perSecond: 100, burst: 100)},
        now: clock.call,
        sleep: clock.sleep,
      );
      final order = <int>[];
      final releases = <int, void Function()>{};
      final pending = [
        for (var i = 0; i < 4; i++)
          limiter.acquire('example.org').then((release) {
            order.add(i);
            releases[i] = release;
          }),
      ];
      await _settle();
      expect(order, [0, 1]);

      releases[0]!();
      releases[0]!(); // Releasing twice must not free a second slot.
      await _settle();
      expect(order, [0, 1, 2]);

      releases[1]!();
      await Future.wait(pending);
      expect(order, [0, 1, 2, 3]);
    });

    test('keeps hosts independent', () async {
      final clock = FakeClock();
      final limiter = RateLimiter(now: clock.call, sleep: clock.sleep);
      (await limiter.acquire('api.inaturalist.org'))();
      final start = clock.now;
      (await limiter.acquire('api.gbif.org'))();
      expect(clock.now, start);
    });

    test('stops at the daily cap until the next UTC day', () async {
      final clock = FakeClock(DateTime.utc(2026, 12, 9, 23, 59));
      final limiter = RateLimiter(
        limits: const {'example.org': HostLimit(perSecond: 100, burst: 100, dailyCap: 3)},
        now: clock.call,
        sleep: clock.sleep,
      );
      for (var i = 0; i < 3; i++) {
        (await limiter.acquire('example.org'))();
      }
      await expectLater(limiter.acquire('example.org'), throwsA(isA<DailyCapReached>()));

      clock.now = DateTime.utc(2026, 12, 10, 0, 1);
      final release = await limiter.acquire('example.org');
      release();
    });
  });
}

Future<void> _settle() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}
