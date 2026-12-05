import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// User language preference mode.
enum AppLanguagePreference {
  system,
  arabic,
  english,
}

/// Supported locales and device-language resolution rules for REMONTADA.
abstract final class SupportedLocales {
  static const Locale english = Locale('en');
  static const Locale arabic = Locale('ar');

  static const List<Locale> all = [english, arabic];

  /// Resolves any device/browser locale using REMONTADA's rule:
  /// Arabic (`ar`, `ar-EG`, `ar-SA`, etc.) -> Arabic; everything else -> English.
  static Locale resolveDeviceLocale([Locale? deviceLocale]) {
    final target =
        deviceLocale ?? ui.PlatformDispatcher.instance.locale;
    return target.languageCode.toLowerCase() == 'ar' ? arabic : english;
  }

  static Locale fromCode(String? code, {Locale? deviceLocale}) {
    return switch (code) {
      'ar' => arabic,
      'en' => english,
      _ => resolveDeviceLocale(deviceLocale),
    };
  }

  static AppLanguagePreference preferenceFromCode(String? code) {
    return switch (code) {
      'ar' => AppLanguagePreference.arabic,
      'en' => AppLanguagePreference.english,
      _ => AppLanguagePreference.system,
    };
  }

  static Locale localeResolutionCallback(
    Locale? locale,
    Iterable<Locale> supportedLocales,
  ) {
    return resolveDeviceLocale(locale);
  }
}
