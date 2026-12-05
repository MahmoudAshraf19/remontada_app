import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remontada_app/config/localization/locale_provider.dart';
import 'package:remontada_app/config/localization/supported_locales.dart';
import 'package:remontada_app/core/constants/storage_keys.dart';

import '../../helpers/fake_local_storage.dart';

void main() {
  group('Smart Language Detection & LocaleController', () {
    ProviderContainer makeContainer({
      FakeLocalStorage? storage,
      Locale? deviceLocale,
    }) {
      return ProviderContainer(
        overrides: [
          ...createTestOverrides(localStorage: storage),
          if (deviceLocale != null)
            deviceLocaleOverrideProvider.overrideWithValue(deviceLocale),
        ],
      );
    }

    test('1. Fresh install with Arabic device (ar) launches in Arabic', () {
      final c = makeContainer(deviceLocale: const Locale('ar'));
      addTearDown(c.dispose);
      expect(c.read(localeControllerProvider), const Locale('ar'));
      expect(c.read(languagePreferenceProvider), AppLanguagePreference.system);
    });

    test('2. Fresh install with English device (en) launches in English', () {
      final c = makeContainer(deviceLocale: const Locale('en'));
      addTearDown(c.dispose);
      expect(c.read(localeControllerProvider), const Locale('en'));
    });

    test('3. Fresh install with French device (fr) launches in English', () {
      final c = makeContainer(deviceLocale: const Locale('fr', 'FR'));
      addTearDown(c.dispose);
      expect(c.read(localeControllerProvider), const Locale('en'));
    });

    test('4. Fresh install with German device (de) launches in English', () {
      final c = makeContainer(deviceLocale: const Locale('de', 'DE'));
      addTearDown(c.dispose);
      expect(c.read(localeControllerProvider), const Locale('en'));
    });

    test('5. Fresh install with Arabic regional locale (ar-EG) launches in Arabic', () {
      final c = makeContainer(deviceLocale: const Locale('ar', 'EG'));
      addTearDown(c.dispose);
      expect(c.read(localeControllerProvider), const Locale('ar'));
    });

    test('6. Arabic device with manually selected English persists English', () async {
      final storage = FakeLocalStorage();
      final c1 = makeContainer(storage: storage, deviceLocale: const Locale('ar', 'EG'));
      await c1.read(localeControllerProvider.notifier).setLocale(const Locale('en'));
      c1.dispose();

      // Simulate restart on Arabic device
      final c2 = makeContainer(storage: storage, deviceLocale: const Locale('ar', 'EG'));
      addTearDown(c2.dispose);
      expect(c2.read(localeControllerProvider), const Locale('en'));
      expect(c2.read(languagePreferenceProvider), AppLanguagePreference.english);
    });

    test('7. English device with manually selected Arabic persists Arabic', () async {
      final storage = FakeLocalStorage();
      final c1 = makeContainer(storage: storage, deviceLocale: const Locale('en', 'US'));
      await c1.read(localeControllerProvider.notifier).setLocale(const Locale('ar'));
      c1.dispose();

      // Simulate restart on English device
      final c2 = makeContainer(storage: storage, deviceLocale: const Locale('en', 'US'));
      addTearDown(c2.dispose);
      expect(c2.read(localeControllerProvider), const Locale('ar'));
      expect(c2.read(languagePreferenceProvider), AppLanguagePreference.arabic);
    });

    test('8. Device language change while System Default updates active locale', () {
      final c = makeContainer(deviceLocale: const Locale('en'));
      addTearDown(c.dispose);
      expect(c.read(localeControllerProvider), const Locale('en'));

      c.read(localeControllerProvider.notifier).handleSystemLocaleChanged(const Locale('ar', 'SA'));
      expect(c.read(localeControllerProvider), const Locale('ar'));

      c.read(localeControllerProvider.notifier).handleSystemLocaleChanged(const Locale('fr'));
      expect(c.read(localeControllerProvider), const Locale('en'));
    });

    test('9. Device language change while manual preference exists preserves manual choice', () {
      final storage = FakeLocalStorage({StorageKeys.localeCode: 'en'});
      final c = makeContainer(storage: storage, deviceLocale: const Locale('en'));
      addTearDown(c.dispose);

      c.read(localeControllerProvider.notifier).handleSystemLocaleChanged(const Locale('ar', 'EG'));
      expect(c.read(localeControllerProvider), const Locale('en'));
      expect(c.read(languagePreferenceProvider), AppLanguagePreference.english);
    });
  });
}
