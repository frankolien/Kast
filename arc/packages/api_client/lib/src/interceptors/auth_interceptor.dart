import 'dart:async';

import 'package:dio/dio.dart';
import 'package:kast_api_client/src/session_tokens.dart';

class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({required SessionTokens tokens, required Dio retryClient}) : _tokens = tokens, _retry = retryClient;

  final SessionTokens _tokens;

  final Dio _retry;
  Completer<bool>? _refreshing;

  static const _retriedKey = 'kast_auth_retried';

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _tokens.accessToken();
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 || request.extra[_retriedKey] == true) {
      return handler.next(err);
    }

    final refreshed = await _refreshOnce();
    if (!refreshed) {
      _tokens.onSessionExpired();
      return handler.next(err);
    }

    final token = await _tokens.accessToken();
    request
      ..headers['Authorization'] = 'Bearer $token'
      ..extra[_retriedKey] = true;
    try {
      handler.resolve(await _retry.fetch<dynamic>(request));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) _tokens.onSessionExpired();
      handler.next(e);
    }
  }

  Future<bool> _refreshOnce() {
    final inFlight = _refreshing;
    if (inFlight != null) return inFlight.future;
    final completer = _refreshing = Completer<bool>();
    unawaited(
      _tokens
          .refresh()
          .then(completer.complete, onError: (Object _) => completer.complete(false))
          .whenComplete(() => _refreshing = null),
    );
    return completer.future;
  }
}
