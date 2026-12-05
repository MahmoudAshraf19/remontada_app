import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:remontada_app/app/app_routes.dart';
import 'package:remontada_app/config/localization/app_localizations.dart';
import 'package:remontada_app/config/routing/router_config.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('unknown route renders localized 404 fallback', (tester) async {
    final router = RouterConfigBuilder.build(
      isAuthenticated: () => false,
      initialLocation: '/does-not-exist',
    );

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        supportedLocales: AppLocalizationConfig.supportedLocales,
        localizationsDelegates: AppLocalizationConfig.localizationsDelegates,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Page Not Found'), findsOneWidget);
    expect(find.text('Back to Home'), findsOneWidget);
  });

  test('protected routes redirect to home when unauthenticated', () {
    final router = RouterConfigBuilder.build(
      isAuthenticated: () => false,
      initialLocation: AppRoutes.bookingsPath,
    );

    expect(router.routeInformationProvider.value.uri.path, AppRoutes.homePath);
  });
}
