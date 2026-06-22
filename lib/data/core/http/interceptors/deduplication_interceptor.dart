import 'dart:collection';

import 'package:dio/dio.dart';

import 'package:pave/infra/logging/logger.dart';

/// Deduplicates identical in-flight GET/HEAD requests at the transport
/// layer. Multiple concurrent callers for the same path receive the same
/// response from a single network round-trip.
///
/// Must be FIRST in the interceptor chain (before auth, cache, retry).
///
/// Opt out per-request:
/// ```dart
/// await httpService.get(
///   '/feed',
///   options: Options(extra: {'skipDedup': true}),
/// );
/// ```
class DeduplicationInterceptor extends Interceptor {
  final Map<String, _InFlightEntry> _inFlight = {};

  int get inFlightCount => _inFlight.length;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!_shouldDeduplicate(options)) return handler.next(options);

    final key = _buildKey(options);
    final existing = _inFlight[key];
    if (existing != null) {
      Log.debug(
        'Dedup: joining in-flight $key (${existing.waiterCount + 1} waiters)',
        'Dedup',
      );
      existing.addWaiter(handler);
      return;
    }

    _inFlight[key] = _InFlightEntry();
    options.extra['_dedupKey'] = key;
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final key = response.requestOptions.extra['_dedupKey'] as String?;
    if (key != null) {
      final entry = _inFlight.remove(key);
      if (entry != null && entry.waiterCount > 0) {
        Log.debug(
          'Dedup: resolving $key (${entry.waiterCount} waiters)',
          'Dedup',
        );
        entry.resolveAll(response);
      }
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final key = err.requestOptions.extra['_dedupKey'] as String?;
    if (key != null) {
      final entry = _inFlight.remove(key);
      if (entry != null && entry.waiterCount > 0) {
        Log.debug(
          'Dedup: rejecting $key (${entry.waiterCount} waiters)',
          'Dedup',
        );
        entry.rejectAll(err);
      }
    }
    handler.next(err);
  }

  String _buildKey(RequestOptions options) {
    final buf = StringBuffer()
      ..write(options.method)
      ..write(':')
      ..write(options.path);
    if (options.queryParameters.isNotEmpty) {
      final sorted = SplayTreeMap<String, dynamic>.from(
        options.queryParameters,
      );
      buf.write('?');
      buf.write(sorted.entries.map((e) => '${e.key}=${e.value}').join('&'));
    }
    return buf.toString();
  }

  bool _shouldDeduplicate(RequestOptions options) {
    final method = options.method.toUpperCase();
    if (method != 'GET' && method != 'HEAD') return false;
    if (options.extra['skipDedup'] == true) return false;
    // Retried requests must NOT be deduplicated — they re-enter the chain
    // via `_dio.fetch()` from RetryInterceptor / AuthRefreshInterceptor.
    // Deduplicating them would deadlock against the original failing request.
    final retryCount = options.extra['retryCount'] as int? ?? 0;
    if (retryCount > 0) return false;
    if (options.extra['isRetryAfterRefresh'] == true) return false;
    return true;
  }
}

class _InFlightEntry {
  final List<RequestInterceptorHandler> _waiters = [];

  int get waiterCount => _waiters.length;

  void addWaiter(RequestInterceptorHandler handler) {
    _waiters.add(handler);
  }

  void resolveAll(Response<dynamic> response) {
    for (final handler in _waiters) {
      handler.resolve(
        Response<dynamic>(
          requestOptions: response.requestOptions,
          data: response.data,
          statusCode: response.statusCode,
          statusMessage: response.statusMessage,
          headers: response.headers,
          isRedirect: response.isRedirect,
          redirects: response.redirects,
          extra: response.extra,
        ),
        true,
      );
    }
    _waiters.clear();
  }

  void rejectAll(DioException error) {
    for (final handler in _waiters) {
      handler.reject(error, true);
    }
    _waiters.clear();
  }
}
