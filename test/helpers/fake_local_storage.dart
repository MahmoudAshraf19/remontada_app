import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remontada_app/app/app_providers.dart';
import 'package:remontada_app/bootstrap/environment.dart';
import 'package:remontada_app/core/services/notification_service.dart';
import 'package:remontada_app/core/storage/local_storage.dart';

/// In-memory [LocalStorage] test double for unit and widget tests.
class FakeLocalStorage implements LocalStorage {
  FakeLocalStorage([Map<String, Object>? initialValues]) {
    if (initialValues != null) {
      _store.addAll(initialValues);
    }
  }

  final Map<String, Object> _store = {};

  @override
  bool? getBool(String key) => _store[key] as bool?;

  @override
  String? getString(String key) => _store[key] as String?;

  @override
  Future<bool> remove(String key) async {
    _store.remove(key);
    return true;
  }

  @override
  Future<bool> setBool(String key, bool value) async {
    _store[key] = value;
    return true;
  }

  @override
  Future<bool> setString(String key, String value) async {
    _store[key] = value;
    return true;
  }

  @override
  Future<bool> clear() async {
    _store.clear();
    return true;
  }
}

/// Standard provider overrides for isolated widget and provider tests.
List<Override> createTestOverrides({
  LocalStorage? localStorage,
  EnvironmentConfig? environmentConfig,
}) {
  return [
    environmentConfigProvider.overrideWithValue(
      environmentConfig ??
          const EnvironmentConfig(
            environment: AppEnvironment.development,
            apiBaseUrl: 'https://test.remontada.app/v1',
            enableLogging: false,
            enableAnalytics: false,
            enableCrashReporting: false,
          ),
    ),
    localStorageProvider.overrideWithValue(localStorage ?? FakeLocalStorage()),
    notificationServiceProvider.overrideWithValue(
      const NoOpNotificationService(),
    ),
  ];
}
