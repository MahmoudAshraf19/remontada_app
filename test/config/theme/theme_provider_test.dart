import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remontada_app/config/theme/theme_provider.dart';
import 'package:remontada_app/core/constants/storage_keys.dart';

import '../../helpers/fake_local_storage.dart';

void main() {
  group('ThemeModeController', () {
    test('defaults to ThemeMode.system when no preference is stored', () {
      final container = ProviderContainer(
        overrides: createTestOverrides(),
      );
      addTearDown(container.dispose);

      expect(container.read(themeModeControllerProvider), ThemeMode.system);
    });

    test('restores persisted dark theme mode on startup', () {
      final storage = FakeLocalStorage({StorageKeys.themeMode: 'dark'});
      final container = ProviderContainer(
        overrides: createTestOverrides(localStorage: storage),
      );
      addTearDown(container.dispose);

      expect(container.read(themeModeControllerProvider), ThemeMode.dark);
    });

    test('updates state and persists when setThemeMode is called', () async {
      final storage = FakeLocalStorage();
      final container = ProviderContainer(
        overrides: createTestOverrides(localStorage: storage),
      );
      addTearDown(container.dispose);

      await container
          .read(themeModeControllerProvider.notifier)
          .setThemeMode(ThemeMode.light);

      expect(container.read(themeModeControllerProvider), ThemeMode.light);
      expect(storage.getString(StorageKeys.themeMode), 'light');
    });
  });
}
