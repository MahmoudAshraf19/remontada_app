import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_providers.dart';
import '../../data/datasources/onboarding_local_datasource.dart';
import '../../data/datasources/onboarding_remote_datasource.dart';
import '../../data/repositories/onboarding_repository_impl.dart';
import '../../domain/entities/onboarding_config.dart';
import '../../domain/repositories/onboarding_repository.dart';

final onboardingRemoteDataSourceProvider =
    Provider<OnboardingRemoteDataSource>((ref) {
  return FirestoreOnboardingRemoteDataSource();
});

final onboardingLocalDataSourceProvider =
    Provider<OnboardingLocalDataSource>((ref) {
  return LocalOnboardingDataSource(ref.watch(localStorageProvider));
});

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  return OnboardingRepositoryImpl(
    remote: ref.watch(onboardingRemoteDataSourceProvider),
    local: ref.watch(onboardingLocalDataSourceProvider),
  );
});

/// Holds the active published onboarding config when it should be displayed,
/// or `null` when onboarding is disabled, empty, or already completed.
final activeOnboardingProvider =
    FutureProvider<OnboardingConfig?>((ref) async {
  final repo = ref.watch(onboardingRepositoryProvider);
  final config = await repo.getPublishedOnboarding();
  if (!repo.shouldDisplayOnboarding(config)) {
    return null;
  }
  return config;
});
