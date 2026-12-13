/// Where the app finds the Cholpon Academy server.
///
/// Every build talks to the live site, https://cholpon.uz, by default.
/// For local development point it at `php artisan serve` instead:
///
///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8010   (Android emulator)
///   flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8010  (iOS simulator, desktop, web)
class AppConfig {
  static const String productionUrl = 'https://cholpon.uz';

  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    final url = _override.isNotEmpty ? _override : productionUrl;
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  static const String appVersion = '1.0.0';
}
