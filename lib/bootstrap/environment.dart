/// Supported runtime environments for REMONTADA.
enum AppEnvironment {
  development,
  staging,
  production,
}

/// Centralized, immutable environment configuration.
///
/// Secrets must never be committed to source control; inject them at build
/// time via `--dart-define` or `--dart-define-from-file`.
class EnvironmentConfig {
  const EnvironmentConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.enableLogging,
    required this.enableAnalytics,
    required this.enableCrashReporting,
    this.supabaseUrl = '',
    this.supabaseAnonKey = '',
  });

  /// Resolves the active configuration from `--dart-define=ENV=...`.
  factory EnvironmentConfig.fromDartDefine() {
    const rawEnv = String.fromEnvironment('ENV', defaultValue: 'development');
    const apiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');
    const supabaseUrlOverride = String.fromEnvironment('SUPABASE_URL');
    const supabaseAnonKeyOverride = String.fromEnvironment('SUPABASE_ANON_KEY');
    final supabaseUrl = supabaseUrlOverride.isNotEmpty
        ? supabaseUrlOverride
        : 'https://qlwhfwvayhwenbcyoulo.supabase.co';
    final supabaseAnonKey = supabaseAnonKeyOverride.isNotEmpty
        ? supabaseAnonKeyOverride
        : 'sb_publishable_Vqv3jqouozjrj473PoPn0g_m3IvlK38';

    final environment = switch (rawEnv.toLowerCase()) {
      'production' || 'prod' => AppEnvironment.production,
      'staging' || 'stg' => AppEnvironment.staging,
      _ => AppEnvironment.development,
    };

    return switch (environment) {
      AppEnvironment.development => EnvironmentConfig(
          environment: AppEnvironment.development,
          apiBaseUrl: apiBaseUrlOverride.isNotEmpty
              ? apiBaseUrlOverride
              : 'https://dev-api.remontada.app/v1',
          enableLogging: true,
          enableAnalytics: false,
          enableCrashReporting: false,
          supabaseUrl: supabaseUrl,
          supabaseAnonKey: supabaseAnonKey,
        ),
      AppEnvironment.staging => EnvironmentConfig(
          environment: AppEnvironment.staging,
          apiBaseUrl: apiBaseUrlOverride.isNotEmpty
              ? apiBaseUrlOverride
              : 'https://staging-api.remontada.app/v1',
          enableLogging: true,
          enableAnalytics: true,
          enableCrashReporting: true,
          supabaseUrl: supabaseUrl,
          supabaseAnonKey: supabaseAnonKey,
        ),
      AppEnvironment.production => EnvironmentConfig(
          environment: AppEnvironment.production,
          apiBaseUrl: apiBaseUrlOverride.isNotEmpty
              ? apiBaseUrlOverride
              : 'https://api.remontada.app/v1',
          enableLogging: false,
          enableAnalytics: true,
          enableCrashReporting: true,
          supabaseUrl: supabaseUrl,
          supabaseAnonKey: supabaseAnonKey,
        ),
    };
  }

  final AppEnvironment environment;
  final String apiBaseUrl;
  final bool enableLogging;
  final bool enableAnalytics;
  final bool enableCrashReporting;
  final String supabaseUrl;
  final String supabaseAnonKey;

  bool get isDevelopment => environment == AppEnvironment.development;
  bool get isStaging => environment == AppEnvironment.staging;
  bool get isProduction => environment == AppEnvironment.production;
}
