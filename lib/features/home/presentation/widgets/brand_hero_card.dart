import 'package:flutter/material.dart';

import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_shadows.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/currency_utils.dart';

/// Hero card showcasing the REMONTADA brand identity and sample pitch preview.
class BrandHeroCard extends StatelessWidget {
  const BrandHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final colorScheme = context.colorScheme;
    final localeCode = Localizations.localeOf(context).languageCode;
    final formattedPrice = CurrencyUtils.formatPrice(450, locale: localeCode);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.xlBorder,
        border: Border.all(color: colors.border),
        boxShadow: AppShadows.card(isDark: context.isDarkMode),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs + 2,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.14),
                  borderRadius: AppRadius.pillBorder,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.sports_soccer_rounded,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      l10n.statusReady,
                      style: context.textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Icon(
                Icons.star_rounded,
                size: 18,
                color: colors.gold,
              ),
              const SizedBox(width: AppSpacing.xxs),
              Text('4.9', style: context.textTheme.labelMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.welcomeHeadline,
            style: context.textTheme.displaySmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.welcomeSubtitle,
            style: context.textTheme.bodyMedium?.copyWith(
              color: colors.mutedText,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.surfaceHigh,
              borderRadius: AppRadius.lgBorder,
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: AppRadius.mdBorder,
                  ),
                  child: Icon(
                    Icons.stadium_rounded,
                    color: colorScheme.onPrimary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.samplePitchTitle,
                        style: context.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        l10n.samplePitchLocation,
                        style: context.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  l10n.samplePitchPrice(formattedPrice),
                  style: context.textTheme.labelLarge?.copyWith(
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
