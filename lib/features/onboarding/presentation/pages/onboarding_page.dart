import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_routes.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../core/helpers/responsive_helper.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../domain/entities/onboarding_config.dart';
import '../providers/onboarding_providers.dart';
import '../widgets/onboarding_ambient_background.dart';
import '../widgets/onboarding_bottom_dock.dart';
import '../widgets/onboarding_slide_content.dart';
import '../widgets/onboarding_top_bar.dart';

/// Dynamic, Firestore-driven onboarding flow with Clean Architecture modular widgets,
/// parallax motion, offline cache, RTL/LTR support, and Light/Dark adaptation.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final PageController _pageController = PageController();
  double _pageOffset = 0;
  int _currentIndex = 0;
  bool _completing = false;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_pageController.hasClients) return;
    final page = _pageController.page;
    if (page != null && mounted) {
      setState(() => _pageOffset = page);
    }
  }

  @override
  void dispose() {
    _pageController.removeListener(_onScroll);
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding(
    OnboardingConfig config, {
    String destination = 'login',
  }) async {
    if (_completing) return;
    setState(() => _completing = true);
    await ref
        .read(onboardingRepositoryProvider)
        .markVersionCompleted(config.currentVersion);
    if (!mounted) return;

    final targetRoute = switch (destination) {
      'login' => AppRoutes.login,
      'discovery' => AppRoutes.discovery,
      _ => AppRoutes.home,
    };
    context.goNamed(targetRoute);
  }

  void _animateToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final asyncConfig = ref.watch(activeOnboardingProvider);

    return asyncConfig.when(
      loading: () => const Scaffold(body: AppLoadingIndicator()),
      error: (_, _) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.goNamed(AppRoutes.home);
        });
        return const Scaffold(body: AppLoadingIndicator());
      },
      data: (config) {
        if (config == null || config.screens.isEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) context.goNamed(AppRoutes.home);
          });
          return const Scaffold(body: AppLoadingIndicator());
        }

        final screens = config.screens;
        final safeIndex = _currentIndex.clamp(0, screens.length - 1);
        final current = screens[safeIndex];
        final isLast = safeIndex >= screens.length - 1;
        final langCode = Localizations.localeOf(context).languageCode;

        return Scaffold(
          body: Stack(
            children: [
              const OnboardingAmbientBackground(),
              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: ResponsiveHelper.isMobile(context) ? 480 : 600,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.md,
                      ),
                      child: Column(
                        children: [
                          OnboardingTopBar(
                            currentIndex: safeIndex,
                            totalCount: screens.length,
                            showSkip: config.skipAllowed &&
                                current.navigation.showSkip &&
                                !isLast,
                            skipLabel:
                                current.navigation.skipLabel.resolve(langCode),
                            isCompleting: _completing,
                            onSkip: () => _finishOnboarding(config),
                          ),
                          Expanded(
                            child: PageView.builder(
                              controller: _pageController,
                              itemCount: screens.length,
                              onPageChanged: (idx) {
                                setState(() => _currentIndex = idx);
                              },
                              itemBuilder: (context, index) {
                                final delta =
                                    (_pageOffset - index).clamp(-1.0, 1.0);
                                return OnboardingSlideContent(
                                  screen: screens[index],
                                  langCode: langCode,
                                  delta: delta,
                                  onCtaPressed: (dest) => _finishOnboarding(
                                    config,
                                    destination: dest,
                                  ),
                                );
                              },
                            ),
                          ),
                          OnboardingBottomDock(
                            currentIndex: safeIndex,
                            totalCount: screens.length,
                            showProgress: config.showProgress &&
                                current.navigation.showProgress,
                            showPrevious: current.navigation.showPrevious,
                            actionLabel: isLast
                                ? current.navigation.finalLabel
                                    .resolve(langCode)
                                : current.navigation.nextLabel
                                    .resolve(langCode),
                            isLast: isLast,
                            isCompleting: _completing,
                            onSelectPage: _animateToPage,
                            onPrevious: () => _animateToPage(safeIndex - 1),
                            onNextOrFinish: () {
                              if (isLast) {
                                _finishOnboarding(config);
                              } else {
                                _animateToPage(safeIndex + 1);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
