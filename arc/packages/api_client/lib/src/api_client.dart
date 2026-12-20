import 'package:dio/dio.dart';
import 'package:kast_api_client/src/client_info.dart';
import 'package:kast_api_client/src/interceptors/auth_interceptor.dart';
import 'package:kast_api_client/src/interceptors/client_headers_interceptor.dart';
import 'package:kast_api_client/src/interceptors/idempotency_interceptor.dart';
import 'package:kast_api_client/src/interceptors/request_id_interceptor.dart';
import 'package:kast_api_client/src/session_tokens.dart';

Dio createKastDio({
  required String baseUrl,
  required ClientInfo clientInfo,
  required SessionTokens tokens,
  List<Interceptor> extra = const [],
}) {
  BaseOptions options() => BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 20),
    contentType: Headers.jsonContentType,
  );

  final shared = <Interceptor>[RequestIdInterceptor(), ClientHeadersInterceptor(clientInfo)];

  final retryClient = Dio(options())..interceptors.addAll([...shared, IdempotencyInterceptor()]);

  return Dio(options())
    ..interceptors.addAll([
      ...shared,
      AuthInterceptor(tokens: tokens, retryClient: retryClient),
      IdempotencyInterceptor(),
      ...extra,
    ]);
}
