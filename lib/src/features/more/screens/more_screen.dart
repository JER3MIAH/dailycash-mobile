import 'dart:async';

import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/core/navigation/app_routes.dart';
import 'package:dailycash/src/core/providers/auth_provider.dart';
import 'package:dailycash/src/shared/services/app_dialog.dart';
import 'package:dailycash/src/shared/utils/format_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('More', style: AppTextStyles.h4),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.base),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Profile card ───────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(AppSpacing.base),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      user != null ? FormatUtils.initials(user.name) : '?',
                      style: AppTextStyles.labelLg
                          .copyWith(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? '—',
                          style: AppTextStyles.labelLg,
                        ),
                        Text(
                          user?.email ?? '—',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () =>
                        unawaited(context.push(AppRoutes.settings)),
                    icon: const Icon(
                      Icons.settings_outlined,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Menu sections ──────────────────────────────────────────
            const _SectionHeader(label: 'Business'),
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
            const SizedBox(height: 20),

            const _SectionHeader(label: 'Finance'),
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
            const SizedBox(height: 20),

            const _SectionHeader(label: 'Account'),
            _MenuItem(
              icon: Icons.history_rounded,
              label: 'Activity Log',
              onTap: () => unawaited(context.push(AppRoutes.activity)),
            ),
            _MenuItem(
              icon: Icons.settings_outlined,
              label: 'Settings',
              onTap: () => unawaited(context.push(AppRoutes.settings)),
            ),
            _MenuItem(
              icon: Icons.logout_rounded,
              label: 'Sign Out',
              color: AppColors.error,
              onTap: () => _confirmLogout(context, ref),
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
          color: AppColors.textSecondary,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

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
    final itemColor = color ?? AppColors.textPrimary;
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
      title: Text(label, style: AppTextStyles.bodyMd.copyWith(color: itemColor)),
      trailing: color == null
          ? const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
              size: 20,
            )
          : null,
      onTap: onTap,
    );
  }
}
