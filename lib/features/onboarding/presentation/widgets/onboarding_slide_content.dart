import 'package:flutter/material.dart';

import '../../../../config/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../shared/components/app_buttons.dart';
import '../../domain/entities/onboarding_config.dart';
import 'onboarding_hero_visual.dart';

/// Single onboarding slide with scroll-driven parallax scale and translation.
class OnboardingSlideContent extends StatelessWidget {
  const OnboardingSlideContent({
    super.key,
    required this.screen,
    required this.langCode,
    required this.delta,
    required this.onCtaPressed,
  });

  final OnboardingScreenEntity screen;
  final String langCode;
  final double delta;
  final ValueChanged<String> onCtaPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scale = (1.0 - delta.abs() * 0.12).clamp(0.85, 1.0);
    final opacity = (1.0 - delta.abs() * 0.55).clamp(0.35, 1.0);
    final title = screen.title.resolve(langCode);
    final description = screen.description.resolve(langCode);
    final ctaLabel = screen.cta.label.resolve(langCode);

    return Opacity(
      opacity: opacity,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Transform.scale(
              scale: scale,
              child: OnboardingHeroVisual(
                visual: screen.visual,
                semanticTitle: title,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Transform.translate(
              offset: Offset(delta * 24, 0),
              child: Text(
                title,
                style: context.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Transform.translate(
              offset: Offset(delta * 38, 0),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Text(
                  description,
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: colors.mutedText,
                    height: 1.55,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            if (screen.cta.enabled && ctaLabel.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              AppOutlinedButton(
                label: ctaLabel,
                icon: Icons.arrow_outward_rounded,
                isFullWidth: false,
                onPressed: () => onCtaPressed(screen.cta.destination),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
