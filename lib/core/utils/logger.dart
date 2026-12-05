import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Structured application logger that avoids `print` in production.
abstract final class AppLogger {
  static bool _enabled = kDebugMode;

  static void configure({required bool enabled}) {
    _enabled = enabled;
  }

  static void info(String message, {String tag = 'REMONTADA'}) {
    if (!_enabled) return;
    developer.log(message, name: tag, level: 800);
  }

  static void warning(String message, {String tag = 'REMONTADA'}) {
    if (!_enabled) return;
    developer.log(message, name: tag, level: 900);
  }

  static void error(
    String message, {
    String tag = 'REMONTADA',
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!_enabled) return;
    developer.log(
      message,
      name: tag,
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
