import 'package:flutter/material.dart';

import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';

/// Top bar displaying the Remontada brand mark, step counter pill, and Skip action.
class OnboardingTopBar extends StatelessWidget {
  const OnboardingTopBar({
    super.key,
    required this.currentIndex,
    required this.totalCount,
    required this.showSkip,
    required this.skipLabel,
    required this.isCompleting,
    required this.onSkip,
  });

  final int currentIndex;
  final int totalCount;
  final bool showSkip;
  final String skipLabel;
  final bool isCompleting;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final primary = context.colorScheme.primary;
    final isSingle = totalCount <= 1;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: primary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              context.l10n.appName,
              style: context.textTheme.titleMedium?.copyWith(
                color: context.colorScheme.onSurface,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
            if (!isSingle) ...[
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadius.pillBorder,
                  border: Border.all(color: colors.border),
                ),
                child: Text(
                  '${(currentIndex + 1).toString().padLeft(2, '0')} / ${totalCount.toString().padLeft(2, '0')}',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: colors.mutedText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
        if (showSkip)
          TextButton(
            onPressed: isCompleting ? null : onSkip,
            style: TextButton.styleFrom(
              foregroundColor: colors.mutedText,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
            ),
            child: Text(
              skipLabel,
              style: context.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}
