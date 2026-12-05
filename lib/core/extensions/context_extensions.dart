import 'package:flutter/material.dart';

import '../../config/theme/theme_extensions.dart';
import '../../l10n/app_localizations.dart';

/// Convenience [BuildContext] accessors for theme, localization, and layout.
extension ContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;
  RemontadaThemeExtension get appColors =>
      theme.extension<RemontadaThemeExtension>()!;
  bool get isDarkMode => theme.brightness == Brightness.dark;

  AppLocalizations get l10n => AppLocalizations.of(this);
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;

  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get screenSize => mediaQuery.size;
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;
}
