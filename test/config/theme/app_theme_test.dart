import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:remontada_app/config/theme/app_colors.dart';
import 'package:remontada_app/config/theme/app_theme.dart';
import 'package:remontada_app/config/theme/theme_extensions.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('AppTheme', () {
    test('light theme preserves REMONTADA brand and surface tokens', () {
      final theme = AppTheme.light;
      final ext = theme.extension<RemontadaThemeExtension>();

      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.secondary, AppColors.secondary);
      expect(theme.colorScheme.error, AppColors.error);
      expect(theme.scaffoldBackgroundColor, AppColors.lightBackground);
      expect(theme.colorScheme.surface, AppColors.lightSurface);
      expect(ext?.background, AppColors.lightBackground);
      expect(ext?.surfaceHigh, AppColors.lightSurfaceHigh);
      expect(ext?.border, AppColors.lightBorder);
      expect(ext?.text, AppColors.lightText);
      expect(ext?.mutedText, AppColors.lightMutedText);
    });

    test('dark theme preserves REMONTADA brand and surface tokens', () {
      final theme = AppTheme.dark;
      final ext = theme.extension<RemontadaThemeExtension>();

      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.secondary, AppColors.secondary);
      expect(theme.colorScheme.error, AppColors.error);
      expect(theme.scaffoldBackgroundColor, AppColors.darkBackground);
      expect(theme.colorScheme.surface, AppColors.darkSurface);
      expect(ext?.background, AppColors.darkBackground);
      expect(ext?.surfaceHigh, AppColors.darkSurfaceHigh);
      expect(ext?.border, AppColors.darkBorder);
      expect(ext?.text, AppColors.darkText);
      expect(ext?.mutedText, AppColors.darkMutedText);
    });
  });
}
