import 'package:intl/intl.dart';

/// Locale-aware date and time formatting utilities.
abstract final class AppDateUtils {
  static String formatDate(DateTime date, {String? locale}) {
    return DateFormat.yMMMd(locale).format(date);
  }

  static String formatTime(DateTime date, {String? locale}) {
    return DateFormat.jm(locale).format(date);
  }

  static String formatDateTime(DateTime date, {String? locale}) {
    return DateFormat.yMMMd(locale).add_jm().format(date);
  }

  static String formatDayMonth(DateTime date, {String? locale}) {
    return DateFormat.MMMd(locale).format(date);
  }
}
