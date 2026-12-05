import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/localization/app_localizations.dart';
import '../config/localization/locale_provider.dart';
import '../config/localization/supported_locales.dart';
import '../config/theme/app_theme.dart';
import '../config/theme/theme_provider.dart';
import '../core/constants/app_constants.dart';
import 'app_router.dart';

/// Root widget of the REMONTADA application.
///
/// Observes OS/browser locale changes so System Default language mode
/// stays synchronized without overwriting manual user preferences.
class RemontadaApp extends ConsumerStatefulWidget {
  const RemontadaApp({super.key});

  @override
  ConsumerState<RemontadaApp> createState() => _RemontadaAppState();
}

class _RemontadaAppState extends ConsumerState<RemontadaApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    final primary = locales != null && locales.isNotEmpty ? locales.first : null;
    ref
        .read(localeControllerProvider.notifier)
        .handleSystemLocaleChanged(primary);
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeControllerProvider);
    final locale = ref.watch(localeControllerProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: (kDebugMode && kIsWeb)
          ? (DevicePreview.locale(context) ?? locale)
          : locale,
      builder: (kDebugMode && kIsWeb) ? DevicePreview.appBuilder : null,
      supportedLocales: AppLocalizationConfig.supportedLocales,
      localizationsDelegates: AppLocalizationConfig.localizationsDelegates,
      localeResolutionCallback: SupportedLocales.localeResolutionCallback,
      routerConfig: router,
    );
  }
}
