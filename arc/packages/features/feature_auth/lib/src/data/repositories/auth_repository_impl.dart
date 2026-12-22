import 'dart:async';

import 'package:dio/dio.dart';
import 'package:feature_auth/src/domain/repositories/auth_repository.dart';
import 'package:kast_api_client/kast_api_client.dart';
import 'package:kast_core/kast_core.dart';
import 'package:kast_local_store/kast_local_store.dart';

class AuthRepositoryImpl implements AuthRepository, SessionTokens {
  AuthRepositoryImpl(this._secure, this._dio);

  final SecureStore _secure;
  final Dio Function() _dio;
  final _expired = StreamController<void>.broadcast();
  String? _accessToken;

  @override
  Future<bool> restore() => refresh();

  @override
  Future<Result<void>> startDevSession(DevSessionKind kind) => guard(() async {
    final res = await _dio().post<Map<String, Object?>>(
      '/auth/v1/dev/session',
      data: {'kind': kind == DevSessionKind.signUp ? 'sign_up' : 'log_in'},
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
