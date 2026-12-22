import 'package:equatable/equatable.dart';
import 'package:feature_auth/src/domain/repositories/auth_repository.dart';

final class OtpChallenge extends Equatable {
  const OtpChallenge({
    required this.id,
    required this.phone,
    required this.flow,
    required this.maskedPhone,
    required this.resendAt,
    this.devCode,
  });

  final String id;
  final String phone;
  final PhoneFlow flow;
  final String maskedPhone;
  final DateTime resendAt;
  final String? devCode;

  @override
  List<Object?> get props => [id, phone, flow, maskedPhone, resendAt, devCode];
}
