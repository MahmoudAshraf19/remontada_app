import 'package:flutter/material.dart';

import '../../config/theme/app_radius.dart';
import '../../config/theme/app_spacing.dart';
import '../../core/extensions/context_extensions.dart';

/// Standardized modal bottom sheet helper and container.
abstract final class AppBottomSheet {
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    String? title,
    bool isScrollControlled = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.md,
            right: AppSpacing.md,
            top: AppSpacing.sm,
            bottom:
                MediaQuery.viewInsetsOf(sheetContext).bottom + AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: sheetContext.appColors.border,
                    borderRadius: AppRadius.pillBorder,
                  ),
                ),
              ),
              if (title != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  title,
                  style: sheetContext.textTheme.titleLarge,
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              builder(sheetContext),
            ],
          ),
        );
      },
    );
  }
}
