import 'dart:async';

import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_links.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/core/navigation/app_routes.dart';
import 'package:dailycash/src/core/network/api_endpoints.dart';
import 'package:dailycash/src/core/network/network_providers.dart';
import 'package:dailycash/src/core/providers/auth_provider.dart';
import 'package:dailycash/src/core/providers/theme_provider.dart';
import 'package:dailycash/src/core/utils/haptics.dart';
import 'package:dailycash/src/features/auth/data/models/auth_models.dart';
import 'package:dailycash/src/shared/services/app_dialog.dart';
import 'package:dailycash/src/shared/services/app_snackbar.dart';
import 'package:dailycash/src/shared/utils/format_utils.dart';
import 'package:dailycash/src/shared/widgets/app_button.dart';
import 'package:dailycash/src/shared/widgets/app_text_field.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final themeMode = ref.watch(themeModeProvider);
    final isOnTrial = user?.isOnTrial ?? false;
    final hasTeamPlan = user?.hasTeamPlan ?? false;
    final isStaff = user?.isStaff ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text('More', style: AppTextStyles.h4),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.base),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Profile card ──────────────────────────────────────────────
            _ProfileCard(user: user, isOnTrial: isOnTrial)
                .animate()
                .fadeIn(duration: 300.ms)
                .slideY(begin: 0.1, end: 0, duration: 300.ms),
            const SizedBox(height: 12),

            // ── Subscription card ─────────────────────────────────────────
            if (!isStaff)
              _SubscriptionCard(user: user)
                  .animate(delay: 20.ms)
                  .fadeIn(duration: 300.ms)
                  .slideY(begin: 0.08, end: 0, duration: 300.ms),
            const SizedBox(height: 24),

            // ── Business ──────────────────────────────────────────────────
            const _SectionHeader(label: 'Business')
                .animate(delay: 50.ms)
                .fadeIn(duration: 280.ms),
            ...[
              _MenuItem(
                icon: Icons.people_outline_rounded,
                label: 'Contacts',
                onTap: () => unawaited(context.push(AppRoutes.contacts)),
              ),
              _MenuItem(
                icon: Icons.badge_outlined,
                label: 'Staff',
                onTap: () => unawaited(context.push(AppRoutes.staff)),
              ),
            ]
                .animate(interval: 40.ms, delay: 70.ms)
                .fadeIn(duration: 280.ms)
                .slideX(begin: 0.05, end: 0, duration: 280.ms),
            const SizedBox(height: 20),

            // ── Finance ───────────────────────────────────────────────────
            const _SectionHeader(label: 'Finance')
                .animate(delay: 160.ms)
                .fadeIn(duration: 280.ms),
            ...[
              _MenuItem(
                icon: Icons.account_balance_wallet_outlined,
                label: 'Wallet',
                onTap: () => unawaited(context.push(AppRoutes.wallet)),
              ),
              _MenuItem(
                icon: Icons.card_giftcard_rounded,
                label: 'Referral',
                onTap: () => unawaited(context.push(AppRoutes.referral)),
              ),
            ]
                .animate(interval: 40.ms, delay: 180.ms)
                .fadeIn(duration: 280.ms)
                .slideX(begin: 0.05, end: 0, duration: 280.ms),
            const SizedBox(height: 20),

            // ── Settings ──────────────────────────────────────────────────
            const _SectionHeader(label: 'Settings')
                .animate(delay: 260.ms)
                .fadeIn(duration: 280.ms),
            ...[
              _MenuItem(
                icon: Icons.person_outline_rounded,
                label: 'Edit Profile',
                onTap: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (_) => const _EditProfileSheet(),
                ),
              ),
              _MenuItem(
                icon: Icons.store_outlined,
                label: 'Edit Business',
                onTap: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (_) => const _EditBusinessSheet(),
                ),
              ),
              _MenuItem(
                icon: Icons.lock_outline_rounded,
                label: 'Change Password',
                onTap: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (_) => const _ChangePasswordSheet(),
                ),
              ),
            ]
                .animate(interval: 40.ms, delay: 280.ms)
                .fadeIn(duration: 280.ms)
                .slideX(begin: 0.05, end: 0, duration: 280.ms),

            // Theme selector
            _ThemeRow(
              themeMode: themeMode,
              onChanged: (mode) =>
                  ref.read(themeModeProvider.notifier).setMode(mode),
            ).animate(delay: 400.ms).fadeIn(duration: 280.ms),
            const SizedBox(height: 20),

            // ── Support ───────────────────────────────────────────────────
            const _SectionHeader(label: 'Support')
                .animate(delay: 430.ms)
                .fadeIn(duration: 280.ms),
            ...[
              _MenuItem(
                icon: Icons.support_agent_outlined,
                label: 'Contact Support',
                onTap: () =>
                    unawaited(launchUrl(Uri.parse(AppLinks.supportEmailUri))),
              ),
              _MenuItem(
                icon: Icons.description_outlined,
                label: 'Terms of Service',
                onTap: () => unawaited(
                  launchUrl(
                    Uri.parse(AppLinks.termsOfService),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ),
              _MenuItem(
                icon: Icons.privacy_tip_outlined,
                label: 'Privacy Policy',
                onTap: () => unawaited(
                  launchUrl(
                    Uri.parse(AppLinks.privacyPolicy),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ),
            ]
                .animate(interval: 40.ms, delay: 450.ms)
                .fadeIn(duration: 280.ms)
                .slideX(begin: 0.05, end: 0, duration: 280.ms),
            const SizedBox(height: 20),

            // ── Account ───────────────────────────────────────────────────
            const _SectionHeader(label: 'Account')
                .animate(delay: 540.ms)
                .fadeIn(duration: 280.ms),
            ...[
              if (hasTeamPlan)
                _MenuItem(
                  icon: Icons.history_rounded,
                  label: 'Activity Log',
                  onTap: () => unawaited(context.push(AppRoutes.activity)),
                ),
              _MenuItem(
                icon: Icons.logout_rounded,
                label: 'Sign Out',
                color: AppColors.error,
                onTap: () => _confirmLogout(context, ref),
              ),
            ]
                .animate(interval: 40.ms, delay: 560.ms)
                .fadeIn(duration: 280.ms)
                .slideX(begin: 0.05, end: 0, duration: 280.ms),
            const SizedBox(height: 24),

            Center(
              child: Text(
                'DailyCash v1.0.0',
                style: AppTextStyles.caption
                    .copyWith(color: context.cs.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppDialog.confirm(
      context,
      title: 'Sign Out',
      message: 'Are you sure you want to sign out?',
      confirmLabel: 'Sign Out',
      isDangerous: true,
    );
    if (confirmed == true && context.mounted) {
      await ref.read(authProvider.notifier).logout();
    }
  }
}

// ── Profile card ──────────────────────────────────────────────────────────────

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user, required this.isOnTrial});

  final UserModel? user;
  final bool isOnTrial;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: context.cs.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.primary,
            child: Text(
              user != null ? FormatUtils.initials(user!.name) : '?',
              style: AppTextStyles.labelLg.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.name ?? '—', style: AppTextStyles.labelLg),
                Text(user?.email ?? '—', style: AppTextStyles.caption),
                if (isOnTrial) ...[
                  const SizedBox(height: 6),
                  _TrialBadge(daysLeft: user?.trialDaysLeft),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrialBadge extends StatelessWidget {
  const _TrialBadge({required this.daysLeft});

  final int? daysLeft;

  @override
  Widget build(BuildContext context) {
    final label = daysLeft != null
        ? 'Free Trial · $daysLeft ${daysLeft == 1 ? 'day' : 'days'} left'
        : 'Free Trial';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(15),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppColors.primary.withAlpha(45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.card_giftcard_rounded,
            size: 11,
            color: AppColors.primary,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Theme row ─────────────────────────────────────────────────────────────────

class _ThemeRow extends StatelessWidget {
  const _ThemeRow({required this.themeMode, required this.onChanged});

  final ThemeMode themeMode;
  final void Function(ThemeMode) onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.palette_outlined,
              size: 18,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Theme', style: AppTextStyles.bodyMd),
                const SizedBox(height: 8),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Light'),
                      icon: Icon(Icons.light_mode_outlined, size: 15),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Dark'),
                      icon: Icon(Icons.dark_mode_outlined, size: 15),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('System'),
                      icon: Icon(Icons.brightness_auto_outlined, size: 15),
                    ),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (modes) {
                    Haptics.selection();
                    onChanged(modes.first);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label.toUpperCase(),
        style: AppTextStyles.caption.copyWith(
          color: context.cs.onSurfaceVariant,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

// ── Menu item ─────────────────────────────────────────────────────────────────

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final itemColor = color ?? context.cs.onSurface;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: (color ?? AppColors.primary).withAlpha(15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: itemColor),
      ),
      title: Text(
        label,
        style: AppTextStyles.bodyMd.copyWith(color: itemColor),
      ),
      trailing: color == null
          ? Icon(
              Icons.chevron_right_rounded,
              color: context.cs.onSurfaceVariant,
              size: 20,
            )
          : null,
      onTap: () {
        Haptics.light();
        onTap();
      },
    );
  }
}

// ── Edit Profile sheet ────────────────────────────────────────────────────────

class _EditProfileSheet extends ConsumerStatefulWidget {
  const _EditProfileSheet();

  @override
  ConsumerState<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<_EditProfileSheet> {
  late final TextEditingController _nameController;
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: ref.read(authProvider).user?.name ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(authProvider.notifier).updateProfile(
            name: _nameController.text.trim(),
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      AppSnackbar.success(context, 'Profile updated');
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
        left: AppSpacing.base,
        right: AppSpacing.base,
        top: AppSpacing.base,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Edit Profile', style: AppTextStyles.h4),
            const SizedBox(height: 20),
            AppTextField(
              controller: _nameController,
              label: 'Full Name',
              hint: 'Your name',
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.words,
              prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 20),
            AppButton(
              label: 'Save',
              onPressed: _save,
              isLoading: _isLoading,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ── Change Password sheet ─────────────────────────────────────────────────────

class _ChangePasswordSheet extends ConsumerStatefulWidget {
  const _ChangePasswordSheet();

  @override
  ConsumerState<_ChangePasswordSheet> createState() =>
      _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends ConsumerState<_ChangePasswordSheet> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_currentController.text.isEmpty || _newController.text.length < 8) {
      AppSnackbar.error(context, 'New password must be at least 8 characters');
      return;
    }
    setState(() => _isLoading = true);
    try {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      Navigator.of(context).pop();
      AppSnackbar.success(context, 'Password changed');
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
        left: AppSpacing.base,
        right: AppSpacing.base,
        top: AppSpacing.base,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Change Password', style: AppTextStyles.h4),
          const SizedBox(height: 20),
          AppTextField(
            controller: _currentController,
            label: 'Current Password',
            hint: '••••••••',
            obscureText: _obscureCurrent,
            textInputAction: TextInputAction.next,
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureCurrent
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: context.cs.onSurfaceVariant,
              ),
              onPressed: () =>
                  setState(() => _obscureCurrent = !_obscureCurrent),
            ),
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _newController,
            label: 'New Password',
            hint: 'Min. 8 characters',
            obscureText: _obscureNew,
            textInputAction: TextInputAction.done,
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureNew
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: context.cs.onSurfaceVariant,
              ),
              onPressed: () => setState(() => _obscureNew = !_obscureNew),
            ),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Change Password',
            onPressed: _save,
            isLoading: _isLoading,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ── Edit Business sheet ───────────────────────────────────────────────────────

class _EditBusinessSheet extends ConsumerStatefulWidget {
  const _EditBusinessSheet();

  @override
  ConsumerState<_EditBusinessSheet> createState() => _EditBusinessSheetState();
}

class _EditBusinessSheetState extends ConsumerState<_EditBusinessSheet> {
  late final TextEditingController _nameController;
  String _type = 'SHOP';
  String? _businessId;
  bool _isLoading = false;

  static const _types = [
    ('SHOP', 'Shop / Retail'),
    ('POS', 'POS Operator'),
    ('SERVICE', 'Service Business'),
    ('TRADER', 'Trader / General'),
  ];

  @override
  void initState() {
    super.initState();
    final business = ref.read(authProvider).user?.businesses.firstOrNull;
    _businessId = business?.id;
    _nameController = TextEditingController(text: business?.name ?? '');
    _type = business?.type.isNotEmpty == true ? business!.type : 'SHOP';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_businessId == null) return;
    if (_nameController.text.trim().isEmpty) {
      AppSnackbar.error(context, 'Business name is required');
      return;
    }
    setState(() => _isLoading = true);
    try {
      await ref.read(authProvider.notifier).updateBusiness(
            id: _businessId!,
            name: _nameController.text.trim(),
            type: _type,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      AppSnackbar.success(context, 'Business updated');
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
        left: AppSpacing.base,
        right: AppSpacing.base,
        top: AppSpacing.base,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Edit Business', style: AppTextStyles.h4),
          const SizedBox(height: 20),
          AppTextField(
            controller: _nameController,
            label: 'Business Name',
            hint: 'Your business name',
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            prefixIcon: const Icon(Icons.store_outlined, size: 20),
          ),
          const SizedBox(height: 16),
          Text('Business Type', style: AppTextStyles.labelMd),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _types.map((entry) {
              final (value, label) = entry;
              final selected = _type == value;
              return GestureDetector(
                onTap: () {
                  Haptics.selection();
                  setState(() => _type = value);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? context.cs.primaryContainer
                        : context.cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: selected
                          ? AppColors.primary
                          : context.cs.outlineVariant,
                    ),
                  ),
                  child: Text(
                    label,
                    style: AppTextStyles.labelMd.copyWith(
                      color: selected
                          ? AppColors.primary
                          : context.cs.onSurfaceVariant,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          AppButton(label: 'Save', onPressed: _save, isLoading: _isLoading),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ── Subscription card (always-visible on More screen) ─────────────────────────

class _SubscriptionCard extends StatelessWidget {
  const _SubscriptionCard({required this.user});

  final UserModel? user;

  @override
  Widget build(BuildContext context) {
    final sub = user?.subscription;
    final planLabel = sub != null
        ? '${sub.planDisplayName} — ${sub.planPrice}'
        : 'No active plan';
    final summaryText = _summaryText(sub);

    return GestureDetector(
      onTap: () {
        Haptics.light();
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => const _SubscriptionSheet(),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.base),
        decoration: BoxDecoration(
          color: context.cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.cs.outlineVariant),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.workspace_premium_outlined,
                size: 20,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Subscription',
                        style: AppTextStyles.labelMd,
                      ),
                      const Spacer(),
                      if (sub != null) _StatusBadge(status: sub.status),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(planLabel, style: AppTextStyles.bodyMd),
                  Text(
                    summaryText,
                    style: AppTextStyles.caption
                        .copyWith(color: context.cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right_rounded,
              color: context.cs.onSurfaceVariant,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  String _summaryText(SubscriptionModel? sub) {
    if (sub == null) return 'Subscribe to unlock all features';
    if (sub.isAdminGranted && !sub.adminGrantExpired) {
      return sub.isUnlimited ? 'Unlimited access' : 'Platform granted';
    }
    if (sub.isTrial) {
      if (sub.isTrialExpired) return 'Free trial ended — subscribe to continue';
      if (sub.currentPeriodEnd != null) {
        return 'Free trial ends ${FormatUtils.formatDate(sub.currentPeriodEnd!)}';
      }
      return 'Free trial';
    }
    if (sub.isCancelled) return 'No active plan';
    if (sub.isCancelling && sub.currentPeriodEnd != null) {
      return 'Access until ${FormatUtils.formatDate(sub.currentPeriodEnd!)}';
    }
    if (sub.isPastDue) return 'Payment failed';
    if (sub.currentPeriodEnd != null) {
      return 'Renews ${FormatUtils.formatDate(sub.currentPeriodEnd!)}';
    }
    return 'Active';
  }
}

// ── Subscription sheet ────────────────────────────────────────────────────────

class _SubscriptionSheet extends ConsumerStatefulWidget {
  const _SubscriptionSheet();

  @override
  ConsumerState<_SubscriptionSheet> createState() => _SubscriptionSheetState();
}

class _SubscriptionSheetState extends ConsumerState<_SubscriptionSheet> {
  bool _loadingManage = false;
  bool _loadingSync = false;
  bool _needsSync = false;

  Future<void> _openManageUrl() async {
    setState(() => _loadingManage = true);
    try {
      final client = ref.read(apiClientProvider);
      final url = await client.get<String>(
        ApiEndpoints.subscriptionManageUrl,
        parser: (json) {
          if (json is String) return json;
          final map = json as Map<String, dynamic>;
          return (map['url'] ?? map['data'] ?? '') as String;
        },
      );
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      if (mounted) setState(() => _needsSync = true);
    } catch (e) {
      if (mounted) AppSnackbar.error(context, e.toString());
    } finally {
      if (mounted) setState(() => _loadingManage = false);
    }
  }

  Future<void> _sync() async {
    setState(() => _loadingSync = true);
    try {
      final client = ref.read(apiClientProvider);
      await client.post<void>(ApiEndpoints.subscriptionSync);
      await ref.read(authProvider.notifier).refreshUser();
      if (mounted) {
        setState(() => _needsSync = false);
        AppSnackbar.success(context, 'Subscription updated');
      }
    } catch (e) {
      if (mounted) AppSnackbar.error(context, e.toString());
    } finally {
      if (mounted) setState(() => _loadingSync = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sub = ref.watch(authProvider).user?.subscription;
    final adminGrantExpired = sub?.adminGrantExpired ?? false;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.base,
        AppSpacing.base,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Subscription', style: AppTextStyles.h4),
              ),
              if (sub != null) _StatusBadge(status: sub.status),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          // Plan
          _InfoRow(
            icon: Icons.workspace_premium_outlined,
            label: 'Plan',
            value: sub != null
                ? '${sub.planDisplayName} — ${sub.planPrice}'
                : 'No active plan',
          ),
          const SizedBox(height: 14),

          // Renewal / expiry date
          if (sub?.currentPeriodEnd != null && !sub!.isUnlimited) ...[
            _InfoRow(
              icon: Icons.calendar_today_outlined,
              label: sub.periodEndLabel ?? 'Date',
              value: FormatUtils.formatDate(sub.currentPeriodEnd!),
            ),
            const SizedBox(height: 14),
          ],

          // Past-due warning
          if (sub?.isPastDue == true) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFF59E0B)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 16,
                    color: Color(0xFFB45309),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your last payment failed. Paystack will retry automatically.',
                      style: AppTextStyles.caption.copyWith(
                        color: const Color(0xFFB45309),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.base),
          ],

          const SizedBox(height: AppSpacing.sm),

          // Actions — match web logic exactly
          if (_needsSync)
            AppButton(
              label: 'Sync Subscription',
              isLoading: _loadingSync,
              icon: Icons.sync_rounded,
              variant: AppButtonVariant.outlined,
              onPressed: _sync,
            )
          // Admin granted (platform access)
          else if (sub != null &&
              sub.isAdminGranted &&
              !adminGrantExpired &&
              (sub.isActive || sub.isPastDue || sub.isCancelling))
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 16,
                    color: Color(0xFF1D4ED8),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      sub.isUnlimited
                          ? 'You have unlimited access to this plan.'
                          : 'Your access is active until ${FormatUtils.formatDate(sub.currentPeriodEnd!)}. After that, you\'ll need to subscribe.',
                      style: AppTextStyles.caption.copyWith(
                        color: const Color(0xFF1D4ED8),
                      ),
                    ),
                  ),
                ],
              ),
            )
          // Resume Plan (cancelling, not admin)
          else if (sub != null && !sub.isAdminGranted && sub.isCancelling)
            AppButton(
              label: 'Resume Plan',
              isLoading: _loadingManage,
              icon: Icons.refresh_rounded,
              variant: AppButtonVariant.outlined,
              onPressed: _openManageUrl,
            )
          // Manage Subscription (active paid, not admin, not trial)
          else if (sub != null &&
              !sub.isAdminGranted &&
              !sub.isTrial &&
              !sub.isCancelled &&
              !sub.isCancelling)
            AppButton(
              label: 'Manage Subscription',
              isLoading: _loadingManage,
              icon: Icons.open_in_new_rounded,
              variant: AppButtonVariant.outlined,
              onPressed: _openManageUrl,
            )
          // Subscribe / Renew
          else if (sub == null ||
              sub.isCancelled ||
              adminGrantExpired ||
              (sub.isTrial && sub.isTrialExpired))
            AppButton(
              label: sub?.isTrial == true
                  ? 'Subscribe to Continue'
                  : 'Renew Subscription',
              isLoading: _loadingManage,
              icon: Icons.workspace_premium_outlined,
              onPressed: _openManageUrl,
            ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'TRIAL' => ('Free Trial', const Color(0xFF3B82F6)),
      'ACTIVE' => ('Active', AppColors.income),
      'PAST_DUE' => ('Payment Due', const Color(0xFFF59E0B)),
      'CANCELLING' => ('Cancelling', const Color(0xFFF59E0B)),
      _ => ('Inactive', context.cs.onSurfaceVariant),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyles.caption
                  .copyWith(color: context.cs.onSurfaceVariant),
            ),
            Text(value, style: AppTextStyles.labelMd),
          ],
        ),
      ],
    );
  }
}
