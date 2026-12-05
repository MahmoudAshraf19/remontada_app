import 'package:flutter/material.dart';

/// Source-of-truth color palette for the REMONTADA design system.
abstract final class AppColors {
  // Brand Colors
  static const Color primary = Color(0xFF16A34A);
  static const Color primaryDark = Color(0xFF15803D);
  static const Color secondary = Color(0xFF7C5CFF);
  static const Color gold = Color(0xFFFFC83D);
  static const Color error = Color(0xFFFF4D6D);

  // Semantic aliases
  static const Color success = primary;
  static const Color warning = gold;

  // Dark Theme Palette
  static const Color darkBackground = Color(0xFF0B1020);
  static const Color darkSurface = Color(0xFF151C33);
  static const Color darkSurfaceHigh = Color(0xFF1E2745);
  static const Color darkBorder = Color(0xFF2A3454);
  static const Color darkText = Color(0xFFF4F7FF);
  static const Color darkMutedText = Color(0xFF8A94B2);
  static const Color darkDisabled = Color(0xFF4A5472);

  // Light Theme Palette
  static const Color lightBackground = Color(0xFFF4F7FF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceHigh = Color(0xFFEAEFFA);
  static const Color lightBorder = Color(0xFFDDE3F0);
  static const Color lightText = Color(0xFF0B1020);
  static const Color lightMutedText = Color(0xFF5B6580);
  static const Color lightDisabled = Color(0xFFA8B0C5);

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);
}
