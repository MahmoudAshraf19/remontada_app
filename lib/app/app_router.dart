import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config/routing/router_config.dart';
import 'app_providers.dart';

/// Provides the application's [GoRouter] wired to reactive auth state.
final appRouterProvider = Provider<GoRouter>((ref) {
  return RouterConfigBuilder.build(
    isAuthenticated: () => ref.read(isAuthenticatedProvider),
    environmentConfig: ref.read(environmentConfigProvider),
  );
});
