import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

class IdempotencyInterceptor extends Interceptor {
  IdempotencyInterceptor({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;

  static const idempotencyKey = 'idempotency_key';

  static const moneyFlag = 'moves_money';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final isMoney = options.extra[moneyFlag] == true || options.extra[idempotencyKey] != null;
    if (options.method == 'POST' && isMoney) {
      final key = (options.extra[idempotencyKey] as String?) ?? _uuid.v4();
      options
        ..extra[idempotencyKey] = key
        ..headers['Idempotency-Key'] = key;
    }
    handler.next(options);
  }
}
