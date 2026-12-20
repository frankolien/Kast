abstract interface class SessionTokens {
  Future<String?> accessToken();

  Future<bool> refresh();

  void onSessionExpired();
}
