import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/core/navigation/app_routes.dart';
import 'package:dailycash/src/core/providers/auth_provider.dart';
import 'package:dailycash/src/core/utils/haptics.dart';
import 'package:dailycash/src/shared/services/app_snackbar.dart';
import 'package:dailycash/src/shared/utils/validators.dart';
import 'package:dailycash/src/shared/widgets/app_button.dart';
import 'package:dailycash/src/shared/widgets/app_text_field.dart';
import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _referralController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(authProvider.notifier).register(
            email: _emailController.text,
            name: _nameController.text,
            password: _passwordController.text,
            referralCode: _referralController.text.trim().isEmpty
                ? null
                : _referralController.text.trim(),
          );
      if (mounted) {
        unawaited(
          context.push(
            AppRoutes.verifyOtp,
            extra: _emailController.text.trim().toLowerCase(),
          ),
        );
      }
    } catch (e) {
      if (mounted) AppSnackbar.error(context, e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            0,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Create account', style: AppTextStyles.h1)
                    .animate()
                    .fadeIn(duration: 350.ms)
                    .slideY(begin: 0.2, end: 0, duration: 350.ms),
                const SizedBox(height: 8),
                Text(
                  'Start managing your business finances',
                  style: AppTextStyles.bodyLg
                      .copyWith(color: context.cs.onSurfaceVariant),
                )
                    .animate(delay: 60.ms)
                    .fadeIn(duration: 350.ms)
                    .slideY(begin: 0.2, end: 0, duration: 350.ms),
                const SizedBox(height: 14),
                // Free trial badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(15),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: AppColors.primary.withAlpha(45),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.card_giftcard_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '1 week free · No card required',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                )
                    .animate(delay: 120.ms)
                    .fadeIn(duration: 350.ms)
                    .scale(
                      begin: const Offset(0.9, 0.9),
                      end: const Offset(1, 1),
                      duration: 350.ms,
                      curve: Curves.easeOut,
                    ),
                const SizedBox(height: 32),
                AppTextField(
                  controller: _nameController,
                  label: 'Full name',
                  hint: 'John Doe',
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  prefixIcon:
                      const Icon(Icons.person_outline_rounded, size: 20),
                  validator: Validators.fullName,
                )
                    .animate(delay: 180.ms)
                    .fadeIn(duration: 350.ms)
                    .slideY(begin: 0.15, end: 0, duration: 350.ms),
                AppSpacing.gapBase,
                AppTextField(
                  controller: _emailController,
                  label: 'Email address',
                  hint: 'you@example.com',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  prefixIcon: const Icon(Icons.mail_outline_rounded, size: 20),
                  validator: Validators.email,
                )
                    .animate(delay: 230.ms)
                    .fadeIn(duration: 350.ms)
                    .slideY(begin: 0.15, end: 0, duration: 350.ms),
                AppSpacing.gapBase,
                AppTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Min. 8 characters',
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.next,
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                      color: context.cs.onSurfaceVariant,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  validator: Validators.password,
                )
                    .animate(delay: 280.ms)
                    .fadeIn(duration: 350.ms)
                    .slideY(begin: 0.15, end: 0, duration: 350.ms),
                AppSpacing.gapBase,
                AppTextField(
                  controller: _referralController,
                  label: 'Referral code (optional)',
                  hint: 'Enter referral code',
                  textInputAction: TextInputAction.done,
                  prefixIcon: const Icon(Icons.card_giftcard_rounded, size: 20),
                  onSubmitted: (_) => _register(),
                )
                    .animate(delay: 320.ms)
                    .fadeIn(duration: 350.ms)
                    .slideY(begin: 0.15, end: 0, duration: 350.ms),
                const SizedBox(height: 32),
                AppButton(
                  label: 'Create account',
                  onPressed: _register,
                  isLoading: _isLoading,
                )
                    .animate(delay: 360.ms)
                    .fadeIn(duration: 350.ms)
                    .slideY(begin: 0.15, end: 0, duration: 350.ms),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account? ',
                      style: AppTextStyles.bodyMd
                          .copyWith(color: context.cs.onSurfaceVariant),
                    ),
                    GestureDetector(
                      onTap: () {
                        Haptics.light();
                        context.pop();
                      },
                      child: Text(
                        'Sign in',
                        style: AppTextStyles.labelMd
                            .copyWith(color: AppColors.primary),
                      ),
                    ),
                  ],
                ).animate(delay: 400.ms).fadeIn(duration: 350.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
