import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';

/// Subtle ambient radial glow behind the onboarding canvas, adapting to RTL/LTR.
class OnboardingAmbientBackground extends StatelessWidget {
  const OnboardingAmbientBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = context.colorScheme.primary;
    final secondary = context.colorScheme.secondary;

    return Stack(
      children: [
        Positioned(
          top: -90,
          right: context.isRtl ? null : -70,
          left: context.isRtl ? -70 : null,
          child: IgnorePointer(
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    primary.withValues(alpha: 0.16),
                    primary.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -110,
          left: context.isRtl ? null : -80,
          right: context.isRtl ? -80 : null,
          child: IgnorePointer(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    secondary.withValues(alpha: 0.12),
                    secondary.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
