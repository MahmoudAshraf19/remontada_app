import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../app/app.dart';
import '../core/utils/logger.dart';
import '../firebase_options.dart';
import 'dependency_injection.dart';
import 'environment.dart';

/// Coordinates application startup before mounting the widget tree.
abstract final class AppBootstrap {
  static bool _backendInitialized = false;

  static Future<void> run({EnvironmentConfig? environmentConfig}) async {
    final binding = WidgetsFlutterBinding.ensureInitialized();
    FlutterNativeSplash.preserve(widgetsBinding: binding);

    final config = environmentConfig ?? EnvironmentConfig.fromDartDefine();
    AppLogger.configure(enabled: config.enableLogging);
    AppLogger.info('Bootstrapping REMONTADA (${config.environment.name})');

    final bootstrap = await DependencyInjection.initialize(
      environmentConfig: config,
    );

    runApp(
      DevicePreview(
        // Only for web debugging — never in a release build.
        enabled: kDebugMode && kIsWeb,
        builder: (context) => ProviderScope(
          overrides: bootstrap.toProviderOverrides(),
          child: const RemontadaApp(),
        ),
      ),
    );
  }

  /// Initializes Firebase and Supabase during the animated splash screen.
  static Future<void> initializeBackendServices(EnvironmentConfig config) async {
    if (_backendInitialized) return;
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      if (config.supabaseUrl.isNotEmpty && config.supabaseAnonKey.isNotEmpty) {
        await Supabase.initialize(
          url: config.supabaseUrl,
          anonKey: config.supabaseAnonKey,
        );
      } else {
        AppLogger.warning(
          'Supabase not initialized: pass --dart-define=SUPABASE_ANON_KEY=... at launch.',
        );
      }
      _backendInitialized = true;
    } catch (error, stackTrace) {
      AppLogger.error(
        'Backend initialization failed during splash',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
