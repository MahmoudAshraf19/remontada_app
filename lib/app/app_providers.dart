import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../bootstrap/environment.dart';
import '../config/localization/locale_provider.dart';
import '../core/network/api_client.dart';
import '../core/network/network_info.dart';
import '../core/network/supabase_function_client.dart';
import '../core/services/location_service.dart';
import '../core/services/notification_service.dart';
import '../core/services/permission_service.dart';
import '../core/storage/local_storage.dart';
import '../core/storage/secure_storage.dart';

/// Active environment configuration; overridden in [AppBootstrap] or tests.
final environmentConfigProvider = Provider<EnvironmentConfig>((ref) {
  return EnvironmentConfig.fromDartDefine();
});

/// Persistent non-sensitive storage; overridden during bootstrap and in tests.
final localStorageProvider = Provider<LocalStorage>((ref) {
  throw UnimplementedError(
    'localStorageProvider must be overridden during AppBootstrap.',
  );
});

/// Encrypted credential storage.
final secureStorageProvider = Provider<SecureStorage>((ref) {
  return FlutterSecureStorageImpl();
});

/// Device connectivity monitor.
final networkInfoProvider = Provider<NetworkInfo>((ref) {
  return NetworkInfoImpl(Connectivity());
});

/// Shared HTTP client configured with auth and locale headers.
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    config: ref.watch(environmentConfigProvider),
    secureStorage: ref.watch(secureStorageProvider),
    getLocaleCode: () => ref.read(localeControllerProvider).languageCode,
  );
});

/// Client for invoking Supabase Edge Functions with Firebase ID tokens.
final supabaseFunctionClientProvider = Provider<SupabaseFunctionClient>((ref) {
  return SupabaseFunctionClient(
    config: ref.watch(environmentConfigProvider),
  );
});

/// Geolocation service abstraction.
final locationServiceProvider = Provider<LocationService>((ref) {
  return GeolocatorLocationService();
});

/// Notification service abstraction.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return const NoOpNotificationService();
});

/// Runtime permissions service abstraction.
final permissionServiceProvider = Provider<PermissionService>((ref) {
  return AppPermissionService();
});

/// Authentication status placeholder used by router guards until auth is built.
final isAuthenticatedProvider = StateProvider<bool>((ref) => false);
