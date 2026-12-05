import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

/// Locale-aware currency and number formatting utilities.
abstract final class CurrencyUtils {
  static String formatPrice(
    num amount, {
    String? locale,
    String currencyCode = AppConstants.defaultCurrencyCode,
    int decimalDigits = 0,
  }) {
    final formatter = NumberFormat.currency(
      locale: locale,
      name: currencyCode,
      decimalDigits: decimalDigits,
    );
    return formatter.format(amount);
  }

  static String formatCompactNumber(num value, {String? locale}) {
    return NumberFormat.compact(locale: locale).format(value);
  }
}
