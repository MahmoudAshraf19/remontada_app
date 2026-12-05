import 'package:flutter/material.dart';

import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../shared/components/app_buttons.dart';

/// Bottom navigation dock with tappable progress indicators and Previous/Next/Finish buttons.
class OnboardingBottomDock extends StatelessWidget {
  const OnboardingBottomDock({
    super.key,
    required this.currentIndex,
    required this.totalCount,
    required this.showProgress,
    required this.showPrevious,
    required this.actionLabel,
    required this.isLast,
    required this.isCompleting,
    required this.onSelectPage,
    required this.onPrevious,
    required this.onNextOrFinish,
  });

  final int currentIndex;
  final int totalCount;
  final bool showProgress;
  final bool showPrevious;
  final String actionLabel;
  final bool isLast;
  final bool isCompleting;
  final ValueChanged<int> onSelectPage;
  final VoidCallback onPrevious;
  final VoidCallback onNextOrFinish;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final primary = context.colorScheme.primary;
    final isSingle = totalCount <= 1;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showProgress && !isSingle) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(totalCount, (i) {
              final active = i == currentIndex;
              return GestureDetector(
                onTap: () => onSelectPage(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                  height: 7,
                  width: active ? 28 : 7,
                  decoration: BoxDecoration(
                    color: active ? primary : colors.border,
                    borderRadius: AppRadius.pillBorder,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        Row(
          children: [
            if (!isSingle && showPrevious && currentIndex > 0) ...[
              AppOutlinedButton(
                label: '',
                icon: context.isRtl
                    ? Icons.chevron_right_rounded
                    : Icons.chevron_left_rounded,
                isFullWidth: false,
                onPressed: onPrevious,
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              child: AppPrimaryButton(
                label: actionLabel,
                icon: isLast
                    ? Icons.rocket_launch_rounded
                    : (context.isRtl
                        ? Icons.arrow_back_rounded
                        : Icons.arrow_forward_rounded),
                isLoading: isCompleting,
                onPressed: onNextOrFinish,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
