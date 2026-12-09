import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/core/config.dart';
import 'package:lifer/core/http/http_client.dart';

import '../helpers/fakes.dart';

void main() {
  group('User-Agent', () {
    test('names the app, the platform and the contact', () {
      expect(
        AppConfig.userAgent('Android', contact: 'you@example.com'),
        'Lifer/${AppConfig.version} (Android; com.foundry.lifer; you@example.com)',
      );
    });

    test('leaves out an empty contact', () {
      expect(
        AppConfig.userAgent('iOS', contact: '  '),
        'Lifer/${AppConfig.version} (iOS; com.foundry.lifer)',
      );
    });

    test('version matches pubspec.yaml', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final version = RegExp(
        r'^version:\s*([^+\s]+)',
        multiLine: true,
      ).firstMatch(pubspec)!.group(1);
      expect(AppConfig.version, version);
    });

    test('is sent with every request', () async {
      final adapter = FakeAdapter((_) => const FakeResponse(200, {}));
      await fakeDio(adapter, userAgent: 'Lifer/9 (Test)').get<dynamic>('https://api.gbif.org/v2/x');
      expect(adapter.requests.single.headers['User-Agent'], 'Lifer/9 (Test)');
    });
  });

  group('retries', () {
    test('waits for Retry-After on 429, then succeeds', () async {
      final clock = FakeClock();
      var calls = 0;
      final adapter = FakeAdapter((_) {
        calls++;
        return calls == 1
            ? const FakeResponse(429, {}, headers: {'retry-after': '7'})
            : const FakeResponse(200, {'ok': true});
      });
      final response = await fakeDio(
        adapter,
        clock: clock,
      ).get<dynamic>('https://api.inaturalist.org/v1/x');
      expect(response.statusCode, 200);
      expect(calls, 2);
      expect(clock.sleeps, contains(const Duration(seconds: 7)));
    });

    test('backs off on 503 and gives up after three retries', () async {
      final adapter = FakeAdapter((_) => const FakeResponse(503, {}));
      await expectLater(
        fakeDio(adapter).get<dynamic>('https://api.gbif.org/v2/x'),
        throwsA(isA<DioException>().having((e) => e.response?.statusCode, 'status', 503)),
      );
      expect(adapter.requests, hasLength(4));
    });

    test('does not retry client errors', () async {
      final adapter = FakeAdapter((_) => const FakeResponse(404, {}));
      await expectLater(
        fakeDio(adapter).get<dynamic>('https://api.gbif.org/v2/x'),
        throwsA(isA<DioException>()),
      );
      expect(adapter.requests, hasLength(1));
    });

    test('does not retry anything but GET', () async {
      final adapter = FakeAdapter((_) => const FakeResponse(503, {}));
      await expectLater(
        fakeDio(adapter).post<dynamic>('https://api.gbif.org/v2/x'),
        throwsA(isA<DioException>()),
      );
      expect(adapter.requests, hasLength(1));
    });

    test('back-off doubles, with jitter, up to the maximum', () {
      final interceptor = RetryInterceptor(Dio(), sleep: (_) async {}, random: Random(1));
      final err = DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionTimeout,
      );
      for (var attempt = 0; attempt < 8; attempt++) {
        final delay = interceptor.delayFor(err, attempt);
        final floor = const Duration(milliseconds: 500) * pow(2, attempt).toInt();
        expect(
          delay,
          greaterThanOrEqualTo(floor > interceptor.maxDelay ? interceptor.maxDelay : floor),
        );
        expect(delay, lessThanOrEqualTo(interceptor.maxDelay));
      }
    });

    test('parses Retry-After seconds', () {
      expect(RetryInterceptor.parseRetryAfter('120'), const Duration(minutes: 2));
      expect(RetryInterceptor.parseRetryAfter(' 3 '), const Duration(seconds: 3));
      expect(RetryInterceptor.parseRetryAfter('Wed, 21 Oct 2026 07:28:00 GMT'), isNull);
      expect(RetryInterceptor.parseRetryAfter(null), isNull);
    });
  });
}
