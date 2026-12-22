import 'dart:async';

import 'package:dio/dio.dart';
import 'package:feature_auth/src/domain/entities/otp_challenge.dart';
import 'package:feature_auth/src/domain/repositories/auth_repository.dart';
import 'package:kast_api_client/kast_api_client.dart';
import 'package:kast_core/kast_core.dart';
import 'package:kast_local_store/kast_local_store.dart';

class AuthRepositoryImpl implements AuthRepository, SessionTokens {
  AuthRepositoryImpl(this._secure, this._dio, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final SecureStore _secure;
  final Dio Function() _dio;
  final DateTime Function() _clock;
  final _expired = StreamController<void>.broadcast();
  String? _accessToken;

  @override
  Future<bool> restore() => refresh();

  @override
  Future<Result<OtpChallenge>> sendCode({required String phone, required PhoneFlow flow}) => guard(() async {
    final res = await _dio().post<Map<String, Object?>>(
      '/auth/v1/otp/send',
      data: {'phone': phone, 'purpose': flow.wire},
    );
    final body = res.data!;
    return OtpChallenge(
      id: body['challenge_id']! as String,
      phone: phone,
      flow: flow,
      maskedPhone: body['phone_masked']! as String,
      resendAt: _clock().add(Duration(seconds: body['resend_in']! as int)),
      devCode: body['dev_code'] as String?,
    );
  });

  @override
  Future<Result<void>> verifyCode({required String challengeId, required String code}) => guard(() async {
    final res = await _dio().post<Map<String, Object?>>(
      '/auth/v1/otp/verify',
      data: {'challenge_id': challengeId, 'code': code},
    );
    final body = res.data!;
    _accessToken = body['access_token']! as String;
    await _secure.writeRefreshToken(body['refresh_token']! as String);
  });

  @override
  Future<void> signOut() async {
    _accessToken = null;
    await _secure.deleteRefreshToken();
  }

  @override
  Stream<void> get sessionExpired => _expired.stream;

  @override
  Future<String?> accessToken() async => _accessToken;

  @override
  Future<bool> refresh() async {
    final refresh = await _secure.readRefreshToken();
    if (refresh == null) return false;
    _accessToken = refresh;
    return true;
  }

  @override
  void onSessionExpired() {
    _accessToken = null;
    _expired.add(null);
  }
}
