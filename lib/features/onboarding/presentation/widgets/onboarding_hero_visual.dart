import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../config/theme/app_radius.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../domain/entities/onboarding_config.dart';

/// Resolves an admin-configured icon key into a Material icon.
IconData resolveOnboardingIcon(String iconKey) {
  return switch (iconKey) {
    'stadium' => Icons.stadium_rounded,
    'booking' => Icons.calendar_month_rounded,
    'team' => Icons.groups_rounded,
    'trophy' => Icons.emoji_events_rounded,
    _ => Icons.auto_awesome_rounded,
  };
}

/// Framed image or multi-layered sports-tech icon showcase for an onboarding slide.
class OnboardingHeroVisual extends StatelessWidget {
  const OnboardingHeroVisual({
    super.key,
    required this.visual,
    required this.semanticTitle,
  });

  final OnboardingVisual visual;
  final String semanticTitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final primary = context.colorScheme.primary;
    final secondary = context.colorScheme.secondary;
    final iconData = resolveOnboardingIcon(visual.icon);

    if (visual.type == 'image' && visual.url != null && visual.url!.isNotEmpty) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: AppRadius.xlBorder,
          border: Border.all(color: colors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              blurRadius: 28,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: AppRadius.xlBorder,
          child: Stack(
            children: [
              AppNetworkImage(
                imageUrl: visual.url!,
                height: 270,
                width: double.infinity,
                borderRadius: AppRadius.xlBorder,
                semanticLabel: semanticTitle,
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 70,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.35),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                right: context.isRtl ? null : 12,
                left: context.isRtl ? 12 : null,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.surface.withValues(alpha: 0.92),
                    borderRadius: AppRadius.mdBorder,
                    border: Border.all(color: colors.border),
                  ),
                  child: Icon(iconData, size: 22, color: primary),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      width: 210,
      height: 210,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 204,
            height: 204,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: primary.withValues(alpha: 0.18)),
              color: primary.withValues(alpha: 0.05),
            ),
          ),
          Transform.rotate(
            angle: math.pi / 14,
            child: Container(
              width: 156,
              height: 156,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: colors.border),
                boxShadow: [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.12),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: 132,
            height: 132,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: primary.withValues(alpha: 0.35)),
            ),
            child: Icon(iconData, size: 62, color: primary),
          ),
          Positioned(
            top: 22,
            right: 26,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: secondary,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: 26,
            left: 22,
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: Color(0xFFFFC83D),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
