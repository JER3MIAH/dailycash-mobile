import 'dart:async';

import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/core/navigation/app_routes.dart';
import 'package:dailycash/src/core/providers/auth_provider.dart';
import 'package:dailycash/src/core/utils/haptics.dart';
import 'package:dailycash/src/shared/services/app_dialog.dart';
import 'package:dailycash/src/shared/utils/format_utils.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
      appBar: AppBar(
        title: Text('More', style: AppTextStyles.h4),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.base),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile card
            Container(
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
                        Text(user?.name ?? '—', style: AppTextStyles.labelLg),
                        Text(user?.email ?? '—', style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Haptics.light();
                      unawaited(context.push(AppRoutes.settings));
                    },
                    icon: Icon(
                      Icons.settings_outlined,
                      color: context.cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0, duration: 300.ms),
            const SizedBox(height: 24),

            // Business section
            const _SectionHeader(label: 'Business')
                .animate(delay: 60.ms)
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
            ].animate(interval: 50.ms, delay: 80.ms).fadeIn(duration: 280.ms).slideX(begin: 0.05, end: 0, duration: 280.ms),
            const SizedBox(height: 20),

            // Finance section
            const _SectionHeader(label: 'Finance')
                .animate(delay: 200.ms)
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
            ].animate(interval: 50.ms, delay: 220.ms).fadeIn(duration: 280.ms).slideX(begin: 0.05, end: 0, duration: 280.ms),
            const SizedBox(height: 20),

            // Account section
            const _SectionHeader(label: 'Account')
                .animate(delay: 340.ms)
                .fadeIn(duration: 280.ms),
            ...[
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
            ].animate(interval: 50.ms, delay: 360.ms).fadeIn(duration: 280.ms).slideX(begin: 0.05, end: 0, duration: 280.ms),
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
          color: context.cs.onSurfaceVariant,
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
