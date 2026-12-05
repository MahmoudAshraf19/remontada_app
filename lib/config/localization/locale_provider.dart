import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_providers.dart';
import '../../core/constants/storage_keys.dart';
import 'supported_locales.dart';

/// Optional device locale override for deterministic unit testing.
final deviceLocaleOverrideProvider = Provider<Locale?>((ref) => null);

/// Tracks whether the user chose a manual language or System Default.
final languagePreferenceProvider = StateProvider<AppLanguagePreference>((ref) {
  final storage = ref.watch(localStorageProvider);
  return SupportedLocales.preferenceFromCode(
    storage.getString(StorageKeys.localeCode),
  );
});

/// Manages the active [Locale] with priority:
/// 1. Explicit manual user preference (`ar` / `en`)
/// 2. Automatic device language detection (`ar*` -> `ar`, others -> `en`)
class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    final storage = ref.watch(localStorageProvider);
    final deviceLocale = ref.watch(deviceLocaleOverrideProvider);
    final savedCode = storage.getString(StorageKeys.localeCode);
    return SupportedLocales.fromCode(savedCode, deviceLocale: deviceLocale);
  }

  Future<void> setLocale(Locale locale) async {
    final normalized = locale.languageCode.toLowerCase() == 'ar'
        ? SupportedLocales.arabic
        : SupportedLocales.english;

    final storage = ref.read(localStorageProvider);
    await storage.setString(StorageKeys.localeCode, normalized.languageCode);
    ref.read(languagePreferenceProvider.notifier).state =
        normalized == SupportedLocales.arabic
            ? AppLanguagePreference.arabic
            : AppLanguagePreference.english;

    if (state != normalized) {
      state = normalized;
    }
  }

  Future<void> useSystemDefault([Locale? deviceLocale]) async {
    final storage = ref.read(localStorageProvider);
    await storage.setString(StorageKeys.localeCode, 'system');
    ref.read(languagePreferenceProvider.notifier).state =
        AppLanguagePreference.system;

    final resolved = SupportedLocales.resolveDeviceLocale(
      deviceLocale ?? ref.read(deviceLocaleOverrideProvider),
    );
    if (state != resolved) {
      state = resolved;
    }
  }

  /// Re-evaluates the locale when the OS/browser locale changes,
  /// only if the user has not locked a manual preference.
  void handleSystemLocaleChanged([Locale? deviceLocale]) {
    final pref = ref.read(languagePreferenceProvider);
    if (pref != AppLanguagePreference.system) return;

    final resolved = SupportedLocales.resolveDeviceLocale(
      deviceLocale ?? ref.read(deviceLocaleOverrideProvider),
    );
    if (state != resolved) {
      state = resolved;
    }
  }

  Future<void> toggleLocale() {
    final next = state.languageCode == 'ar'
        ? SupportedLocales.english
        : SupportedLocales.arabic;
    return setLocale(next);
  }
}

final localeControllerProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);
