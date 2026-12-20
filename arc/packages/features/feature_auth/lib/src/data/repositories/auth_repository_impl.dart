import 'dart:async';

import 'package:feature_auth/src/domain/repositories/auth_repository.dart';
import 'package:kast_api_client/kast_api_client.dart';
import 'package:kast_local_store/kast_local_store.dart';
import 'package:uuid/uuid.dart';

class AuthRepositoryImpl implements AuthRepository, SessionTokens {
  AuthRepositoryImpl(this._secure);

  final SecureStore _secure;
  final _expired = StreamController<void>.broadcast();
  String? _accessToken;

  @override
  Future<bool> restore() async {
    final refresh = await _secure.readRefreshToken();
    if (refresh == null) return false;
    return await this.refresh();
  }

  @override
  Future<void> signInDev() async {
    await _secure.writeRefreshToken('dev-refresh-${const Uuid().v4()}');
    _accessToken = _devAccessToken();
  }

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
    _accessToken = _devAccessToken();
    return true;
  }

  @override
  void onSessionExpired() {
    _accessToken = null;
    _expired.add(null);
  }

  String _devAccessToken() => 'dev-access-${DateTime.now().millisecondsSinceEpoch}';
}
