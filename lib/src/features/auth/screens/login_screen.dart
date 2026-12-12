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
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(authProvider.notifier).login(
            email: _emailController.text,
            password: _passwordController.text,
          );
    } catch (e) {
      if (mounted) AppSnackbar.error(context, e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: context.cs.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: AppColors.primary,
                    size: 28,
                  ),
                )
                    .animate()
                    .scale(
                      begin: const Offset(0.6, 0.6),
                      end: const Offset(1, 1),
                      duration: 500.ms,
                      curve: Curves.elasticOut,
                    )
                    .fadeIn(duration: 300.ms),
                const SizedBox(height: 28),
                Text('Welcome back', style: AppTextStyles.h1)
                    .animate(delay: 100.ms)
                    .fadeIn(duration: 350.ms)
                    .slideY(begin: 0.2, end: 0, duration: 350.ms),
                const SizedBox(height: 8),
                Text(
                  'Sign in to your DailyCash account',
                  style: AppTextStyles.bodyLg.copyWith(
                    color: context.cs.onSurfaceVariant,
                  ),
                )
                    .animate(delay: 160.ms)
                    .fadeIn(duration: 350.ms)
                    .slideY(begin: 0.2, end: 0, duration: 350.ms),
                const SizedBox(height: 40),
                AppTextField(
                  controller: _emailController,
                  label: 'Email address',
                  hint: 'you@example.com',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  prefixIcon: const Icon(Icons.mail_outline_rounded, size: 20),
                  validator: Validators.email,
                )
                    .animate(delay: 220.ms)
                    .fadeIn(duration: 350.ms)
                    .slideY(begin: 0.15, end: 0, duration: 350.ms),
                AppSpacing.gapBase,
                AppTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: '••••••••',
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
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
                  onSubmitted: (_) => _login(),
                )
                    .animate(delay: 280.ms)
                    .fadeIn(duration: 350.ms)
                    .slideY(begin: 0.15, end: 0, duration: 350.ms),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Haptics.light();
                      context.push(AppRoutes.forgotPassword);
                    },
                    child: Text(
                      'Forgot password?',
                      style: AppTextStyles.labelMd.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ).animate(delay: 320.ms).fadeIn(duration: 350.ms),
                const SizedBox(height: 24),
                AppButton(
                  label: 'Sign in',
                  onPressed: _login,
                  isLoading: _isLoading,
                )
                    .animate(delay: 360.ms)
                    .fadeIn(duration: 350.ms)
                    .slideY(begin: 0.15, end: 0, duration: 350.ms),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account? ",
                      style: AppTextStyles.bodyMd.copyWith(
                        color: context.cs.onSurfaceVariant,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Haptics.light();
                        context.push(AppRoutes.register);
                      },
                      child: Text(
                        'Sign up',
                        style: AppTextStyles.labelMd.copyWith(
                          color: AppColors.primary,
                        ),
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
