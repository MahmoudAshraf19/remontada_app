import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_providers.dart';
import '../../app/app_routes.dart';
import '../../bootstrap/app_bootstrap.dart';
import '../../bootstrap/environment.dart';
import '../../core/extensions/context_extensions.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/home/presentation/pages/starter_home_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/onboarding/presentation/providers/onboarding_providers.dart';
import '../../features/splash/presentation/pages/splash_screen.dart';
import '../../shared/components/app_buttons.dart';

/// Builds the centralized [GoRouter] instance with route guards and error handling.
abstract final class RouterConfigBuilder {
  static const Set<String> _protectedPaths = {
    AppRoutes.bookingsPath,
    AppRoutes.profilePath,
  };

  static GoRouter build({
    required bool Function() isAuthenticated,
    EnvironmentConfig? environmentConfig,
    String initialLocation = AppRoutes.splashPath,
  }) {
    final config = environmentConfig ?? EnvironmentConfig.fromDartDefine();
    return GoRouter(
      initialLocation: initialLocation,
      debugLogDiagnostics: false,
      redirect: (context, state) {
        final loggedIn = isAuthenticated();
        final path = state.uri.path;

        if (!loggedIn && _protectedPaths.contains(path)) {
          return AppRoutes.loginPath;
        }
        return null;
      },
      routes: [
        GoRoute(
          name: AppRoutes.splash,
          path: AppRoutes.splashPath,
          builder: (context, state) => _SplashRouteWrapper(config: config),
        ),
        GoRoute(
          name: AppRoutes.onboarding,
          path: AppRoutes.onboardingPath,
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            transitionDuration: const Duration(milliseconds: 450),
            child: const OnboardingPage(),
            transitionsBuilder: (_, animation, _, child) => FadeTransition(
              opacity: animation,
              child: child,
            ),
          ),
        ),
        GoRoute(
          name: AppRoutes.login,
          path: AppRoutes.loginPath,
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            transitionDuration: const Duration(milliseconds: 400),
            child: const LoginPage(),
            transitionsBuilder: (_, animation, _, child) => FadeTransition(
              opacity: animation,
              child: child,
            ),
          ),
        ),
        GoRoute(
          name: AppRoutes.home,
          path: AppRoutes.homePath,
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            transitionDuration: const Duration(milliseconds: 500),
            child: const StarterHomePage(),
            transitionsBuilder: (_, animation, _, child) => FadeTransition(
              opacity: animation,
              child: child,
            ),
          ),
        ),
      ],
      errorBuilder: (context, state) => _NotFoundPage(
        location: state.uri.toString(),
      ),
    );
  }
}

class _SplashRouteWrapper extends ConsumerWidget {
  const _SplashRouteWrapper({required this.config});

  final EnvironmentConfig config;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RemontadaSplash(
      initTasks: () async {
        await AppBootstrap.initializeBackendServices(config);
        final currentUser = FirebaseAuth.instance.currentUser;
        ref.read(isAuthenticatedProvider.notifier).state = currentUser != null;
        // Pre-warm onboarding config during splash animation so transition is instant.
        await ref.read(activeOnboardingProvider.future);
      },
      onFinished: () {
        final activeOnboarding =
            ref.read(activeOnboardingProvider).valueOrNull;
        if (activeOnboarding != null && activeOnboarding.screens.isNotEmpty) {
          context.goNamed(AppRoutes.onboarding);
        } else if (!ref.read(isAuthenticatedProvider)) {
          context.goNamed(AppRoutes.login);
        } else {
          context.goNamed(AppRoutes.home);
        }
      },
    );
  }
}

class _NotFoundPage extends StatelessWidget {
  const _NotFoundPage({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.sports_soccer_outlined,
                  size: 56,
                  color: context.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.notFoundTitle,
                  style: context.textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  '${l10n.notFoundMessage}\n($location)',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.appColors.mutedText,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                AppPrimaryButton(
                  label: l10n.goHome,
                  onPressed: () => context.goNamed(AppRoutes.home),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
