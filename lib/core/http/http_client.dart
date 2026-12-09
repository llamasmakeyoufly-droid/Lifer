import 'dart:async';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:lifer/core/http/rate_limiter.dart';

/// Builds the one HTTP client Lifer uses: identified, rate-limited per host,
/// and retrying transient failures with back-off.
Dio createHttpClient({
  required String userAgent,
  RateLimiter? limiter,
  HttpClientAdapter? adapter,
  Sleep? sleep,
  math.Random? random,
  int maxRetries = 3,
}) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'User-Agent': userAgent, 'Accept': 'application/json'},
    ),
  );
  if (adapter != null) dio.httpClientAdapter = adapter;
  dio.interceptors
    ..add(RateLimitInterceptor(limiter ?? RateLimiter()))
    ..add(
      RetryInterceptor(
        dio,
        sleep: sleep ?? Future<void>.delayed,
        random: random ?? math.Random(),
        maxRetries: maxRetries,
      ),
    );
  return dio;
}

/// Holds each request until its host's rate limiter allows it.
class RateLimitInterceptor extends Interceptor {
  new(this.limiter);

  final RateLimiter limiter;
  static const _releaseKey = 'lifer.release';

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      options.extra[_releaseKey] = await limiter.acquire(options.uri.host);
      handler.next(options);
    } on DailyCapReached catch (error) {
      handler.reject(
        DioException(requestOptions: options, error: error, message: 'Daily request cap reached'),
      );
    }
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    _release(response.requestOptions);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _release(err.requestOptions);
    handler.next(err);
  }

  void _release(RequestOptions options) {
    final release = options.extra.remove(_releaseKey);
    if (release is void Function()) release();
  }
}

/// Retries GET requests that failed for a transient reason: timeouts, lost
/// connections, HTTP 429 and 5xx. A 429 or 503 waits for its Retry-After.
class RetryInterceptor extends Interceptor {
  new(
    this.dio, {
    required this.sleep,
    required this.random,
    this.maxRetries = 3,
    this.baseDelay = const Duration(milliseconds: 500),
    this.maxDelay = const Duration(seconds: 30),
  });

  final Dio dio;
  final Sleep sleep;
  final math.Random random;
  final int maxRetries;
  final Duration baseDelay;
  final Duration maxDelay;
  static const _attemptKey = 'lifer.attempt';

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final attempt = (options.extra[_attemptKey] as int?) ?? 0;
    if (attempt >= maxRetries || !isRetryable(err)) {
      handler.next(err);
      return;
    }
    await sleep(delayFor(err, attempt));
    options.extra[_attemptKey] = attempt + 1;
    try {
      handler.resolve(await dio.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  static bool isRetryable(DioException err) {
    if (err.requestOptions.method.toUpperCase() != 'GET') return false;
    return switch (err.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.badResponse => switch (err.response?.statusCode) {
        429 || 500 || 502 || 503 || 504 => true,
        _ => false,
      },
      _ => false,
    };
  }

  /// Retry-After when the server gives one, otherwise exponential back-off
  /// with jitter.
  Duration delayFor(DioException err, int attempt) {
    final retryAfter = parseRetryAfter(err.response?.headers.value('retry-after'));
    if (retryAfter != null) return retryAfter > maxDelay ? maxDelay : retryAfter;
    final exponential = baseDelay * math.pow(2, attempt).toInt();
    final jitter = Duration(milliseconds: random.nextInt(baseDelay.inMilliseconds + 1));
    final delay = exponential + jitter;
    return delay > maxDelay ? maxDelay : delay;
  }

  /// Parses a Retry-After value given in seconds. (HTTP dates are rare from
  /// these APIs and fall back to back-off.)
  static Duration? parseRetryAfter(String? value) {
    final seconds = int.tryParse(value?.trim() ?? '');
    if (seconds == null || seconds < 0) return null;
    return Duration(seconds: seconds);
  }
}
