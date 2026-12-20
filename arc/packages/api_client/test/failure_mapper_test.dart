import 'package:dio/dio.dart';
import 'package:kast_api_client/kast_api_client.dart';
import 'package:kast_core/kast_core.dart';
import 'package:test/test.dart';

DioException _err(int status, Map<String, Object?> error) {
  final request = RequestOptions(path: '/x');
  return DioException(
    requestOptions: request,
    response: Response<Object?>(requestOptions: request, statusCode: status, data: {'error': error}),
  );
}

void main() {
  test('no response is a Network failure', () {
    final e = DioException(
      requestOptions: RequestOptions(path: '/x'),
      type: DioExceptionType.connectionTimeout,
    );
    expect(toFailure(e), isA<Network>());
  });

  test('maps known codes', () {
    expect(toFailure(_err(422, {'code': 'insufficient_funds'})), isA<InsufficientFunds>());
    expect(toFailure(_err(401, {'code': 'token_expired'})), isA<Unauthorized>());

    final validation = toFailure(
      _err(400, {
        'code': 'validation_failed',
        'fields': {
          'amount': ['must be > 0'],
        },
      }),
    );
    expect(
      validation,
      const Validation({
        'amount': ['must be > 0'],
      }),
    );

    final stepUp = toFailure(
      _err(403, {
        'code': 'step_up_required',
        'details': {
          'challenge_id': 'c1',
          'publicKey': {'rpId': 'kast.example.com'},
        },
      }),
    );
    expect(stepUp, isA<StepUpRequired>().having((f) => f.challengeId, 'challengeId', 'c1'));
  });

  test('unknown codes keep the code and status', () {
    expect(
      toFailure(_err(409, {'code': 'card_frozen', 'message': 'Card is frozen.'})),
      const Server(code: 'card_frozen', statusCode: 409, message: 'Card is frozen.'),
    );
  });

  test('idempotency key is added to money POSTs and reused', () {
    final interceptor = IdempotencyInterceptor();
    final options = RequestOptions(
      path: '/wms/v1/transfers',
      method: 'POST',
      extra: {IdempotencyInterceptor.moneyFlag: true},
    );
    interceptor.onRequest(options, RequestInterceptorHandler());
    final first = options.headers['Idempotency-Key'];
    expect(first, isNotNull);

    interceptor.onRequest(options, RequestInterceptorHandler());
    expect(options.headers['Idempotency-Key'], first);
  });

  test('plain POSTs get no idempotency key', () {
    final options = RequestOptions(path: '/cms/v1/cards/1/freeze', method: 'POST');
    IdempotencyInterceptor().onRequest(options, RequestInterceptorHandler());
    expect(options.headers.containsKey('Idempotency-Key'), isFalse);
  });
}
