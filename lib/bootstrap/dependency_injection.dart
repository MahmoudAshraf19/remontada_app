import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/app_providers.dart';
import '../core/services/notification_service.dart';
import '../core/storage/local_storage.dart';
import 'environment.dart';

/// Holds initialized dependencies required before `runApp`.
class BootstrapResult {
  const BootstrapResult({
    required this.environmentConfig,
    required this.localStorage,
    required this.notificationService,
  });

  final EnvironmentConfig environmentConfig;
  final LocalStorage localStorage;
  final NotificationService notificationService;

  List<Override> toProviderOverrides() {
    return [
      environmentConfigProvider.overrideWithValue(environmentConfig),
      localStorageProvider.overrideWithValue(localStorage),
      notificationServiceProvider.overrideWithValue(notificationService),
    ];
  }
}

/// Resolves and initializes core dependencies in a testable manner.
abstract final class DependencyInjection {
  static Future<BootstrapResult> initialize({
    EnvironmentConfig? environmentConfig,
    LocalStorage? localStorage,
    NotificationService? notificationService,
  }) async {
    final config = environmentConfig ?? EnvironmentConfig.fromDartDefine();
    final resolvedStorage = localStorage ??
        SharedPrefsLocalStorage(await SharedPreferences.getInstance());
    final resolvedNotifications =
        notificationService ?? const NoOpNotificationService();

    await resolvedNotifications.initialize();

    return BootstrapResult(
      environmentConfig: config,
      localStorage: resolvedStorage,
      notificationService: resolvedNotifications,
    );
  }
}
