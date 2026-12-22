import 'package:feature_auth/src/domain/entities/otp_challenge.dart';
import 'package:kast_core/kast_core.dart';

enum PhoneFlow {
  signUp('sign_up'),
  logIn('log_in');

  const PhoneFlow(this.wire);

  final String wire;
}

abstract interface class AuthRepository {
  Future<bool> restore();

  Future<Result<OtpChallenge>> sendCode({required String phone, required PhoneFlow flow});

  Future<Result<void>> verifyCode({required String challengeId, required String code});

  Future<void> signOut();

  Stream<void> get sessionExpired;
}
