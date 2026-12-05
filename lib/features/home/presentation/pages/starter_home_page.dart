import 'package:flutter/material.dart';

import '../../../../config/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/responsive_helper.dart';
import '../widgets/appearance_controls_card.dart';
import '../widgets/brand_hero_card.dart';
import '../widgets/design_system_showcase_card.dart';

/// Responsive starter screen verifying the REMONTADA design system,
/// theme mode persistence, and Arabic/English localization.
class StarterHomePage extends StatelessWidget {
  const StarterHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              l10n.appName,
              style: context.textTheme.titleLarge?.copyWith(
                letterSpacing: context.isRtl ? 0 : 1.2,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: ResponsiveHelper.maxContentWidth(context),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ResponsiveLayout(
                mobile: (_) => const Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BrandHeroCard(),
                    SizedBox(height: AppSpacing.md),
                    AppearanceControlsCard(),
                    SizedBox(height: AppSpacing.md),
                    DesignSystemShowcaseCard(),
                  ],
                ),
                desktop: (_) => const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          BrandHeroCard(),
                          SizedBox(height: AppSpacing.md),
                          AppearanceControlsCard(),
                        ],
                      ),
                    ),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      flex: 4,
                      child: DesignSystemShowcaseCard(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
