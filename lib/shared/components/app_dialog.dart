import 'package:flutter/material.dart';

import '../../config/theme/app_spacing.dart';
import '../../core/extensions/context_extensions.dart';
import 'app_buttons.dart';

/// Standardized confirmation and informational dialog helper.
abstract final class AppDialog {
  static Future<bool?> showConfirmation({
    required BuildContext context,
    required String title,
    required String message,
    required String confirmLabel,
    required String cancelLabel,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(
            message,
            style: dialogContext.textTheme.bodyMedium?.copyWith(
              color: dialogContext.appColors.mutedText,
            ),
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: AppOutlinedButton(
                    label: cancelLabel,
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppPrimaryButton(
                    label: confirmLabel,
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
