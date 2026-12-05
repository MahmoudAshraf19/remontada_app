import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Elevation shadows tuned for both light and dark surfaces.
abstract final class AppShadows {
  static List<BoxShadow> card({required bool isDark}) {
    if (isDark) {
      return [
        BoxShadow(
          color: AppColors.black.withValues(alpha: 0.32),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];
    }
    return [
      BoxShadow(
        color: AppColors.lightText.withValues(alpha: 0.06),
        blurRadius: 16,
        offset: const Offset(0, 6),
      ),
    ];
  }

  static List<BoxShadow> elevated({required bool isDark}) {
    if (isDark) {
      return [
        BoxShadow(
          color: AppColors.black.withValues(alpha: 0.45),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];
    }
    return [
      BoxShadow(
        color: AppColors.lightText.withValues(alpha: 0.1),
        blurRadius: 24,
        offset: const Offset(0, 10),
      ),
    ];
  }
}
