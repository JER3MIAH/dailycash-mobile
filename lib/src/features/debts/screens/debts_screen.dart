import 'dart:async';

import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/core/navigation/app_routes.dart';
import 'package:dailycash/src/features/debts/data/models/debt_models.dart';
import 'package:dailycash/src/features/debts/data/providers/debts_providers.dart';
import 'package:dailycash/src/shared/services/app_snackbar.dart';
import 'package:dailycash/src/shared/utils/format_utils.dart';
import 'package:dailycash/src/shared/widgets/app_empty_state.dart';
import 'package:dailycash/src/shared/widgets/app_loading.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DebtsScreen extends ConsumerWidget {
  const DebtsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(debtFilterProvider);
    final debtsAsync = ref.watch(debtsProvider(filter));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Debts', style: AppTextStyles.h4),
      ),
      body: Column(
        children: [
          // ── Direction filter ───────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base, AppSpacing.sm, AppSpacing.base, 0,
            ),
            child: Row(
              children: [
                _Chip(
                  label: 'All',
                  selected: filter.direction == null,
                  onTap: () => ref
                      .read(debtFilterProvider.notifier)
                      .state = const DebtFilter(),
                ),
                const SizedBox(width: 8),
                _Chip(
                  label: 'I Lent',
                  selected: filter.direction == 'GIVEN',
                  color: AppColors.income,
                  onTap: () => ref
                      .read(debtFilterProvider.notifier)
                      .state = const DebtFilter(direction: 'GIVEN'),
                ),
                const SizedBox(width: 8),
                _Chip(
                  label: 'I Owe',
                  selected: filter.direction == 'RECEIVED',
                  color: AppColors.expense,
                  onTap: () => ref
                      .read(debtFilterProvider.notifier)
                      .state = const DebtFilter(direction: 'RECEIVED'),
                ),
              ],
            ),
          ),

          // ── Summary banner ─────────────────────────────────────────────
          debtsAsync.when(
            data: (data) => _SummaryBanner(
              totalGiven: data.totalGiven,
              totalReceived: data.totalReceived,
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          // ── List ───────────────────────────────────────────────────────
          Expanded(
            child: debtsAsync.when(
              data: (data) => data.debts.isEmpty
                  ? AppEmptyState(
                      title: 'No debts found',
                      subtitle: 'Tap + to record a debt',
                      icon: Icons.account_balance_wallet_outlined,
                      actionLabel: 'Add Debt',
                      onAction: () =>
                          unawaited(context.push(AppRoutes.addDebt)),
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () async =>
                          ref.invalidate(debtsProvider(filter)),
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.base,
                        ),
                        itemCount: data.debts.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1, indent: 56),
                        itemBuilder: (_, i) => _DebtTile(
                          debt: data.debts[i],
                          onDelete: () =>
                              _delete(context, ref, data.debts[i].id),
                          onRepay: () => unawaited(
                            context.push(
                              AppRoutes.recordPayment,
                              extra: data.debts[i],
                            ),
                          ),
                        ),
                      ),
                    ),
              loading: () => const AppLoading(),
              error: (e, _) => AppErrorState(
                message: e.toString(),
                onRetry: () => ref.invalidate(debtsProvider(filter)),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => unawaited(context.push(AppRoutes.addDebt)),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final ok = await ref.read(debtMutationProvider.notifier).delete(id);
    if (!context.mounted) return;
    if (ok) {
      AppSnackbar.success(context, 'Debt deleted');
      final filter = ref.read(debtFilterProvider);
      ref.invalidate(debtsProvider(filter));
    } else {
      final err = ref.read(debtMutationProvider).error;
      AppSnackbar.error(context, err?.toString() ?? 'Failed to delete');
    }
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? activeColor.withAlpha(20) : AppColors.surface,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected ? activeColor : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelMd.copyWith(
            color: selected ? activeColor : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _SummaryBanner extends StatelessWidget {
  const _SummaryBanner({
    required this.totalGiven,
    required this.totalReceived,
  });

  final int totalGiven;
  final int totalReceived;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.base, AppSpacing.sm, AppSpacing.base, 0,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryItem(
              label: 'You Lent',
              amount: totalGiven,
              color: AppColors.income,
            ),
          ),
          Container(
            width: 1,
            height: 32,
            color: AppColors.border,
          ),
          Expanded(
            child: _SummaryItem(
              label: 'You Owe',
              amount: totalReceived,
              color: AppColors.expense,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final int amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: 2),
        Text(
          FormatUtils.formatNaira(amount),
          style: AppTextStyles.amountSm.copyWith(color: color),
        ),
      ],
    );
  }
}

class _DebtTile extends StatelessWidget {
  const _DebtTile({
    required this.debt,
    required this.onDelete,
    required this.onRepay,
  });

  final DebtModel debt;
  final VoidCallback onDelete;
  final VoidCallback onRepay;

  @override
  Widget build(BuildContext context) {
    final isGiven = debt.isGiven;
    final color = isGiven ? AppColors.income : AppColors.expense;

    return Dismissible(
      key: Key(debt.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.errorSurface,
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete debt?'),
            content: const Text('This action cannot be undone.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.error,
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => onDelete(),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.xs,
        ),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withAlpha(20),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isGiven
                ? Icons.arrow_upward_rounded
                : Icons.arrow_downward_rounded,
            color: color,
            size: 18,
          ),
        ),
        title: Text(debt.contactName, style: AppTextStyles.labelLg),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              FormatUtils.formatRelativeDate(debt.createdAt),
              style: AppTextStyles.caption,
            ),
            _StatusPill(status: debt.status),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              FormatUtils.formatNaira(debt.amount),
              style: AppTextStyles.amountSm.copyWith(color: color),
            ),
            if (debt.balance > 0)
              Text(
                'Bal: ${FormatUtils.formatNaira(debt.balance)}',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ),
        onTap: !debt.isPaid ? onRepay : null,
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final DebtStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      DebtStatus.pending => ('Pending', AppColors.warning),
      DebtStatus.partial => ('Partial', AppColors.accent),
      DebtStatus.paid => ('Paid', AppColors.income),
      DebtStatus.overdue => ('Overdue', AppColors.error),
    };

    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(color: color),
      ),
    );
  }
}
