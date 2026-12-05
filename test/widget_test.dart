import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:remontada_app/app/app.dart';
import 'package:remontada_app/app/app_router.dart';
import 'package:remontada_app/app/app_routes.dart';
import 'package:remontada_app/config/routing/router_config.dart';

import 'helpers/fake_local_storage.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('RemontadaApp boots and switches theme and language', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...createTestOverrides(),
          appRouterProvider.overrideWith(
            (ref) => RouterConfigBuilder.build(
              isAuthenticated: () => false,
              initialLocation: AppRoutes.homePath,
            ),
          ),
        ],
        child: const RemontadaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('REMONTADA'), findsOneWidget);
    expect(find.text('Play Your Next Match'), findsOneWidget);

    // Switch to Dark Mode
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    final scaffoldContext = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(scaffoldContext).brightness, Brightness.dark);

    // Switch to Arabic (RTL)
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('ريمونتادا'), findsOneWidget);
    expect(find.text('العب مباراتك القادمة'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(Scaffold).first)),
      TextDirection.rtl,
    );
  });
}
