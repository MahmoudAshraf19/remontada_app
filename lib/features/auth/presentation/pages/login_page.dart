import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_routes.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/responsive_helper.dart';
import '../../../../shared/components/app_buttons.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_header.dart';

/// Complete authentication screen supporting Sign In, Registration (Player / Owner),
/// Google Sign-In, Password Reset, and Guest browsing.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _isRegisterMode = false;
  bool _obscurePassword = true;
  String _selectedRole = 'player';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  bool get _isAr => Localizations.localeOf(context).languageCode == 'ar';

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ctrl = ref.read(authControllerProvider.notifier);

    final ok = _isRegisterMode
        ? await ctrl.registerWithEmail(
            fullName: _nameCtrl.text.trim(),
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text,
            phone: _phoneCtrl.text.trim(),
            role: _selectedRole,
          )
        : await ctrl.signInWithEmail(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text,
          );

    if (ok && mounted) {
      context.goNamed(AppRoutes.home);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    final ok = await ref.read(authControllerProvider.notifier).signInWithGoogle();
    if (ok && mounted) {
      context.goNamed(AppRoutes.home);
    }
  }

  Future<void> _showForgotPasswordSheet() async {
    final resetEmailCtrl = TextEditingController(text: _emailCtrl.text.trim());
    final ar = _isAr;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.lg,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ar ? 'استعادة كلمة المرور' : 'Reset Password',
                style: ctx.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                ar
                    ? 'أدخل بريدك الإلكتروني وسنرسل لك رابط إعادة تعيين كلمة المرور.'
                    : 'Enter your email address and we will send you a password reset link.',
                style: ctx.textTheme.bodyMedium?.copyWith(color: ctx.appColors.mutedText),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: resetEmailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: ar ? 'البريد الإلكتروني' : 'Email Address',
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppPrimaryButton(
                label: ar ? 'إرسال رابط الاستعادة' : 'Send Reset Link',
                onPressed: () async {
                  final email = resetEmailCtrl.text.trim();
                  if (email.isEmpty || !email.contains('@')) return;
                  final ok = await ref
                      .read(authControllerProvider.notifier)
                      .sendPasswordReset(email);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  if (ok && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          ar
                              ? 'تم إرسال رابط إعادة التعيين إلى بريدك'
                              : 'Password reset link sent to your email.',
                        ),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final colors = context.appColors;
    final primary = context.colorScheme.primary;
    final ar = _isAr;

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: context.isRtl ? null : -80,
            left: context.isRtl ? -80 : null,
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      primary.withValues(alpha: 0.14),
                      primary.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.lg,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: ResponsiveHelper.isMobile(context) ? 440 : 480,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthHeader(
                        title: _isRegisterMode
                            ? (ar ? 'أنشئ حسابك في ريمونتادا' : 'Create your Remontada account')
                            : (ar ? 'مرحباً بعودتك' : 'Welcome back'),
                        subtitle: _isRegisterMode
                            ? (ar
                                ? 'احجز ملعبك المفضل أو أدر منشأتك الرياضية بسهولة.'
                                : 'Book pitches, join squads, or manage your sports venue.')
                            : (ar
                                ? 'سجّل الدخول للمتابعة واستكشاف الملاعب القريبة منك.'
                                : 'Sign in to continue exploring venues and managing bookings.'),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Mode Toggle (Sign In / Create Account)
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: AppRadius.lgBorder,
                          border: Border.all(color: colors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _ModeTab(
                                label: ar ? 'تسجيل الدخول' : 'Sign In',
                                selected: !_isRegisterMode,
                                onTap: () {
                                  ref.read(authControllerProvider.notifier).clearError();
                                  setState(() => _isRegisterMode = false);
                                },
                              ),
                            ),
                            Expanded(
                              child: _ModeTab(
                                label: ar ? 'حساب جديد' : 'Create Account',
                                selected: _isRegisterMode,
                                onTap: () {
                                  ref.read(authControllerProvider.notifier).clearError();
                                  setState(() => _isRegisterMode = true);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      if (authState.errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: context.colorScheme.error.withValues(alpha: 0.12),
                            borderRadius: AppRadius.mdBorder,
                            border: Border.all(
                              color: context.colorScheme.error.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline_rounded,
                                size: 18,
                                color: context.colorScheme.error,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  authState.errorMessage!,
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: context.colorScheme.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],

                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_isRegisterMode) ...[
                              // Role Selector (Player vs Venue Owner)
                              Row(
                                children: [
                                  Expanded(
                                    child: _RoleChip(
                                      icon: Icons.sports_soccer_rounded,
                                      label: ar ? 'لاعب' : 'Player',
                                      selected: _selectedRole == 'player',
                                      onTap: () => setState(() => _selectedRole = 'player'),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: _RoleChip(
                                      icon: Icons.stadium_rounded,
                                      label: ar ? 'صاحب ملعب' : 'Venue Owner',
                                      selected: _selectedRole == 'owner',
                                      onTap: () => setState(() => _selectedRole = 'owner'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              TextFormField(
                                controller: _nameCtrl,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: ar ? 'الاسم بالكامل' : 'Full Name',
                                  prefixIcon: const Icon(Icons.person_outline_rounded),
                                ),
                                validator: (v) {
                                  if (_isRegisterMode && (v == null || v.trim().length < 2)) {
                                    return ar ? 'أدخل الاسم بالكامل' : 'Enter your full name';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: AppSpacing.md),
                              TextFormField(
                                controller: _phoneCtrl,
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: ar ? 'رقم الهاتف' : 'Phone Number',
                                  prefixIcon: const Icon(Icons.phone_outlined),
                                ),
                                validator: (v) {
                                  if (_isRegisterMode && (v == null || v.trim().length < 8)) {
                                    return ar ? 'أدخل رقم هاتف صحيح' : 'Enter a valid phone number';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],

                            TextFormField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: ar ? 'البريد الإلكتروني' : 'Email Address',
                                prefixIcon: const Icon(Icons.email_outlined),
                              ),
                              validator: (v) {
                                if (v == null || !v.trim().contains('@')) {
                                  return ar ? 'أدخل بريداً إلكترونياً صحيحاً' : 'Enter a valid email';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),

                            TextFormField(
                              controller: _passwordCtrl,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                labelText: ar ? 'كلمة المرور' : 'Password',
                                prefixIcon: const Icon(Icons.lock_outline_rounded),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setState(() => _obscurePassword = !_obscurePassword);
                                  },
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.length < 6) {
                                  return ar
                                      ? 'كلمة المرور 6 أحرف على الأقل'
                                      : 'Password must be at least 6 characters';
                                }
                                return null;
                              },
                            ),

                            if (!_isRegisterMode) ...[
                              const SizedBox(height: AppSpacing.xs),
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: TextButton(
                                  onPressed: _showForgotPasswordSheet,
                                  child: Text(
                                    ar ? 'نسيت كلمة المرور؟' : 'Forgot password?',
                                  ),
                                ),
                              ),
                            ] else
                              const SizedBox(height: AppSpacing.lg),

                            AppPrimaryButton(
                              label: _isRegisterMode
                                  ? (ar ? 'إنشاء الحساب' : 'Create Account')
                                  : (ar ? 'تسجيل الدخول' : 'Sign In'),
                              isLoading: authState.isLoading,
                              onPressed: _submit,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          Expanded(child: Divider(color: colors.border)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                            child: Text(
                              ar ? 'أو' : 'OR',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: colors.mutedText,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: colors.border)),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),

                      AppOutlinedButton(
                        label: ar ? 'المتابعة باستخدام Google' : 'Continue with Google',
                        icon: Icons.g_mobiledata_rounded,
                        isLoading: authState.isGoogleLoading,
                        onPressed: _handleGoogleSignIn,
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      TextButton(
                        onPressed: () => context.goNamed(AppRoutes.home),
                        child: Text(
                          ar ? 'تصفح الملاعب كضيف' : 'Continue as Guest',
                          style: context.textTheme.labelLarge?.copyWith(
                            color: colors.mutedText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = context.colorScheme.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? primary : Colors.transparent,
          borderRadius: AppRadius.mdBorder,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: context.textTheme.labelLarge?.copyWith(
            color: selected ? Colors.white : context.appColors.mutedText,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = context.colorScheme.primary;
    final colors = context.appColors;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? primary.withValues(alpha: 0.14) : colors.surface,
          borderRadius: AppRadius.mdBorder,
          border: Border.all(
            color: selected ? primary : colors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? primary : colors.mutedText,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              label,
              style: context.textTheme.labelLarge?.copyWith(
                color: selected ? primary : colors.mutedText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
