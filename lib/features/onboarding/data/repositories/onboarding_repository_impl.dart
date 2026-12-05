import '../../../../core/utils/logger.dart';
import '../../domain/entities/onboarding_config.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../datasources/onboarding_local_datasource.dart';
import '../datasources/onboarding_remote_datasource.dart';

/// Repository combining Firestore published snapshots with offline local caching.
class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl({
    required OnboardingRemoteDataSource remote,
    required OnboardingLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final OnboardingRemoteDataSource _remote;
  final OnboardingLocalDataSource _local;

  @override
  Future<OnboardingConfig?> getPublishedOnboarding() async {
    try {
      final remoteConfig = await _remote.fetchPublishedConfig();
      if (remoteConfig != null) {
        await _local.cacheConfig(remoteConfig);
        return remoteConfig;
      }
    } catch (error) {
      AppLogger.warning('Using cached onboarding (remote unavailable): $error');
    }
    return _local.getCachedConfig();
  }

  @override
  int getCompletedVersion() => _local.getCompletedVersion();

  @override
  Future<void> markVersionCompleted(int version) {
    return _local.saveCompletedVersion(version);
  }

  @override
  bool shouldDisplayOnboarding(OnboardingConfig? config) {
    if (config == null) return false;
    if (!config.isEnabled) return false;
    if (config.currentVersion <= 0) return false;
    if (config.screens.isEmpty) return false;

    final completedVersion = getCompletedVersion();
    if (config.versionPolicy == 'first_time_only') {
      return completedVersion == 0;
    }
    return completedVersion < config.currentVersion;
  }
}
