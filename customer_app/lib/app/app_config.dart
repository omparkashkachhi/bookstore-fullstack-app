/// Central configuration.
///
/// Android emulator  : http://10.0.2.2:5000/api   (default)
/// Real phone (WiFi) : flutter run --dart-define=API_URL=http://192.168.X.X:5000/api
class AppConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.13.110.92:5000/api', // Yeh naya IP update kar diya hai
  );

  /// ROOT URL for images (removes /api suffix)
  static String get rootUrl => baseUrl.replaceAll('/api', '');

  static const String appName = 'Book Store';
  static const String tagline = 'Read • Learn • Grow';
  static const Duration timeout = Duration(seconds: 20);
  static const String currency = 'Rs. ';
}