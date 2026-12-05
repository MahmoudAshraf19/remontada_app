import '../entities/onboarding_config.dart';

/// Contract for fetching published onboarding and tracking completion.
abstract interface class OnboardingRepository {
  Future<OnboardingConfig?> getPublishedOnboarding();
  int getCompletedVersion();
  Future<void> markVersionCompleted(int version);
  bool shouldDisplayOnboarding(OnboardingConfig? config);
}
