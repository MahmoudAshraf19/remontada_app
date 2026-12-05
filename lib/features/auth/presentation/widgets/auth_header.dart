import 'package:flutter/material.dart';

import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';

/// Branded header for authentication screens with Remontada sports badge.
class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final primary = context.colorScheme.primary;
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.14),
                borderRadius: AppRadius.mdBorder,
                border: Border.all(color: primary.withValues(alpha: 0.35)),
              ),
              child: Icon(
                Icons.sports_soccer_rounded,
                color: primary,
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              context.l10n.appName,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          title,
          style: context.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          subtitle,
          style: context.textTheme.bodyMedium?.copyWith(
            color: colors.mutedText,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
