import 'dart:convert';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/storage/local_storage.dart';
import '../../domain/entities/onboarding_config.dart';

/// Local cache for offline onboarding resilience and versioned completion.
abstract interface class OnboardingLocalDataSource {
  OnboardingConfig? getCachedConfig();
  Future<void> cacheConfig(OnboardingConfig config);
  int getCompletedVersion();
  Future<void> saveCompletedVersion(int version);
}

class LocalOnboardingDataSource implements OnboardingLocalDataSource {
  LocalOnboardingDataSource(this._storage);

  final LocalStorage _storage;

  @override
  OnboardingConfig? getCachedConfig() {
    final raw = _storage.getString(StorageKeys.onboardingCachedConfig);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return OnboardingConfig.fromJson(decoded);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> cacheConfig(OnboardingConfig config) async {
    await _storage.setString(
      StorageKeys.onboardingCachedConfig,
      jsonEncode(config.toJson()),
    );
  }

  @override
  int getCompletedVersion() {
    final raw = _storage.getString(StorageKeys.onboardingCompletedVersion);
    if (raw != null) {
      return int.tryParse(raw) ?? 0;
    }
    final legacyCompleted = _storage.getBool(StorageKeys.onboardingCompleted);
    return legacyCompleted == true ? 1 : 0;
  }

  @override
  Future<void> saveCompletedVersion(int version) async {
    await _storage.setString(
      StorageKeys.onboardingCompletedVersion,
      version.toString(),
    );
    await _storage.setBool(StorageKeys.onboardingCompleted, true);
  }
}
