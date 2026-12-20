abstract interface class AuthRepository {
  Future<bool> restore();

  Future<void> signInDev();

  Future<void> signOut();

  Stream<void> get sessionExpired;
}
