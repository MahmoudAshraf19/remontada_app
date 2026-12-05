/// REST API endpoint path constants.
abstract final class ApiConstants {
  static const String authLogin = '/auth/login';
  static const String authRegister = '/auth/register';
  static const String authRefresh = '/auth/refresh';
  static const String authLogout = '/auth/logout';

  static const String pitches = '/pitches';
  static const String nearbyPitches = '/pitches/nearby';
  static const String bookings = '/bookings';
  static const String matches = '/matches';
  static const String favorites = '/favorites';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
}
