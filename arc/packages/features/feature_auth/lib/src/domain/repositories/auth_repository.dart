import 'package:kast_core/kast_core.dart';

enum DevSessionKind { signUp, logIn }

abstract interface class AuthRepository {
  Future<bool> restore();

  Future<Result<void>> startDevSession(DevSessionKind kind);

  Future<void> signOut();

  Stream<void> get sessionExpired;
}
