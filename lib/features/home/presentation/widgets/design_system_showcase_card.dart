import 'package:flutter/material.dart';

import '../../../../config/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../shared/components/shared_components.dart';

/// Demonstrates REMONTADA typography hierarchy, search input, and buttons.
class DesignSystemShowcaseCard extends StatefulWidget {
  const DesignSystemShowcaseCard({super.key});

  @override
  State<DesignSystemShowcaseCard> createState() =>
      _DesignSystemShowcaseCardState();
}

class _DesignSystemShowcaseCardState extends State<DesignSystemShowcaseCard> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSectionHeader(title: l10n.designSystemShowcase),
            const SizedBox(height: AppSpacing.md),
            AppSearchField(
              controller: _searchController,
              hintText: l10n.searchPitchesHint,
              onClear: _searchController.clear,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.typographyShowcase,
              style: context.textTheme.titleSmall?.copyWith(
                color: context.appColors.mutedText,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('Display / Cairo Bold', style: context.textTheme.headlineLarge),
            const SizedBox(height: AppSpacing.xxs),
            Text('Title / Section Heading', style: context.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Body / Clean readable copy for Arabic & English.',
              style: context.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.buttonsShowcase,
              style: context.textTheme.titleSmall?.copyWith(
                color: context.appColors.mutedText,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppPrimaryButton(
              label: l10n.primaryAction,
              icon: Icons.calendar_today_rounded,
              onPressed: () {},
            ),
            const SizedBox(height: AppSpacing.sm),
            AppSecondaryButton(
              label: l10n.secondaryAction,
              icon: Icons.group_add_rounded,
              onPressed: () {},
            ),
            const SizedBox(height: AppSpacing.sm),
            AppOutlinedButton(
              label: l10n.outlinedAction,
              icon: Icons.explore_outlined,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
