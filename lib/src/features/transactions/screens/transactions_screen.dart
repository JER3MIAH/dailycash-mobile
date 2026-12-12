import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/core/navigation/app_routes.dart';
import 'package:dailycash/src/core/utils/haptics.dart';
import 'package:dailycash/src/features/transactions/data/models/transaction_models.dart';
import 'package:dailycash/src/features/transactions/data/providers/transactions_providers.dart';
import 'package:dailycash/src/features/transactions/widgets/transaction_detail_sheet.dart';
import 'package:dailycash/src/shared/services/app_snackbar.dart';
import 'package:dailycash/src/shared/utils/format_utils.dart';
import 'package:dailycash/src/shared/widgets/app_empty_state.dart';
import 'package:dailycash/src/shared/widgets/app_loading.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(transactionFilterProvider);
    final txAsync = ref.watch(transactionsProvider(filter));

    return Scaffold(
      appBar: AppBar(
        title: Text('Transactions', style: AppTextStyles.h4),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () {
              Haptics.light();
              _showFilterSheet(context, ref, filter);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Direction filter chips ─────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base,
              AppSpacing.sm,
              AppSpacing.base,
              0,
            ),
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  selected: filter.direction == null,
                  onTap: () => ref
                      .read(transactionFilterProvider.notifier)
                      .update((s) => s.copyWith()),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Income',
                  selected: filter.direction == 'IN',
                  color: AppColors.income,
                  onTap: () => ref
                      .read(transactionFilterProvider.notifier)
                      .state = const TransactionFilter(direction: 'IN'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Expense',
                  selected: filter.direction == 'OUT',
                  color: AppColors.expense,
                  onTap: () => ref
                      .read(transactionFilterProvider.notifier)
                      .state = const TransactionFilter(direction: 'OUT'),
                ),
              ],
            ),
          ),

          // ── List ──────────────────────────────────────────────────────
          Expanded(
            child: txAsync.when(
              data: (data) => data.transactions.isEmpty
                  ? AppEmptyState(
                      title: 'No transactions found',
                      subtitle: 'Tap + to record a new transaction',
                      icon: Icons.receipt_long_outlined,
                      actionLabel: 'Add Transaction',
                      onAction: () => context.push(AppRoutes.addTransaction),
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () async =>
                          ref.invalidate(transactionsProvider(filter)),
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.base,
                        ),
                        itemCount: data.transactions.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1, indent: 56),
                        itemBuilder: (_, i) => _TransactionTile(
                          transaction: data.transactions[i],
                          onDelete: () =>
                              _delete(context, ref, data.transactions[i].id),
                          onMutated: () =>
                              ref.invalidate(transactionsProvider(filter)),
                        )
                            .animate(delay: (i * 40).ms)
                            .fadeIn(duration: 260.ms)
                            .slideX(begin: 0.04, end: 0, duration: 260.ms),
                      ),
                    ),
              loading: () => const AppLoading(),
              error: (e, _) => AppErrorState(
                message: e.toString(),
                onRetry: () => ref.invalidate(transactionsProvider(filter)),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'transactions_fab',
        onPressed: () {
          Haptics.medium();
          context.push(AppRoutes.addTransaction);
        },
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
    final ok = await ref.read(transactionMutationProvider.notifier).delete(id);
    if (!context.mounted) return;
    if (ok) {
      AppSnackbar.success(context, 'Transaction deleted');
      final filter = ref.read(transactionFilterProvider);
      ref.invalidate(transactionsProvider(filter));
    } else {
      final err = ref.read(transactionMutationProvider).error;
      AppSnackbar.error(context, err?.toString() ?? 'Failed to delete');
    }
  }

  void _showFilterSheet(
    BuildContext context,
    WidgetRef ref,
    TransactionFilter current,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => _FilterSheet(current: current, ref: ref),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
      onTap: () {
        Haptics.selection();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withAlpha(20)
              : context.cs.surfaceContainer,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected ? activeColor : context.cs.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelMd.copyWith(
            color: selected ? activeColor : context.cs.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _TransactionTile extends ConsumerWidget {
  const _TransactionTile({
    required this.transaction,
    required this.onDelete,
    required this.onMutated,
  });

  final TransactionModel transaction;
  final VoidCallback onDelete;
  final VoidCallback onMutated;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isIncome = transaction.isIncome;
    return Dismissible(
      key: Key(transaction.id),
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
            title: const Text('Delete transaction?'),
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
        onTap: () {
          Haptics.light();
          showTransactionDetailSheet(
            context,
            ref,
            editData: TransactionEditData.fromModel(transaction),
            isIncome: isIncome,
            amount: transaction.amount,
            charge: transaction.charge,
            createdAt: transaction.createdAt,
            recordedBy: transaction.recordedBy,
            onMutated: onMutated,
          );
        },
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isIncome
                ? AppColors.income.withAlpha(20)
                : AppColors.expense.withAlpha(20),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isIncome
                ? Icons.arrow_downward_rounded
                : Icons.arrow_upward_rounded,
            color: isIncome ? AppColors.income : AppColors.expense,
            size: 18,
          ),
        ),
        title: Text(transaction.category, style: AppTextStyles.labelLg),
        subtitle: Text(
          '${FormatUtils.formatRelativeDate(transaction.date)} · ${_methodLabel(transaction.paymentMethod)}',
          style: AppTextStyles.caption,
        ),
        trailing: Text(
          '${isIncome ? '+' : '-'}${FormatUtils.formatNaira(transaction.amount)}',
          style: AppTextStyles.amountSm.copyWith(
            color: isIncome ? AppColors.income : AppColors.expense,
          ),
        ),
      ),
    );
  }

  String _methodLabel(PaymentMethod m) => switch (m) {
        PaymentMethod.cash => 'Cash',
        PaymentMethod.transfer => 'Transfer',
        PaymentMethod.pos => 'POS',
        PaymentMethod.other => 'Other',
      };
}

class _FilterSheet extends StatelessWidget {
  const _FilterSheet({required this.current, required this.ref});

  final TransactionFilter current;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.xl,
        AppSpacing.base,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Filter by Category', style: AppTextStyles.h4),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...TransactionCategories.income,
              ...TransactionCategories.expense,
            ].map(
              (c) {
                final selected = current.category == c;
                return GestureDetector(
                  onTap: () {
                    Haptics.selection();
                    ref.read(transactionFilterProvider.notifier).state =
                        TransactionFilter(
                      direction: current.direction,
                      category: selected ? null : c,
                    );
                    Navigator.of(context).pop();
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
                      c,
                      style: AppTextStyles.labelMd.copyWith(
                        color:
                            selected ? AppColors.primary : context.cs.onSurface,
                      ),
                    ),
                  ),
                );
              },
            ).toList(),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
