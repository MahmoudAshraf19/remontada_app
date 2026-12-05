/// Application-wide constant values.
abstract final class AppConstants {
  static const String appName = 'REMONTADA';
  static const String appTagline = 'Football Pitch Discovery & Booking';

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);

  static const int defaultPageSize = 20;
  static const int maxSearchHistory = 10;

  static const String defaultCurrencyCode = 'EGP';
  static const String defaultLocaleCode = 'en';
}
