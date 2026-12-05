# Contributing to REMONTADA

## Coding Conventions

1. **Strict Typing & Null Safety**: Avoid `dynamic`. Always declare return types.
2. **Immutability**: Prefer `const` constructors, `final` fields, and immutable state models.
3. **Design System Compliance**:
   - Never hardcode hex colors in feature widgets; use `Theme.of(context)`, `context.colorScheme`, or `context.appColors`.
   - Never hardcode user-facing strings; add keys to `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`.
   - Use `AppSpacing` and `AppRadius` tokens instead of magic numbers.
4. **Widget Hygiene**:
   - Keep `build` methods free of business logic.
   - Split large screens into focused private or feature-level widgets.
   - Support both LTR (English) and RTL (Arabic) layouts (`EdgeInsetsDirectional`, `AlignmentDirectional` where directional).
5. **Logging**: Use `AppLogger` instead of `print`.

## Pull Request Checklist

- [ ] `flutter gen-l10n` (if `.arb` files changed)
- [ ] `dart run build_runner build --delete-conflicting-outputs` (if providers/models changed)
- [ ] `dart format --output=none --set-exit-if-changed lib test`
- [ ] `flutter analyze` passes with zero issues
- [ ] `flutter test` passes
