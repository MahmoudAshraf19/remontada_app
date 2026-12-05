import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Custom semantic theme tokens exposed via `Theme.of(context).extension`.
@immutable
class RemontadaThemeExtension extends ThemeExtension<RemontadaThemeExtension> {
  const RemontadaThemeExtension({
    required this.background,
    required this.surface,
    required this.surfaceHigh,
    required this.border,
    required this.text,
    required this.mutedText,
    required this.disabled,
    required this.gold,
    required this.primaryDark,
  });

  final Color background;
  final Color surface;
  final Color surfaceHigh;
  final Color border;
  final Color text;
  final Color mutedText;
  final Color disabled;
  final Color gold;
  final Color primaryDark;

  static const light = RemontadaThemeExtension(
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    surfaceHigh: AppColors.lightSurfaceHigh,
    border: AppColors.lightBorder,
    text: AppColors.lightText,
    mutedText: AppColors.lightMutedText,
    disabled: AppColors.lightDisabled,
    gold: AppColors.gold,
    primaryDark: AppColors.primaryDark,
  );

  static const dark = RemontadaThemeExtension(
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    surfaceHigh: AppColors.darkSurfaceHigh,
    border: AppColors.darkBorder,
    text: AppColors.darkText,
    mutedText: AppColors.darkMutedText,
    disabled: AppColors.darkDisabled,
    gold: AppColors.gold,
    primaryDark: AppColors.primaryDark,
  );

  @override
  RemontadaThemeExtension copyWith({
    Color? background,
    Color? surface,
    Color? surfaceHigh,
    Color? border,
    Color? text,
    Color? mutedText,
    Color? disabled,
    Color? gold,
    Color? primaryDark,
  }) {
    return RemontadaThemeExtension(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceHigh: surfaceHigh ?? this.surfaceHigh,
      border: border ?? this.border,
      text: text ?? this.text,
      mutedText: mutedText ?? this.mutedText,
      disabled: disabled ?? this.disabled,
      gold: gold ?? this.gold,
      primaryDark: primaryDark ?? this.primaryDark,
    );
  }

  @override
  RemontadaThemeExtension lerp(
    covariant ThemeExtension<RemontadaThemeExtension>? other,
    double t,
  ) {
    if (other is! RemontadaThemeExtension) return this;
    return RemontadaThemeExtension(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceHigh: Color.lerp(surfaceHigh, other.surfaceHigh, t)!,
      border: Color.lerp(border, other.border, t)!,
      text: Color.lerp(text, other.text, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      disabled: Color.lerp(disabled, other.disabled, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
    );
  }
}
