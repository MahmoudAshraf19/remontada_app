import 'package:flutter_test/flutter_test.dart';
import 'package:remontada_app/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:remontada_app/features/onboarding/data/datasources/onboarding_remote_datasource.dart';
import 'package:remontada_app/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:remontada_app/features/onboarding/domain/entities/onboarding_config.dart';

import '../../helpers/fake_local_storage.dart';

class _FakeRemote implements OnboardingRemoteDataSource {
  _FakeRemote({this.config, this.shouldThrow = false});

  final OnboardingConfig? config;
  final bool shouldThrow;

  @override
  Future<OnboardingConfig?> fetchPublishedConfig() async {
    if (shouldThrow) throw Exception('offline');
    return config;
  }
}

OnboardingConfig _sampleConfig({
  bool isEnabled = true,
  int version = 1,
  String policy = 'new_version',
  int screenCount = 2,
}) {
  return OnboardingConfig(
    isEnabled: isEnabled,
    currentVersion: version,
    skipAllowed: true,
    showProgress: true,
    versionPolicy: policy,
    screens: List.generate(
      screenCount,
      (i) => OnboardingScreenEntity(
        id: 's$i',
        title: LocalizedText(ar: 'عنوان $i', en: 'Title $i'),
        description: LocalizedText(ar: 'وصف $i', en: 'Description $i'),
        visual: const OnboardingVisual(type: 'icon', icon: 'stadium'),
        navigation: const OnboardingNavigationConfig(
          showSkip: true,
          showPrevious: true,
          showProgress: true,
          nextLabel: LocalizedText(ar: 'التالي', en: 'Next'),
          skipLabel: LocalizedText(ar: 'تخطي', en: 'Skip'),
          finalLabel: LocalizedText(ar: 'ابدأ', en: 'Get Started'),
        ),
        cta: const OnboardingCtaConfig(
          enabled: false,
          label: LocalizedText(ar: '', en: ''),
          destination: 'home',
        ),
        order: i + 1,
      ),
    ),
  );
}

void main() {
  group('OnboardingRepositoryImpl', () {
    test('caches remote config and falls back to cache when offline', () async {
      final local = LocalOnboardingDataSource(FakeLocalStorage());
      final onlineRepo = OnboardingRepositoryImpl(
        remote: _FakeRemote(config: _sampleConfig(version: 2)),
        local: local,
      );

      final fetched = await onlineRepo.getPublishedOnboarding();
      expect(fetched?.currentVersion, 2);

      final offlineRepo = OnboardingRepositoryImpl(
        remote: _FakeRemote(shouldThrow: true),
        local: local,
      );
      final cached = await offlineRepo.getPublishedOnboarding();
      expect(cached?.currentVersion, 2);
      expect(cached?.screens.length, 2);
    });

    test('bypasses onboarding when disabled or empty', () {
      final local = LocalOnboardingDataSource(FakeLocalStorage());
      final repo = OnboardingRepositoryImpl(
        remote: _FakeRemote(),
        local: local,
      );

      expect(repo.shouldDisplayOnboarding(_sampleConfig(isEnabled: false)), isFalse);
      expect(repo.shouldDisplayOnboarding(_sampleConfig(screenCount: 0)), isFalse);
    });

    test('new_version policy shows onboarding again when version increments', () async {
      final local = LocalOnboardingDataSource(FakeLocalStorage());
      final repo = OnboardingRepositoryImpl(
        remote: _FakeRemote(),
        local: local,
      );

      final v1 = _sampleConfig(version: 1, policy: 'new_version');
      expect(repo.shouldDisplayOnboarding(v1), isTrue);

      await repo.markVersionCompleted(1);
      expect(repo.shouldDisplayOnboarding(v1), isFalse);

      final v2 = _sampleConfig(version: 2, policy: 'new_version');
      expect(repo.shouldDisplayOnboarding(v2), isTrue);
    });

    test('first_time_only policy does not re-show after completion', () async {
      final local = LocalOnboardingDataSource(FakeLocalStorage());
      final repo = OnboardingRepositoryImpl(
        remote: _FakeRemote(),
        local: local,
      );

      await repo.markVersionCompleted(1);
      final v2 = _sampleConfig(version: 2, policy: 'first_time_only');
      expect(repo.shouldDisplayOnboarding(v2), isFalse);
    });

    test('LocalizedText resolves Arabic, English, and falls back to English', () {
      const text = LocalizedText(ar: 'مرحبا', en: 'Hello');
      expect(text.resolve('ar'), 'مرحبا');
      expect(text.resolve('en'), 'Hello');
      expect(text.resolve('fr'), 'Hello');
    });
  });
}
