abstract final class Env {
  static const apiUrl = String.fromEnvironment('KAST_API_URL', defaultValue: 'http://localhost:8080');
  static const appVersion = String.fromEnvironment('KAST_APP_VERSION', defaultValue: '0.1.0');
}
