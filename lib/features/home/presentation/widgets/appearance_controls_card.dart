import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/localization/locale_provider.dart';
import '../../../../config/localization/supported_locales.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../config/theme/theme_provider.dart';
import '../../../../core/extensions/context_extensions.dart';

/// Interactive controls for switching ThemeMode and Locale at runtime.
class AppearanceControlsCard extends ConsumerWidget {
  const AppearanceControlsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final themeMode = ref.watch(themeModeControllerProvider);
    final languagePref = ref.watch(languagePreferenceProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.themeSectionTitle,
              style: context.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text(l10n.themeSystem),
                    icon: const Icon(Icons.brightness_auto_rounded),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text(l10n.themeLight),
                    icon: const Icon(Icons.light_mode_rounded),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text(l10n.themeDark),
                    icon: const Icon(Icons.dark_mode_rounded),
                  ),
                ],
                selected: {themeMode},
                onSelectionChanged: (selection) {
                  ref
                      .read(themeModeControllerProvider.notifier)
                      .setThemeMode(selection.first);
                },
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Divider(color: colors.border),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.languageSectionTitle,
              style: context.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<AppLanguagePreference>(
                segments: [
                  ButtonSegment(
                    value: AppLanguagePreference.system,
                    label: Text(l10n.languageSystem),
                  ),
                  ButtonSegment(
                    value: AppLanguagePreference.english,
                    label: Text(l10n.languageEnglish),
                  ),
                  ButtonSegment(
                    value: AppLanguagePreference.arabic,
                    label: Text(l10n.languageArabic),
                  ),
                ],
                selected: {languagePref},
                onSelectionChanged: (selection) {
                  final picked = selection.first;
                  final controller = ref.read(localeControllerProvider.notifier);
                  switch (picked) {
                    case AppLanguagePreference.system:
                      controller.useSystemDefault();
                    case AppLanguagePreference.english:
                      controller.setLocale(SupportedLocales.english);
                    case AppLanguagePreference.arabic:
                      controller.setLocale(SupportedLocales.arabic);
                  }
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                _ColorTokenChip(
                  label: 'Primary',
                  color: context.colorScheme.primary,
                ),
                _ColorTokenChip(
                  label: 'Secondary',
                  color: context.colorScheme.secondary,
                ),
                _ColorTokenChip(
                  label: 'Gold',
                  color: colors.gold,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorTokenChip extends StatelessWidget {
  const _ColorTokenChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: context.appColors.surfaceHigh,
        borderRadius: AppRadius.smBorder,
        border: Border.all(color: context.appColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(label, style: context.textTheme.labelSmall),
        ],
      ),
    );
  }
}
