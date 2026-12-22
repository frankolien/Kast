import 'package:dio/dio.dart';
import 'package:kast_core/kast_core.dart';

Failure toFailure(Object error) {
  if (error is! DioException) return Server(message: error.toString());

  final response = error.response;
  if (response == null) return Network(error.message);

  final body = response.data;
  final err = body is Map && body['error'] is Map ? body['error'] as Map : const <String, Object?>{};
  final code = err['code'] as String?;
  final message = err['message'] as String?;

  return switch (code) {
    'unauthorized' || 'token_expired' => Unauthorized(message),
    'validation_failed' => Validation(_fields(err['fields']), message),
    'insufficient_funds' => InsufficientFunds(message),
    'step_up_required' => StepUpRequired(
      challengeId: (err['details'] as Map?)?['challenge_id'] as String? ?? '',
      options: Map<String, Object?>.from((err['details'] as Map?)?['publicKey'] as Map? ?? const {}),
      message: message,
    ),
    _ when response.statusCode == 401 => Unauthorized(message),
    _ => Server(
      code: code,
      statusCode: response.statusCode,
      details: Map<String, Object?>.from(err['details'] as Map? ?? const {}),
      message: message,
    ),
  };
}

Map<String, List<String>> _fields(Object? raw) {
  if (raw is! Map) return const {};
  return {
    for (final entry in raw.entries) '${entry.key}': [for (final m in (entry.value as List? ?? const [])) '$m'],
  };
}

Future<Result<T>> guard<T>(Future<T> Function() call) async {
  try {
    return Ok(await call());
  } on Object catch (e) {
    return Err(toFailure(e));
  }
}
