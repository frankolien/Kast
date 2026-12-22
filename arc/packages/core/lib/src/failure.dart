import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure([this.message]);

  final String? message;

  @override
  List<Object?> get props => [message];
}

final class Network extends Failure {
  const Network([super.message]);
}

final class Unauthorized extends Failure {
  const Unauthorized([super.message]);
}

final class StepUpRequired extends Failure {
  const StepUpRequired({required this.challengeId, required this.options, String? message}) : super(message);

  final String challengeId;
  final Map<String, Object?> options;

  @override
  List<Object?> get props => [message, challengeId, options];
}

final class Validation extends Failure {
  const Validation(this.fields, [super.message]);

  final Map<String, List<String>> fields;

  @override
  List<Object?> get props => [message, fields];
}

final class InsufficientFunds extends Failure {
  const InsufficientFunds([super.message]);
}

final class Server extends Failure {
  const Server({this.code, this.statusCode, this.details = const {}, String? message}) : super(message);

  final String? code;
  final int? statusCode;
  final Map<String, Object?> details;

  @override
  List<Object?> get props => [message, code, statusCode, details];
}
