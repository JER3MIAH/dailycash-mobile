import 'dart:async';

import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/core/navigation/app_routes.dart';
import 'package:dailycash/src/features/debts/data/models/debt_models.dart';
import 'package:dailycash/src/features/debts/data/models/debt_requests.dart';
import 'package:dailycash/src/features/debts/data/providers/debts_providers.dart';
import 'package:dailycash/src/shared/services/app_dialog.dart';
import 'package:dailycash/src/shared/services/app_snackbar.dart';
import 'package:dailycash/src/shared/utils/format_utils.dart';
import 'package:dailycash/src/shared/widgets/app_button.dart';
import 'package:dailycash/src/shared/widgets/app_empty_state.dart';
import 'package:dailycash/src/shared/widgets/app_loading.dart';
import 'package:dailycash/src/shared/widgets/app_text_field.dart';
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
      appBar: AppBar(
        title: Text('Debts', style: AppTextStyles.h4),
      ),
      body: Column(
        children: [
          // ── Status filter ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base,
              AppSpacing.sm,
              AppSpacing.base,
              0,
            ),
            child: Row(
              children: [
                _Chip(
                  label: 'All',
                  selected: filter.status == null,
                  onTap: () => ref.read(debtFilterProvider.notifier).state =
                      const DebtFilter(),
                ),
                const SizedBox(width: 8),
                _Chip(
                  label: 'Cleared',
                  selected: filter.status == 'CLEARED',
                  color: AppColors.income,
                  onTap: () => ref.read(debtFilterProvider.notifier).state =
                      const DebtFilter(status: 'CLEARED'),
                ),
              ],
            ),
          ),

          // ── Summary banner ─────────────────────────────────────────────
          debtsAsync.when(
            data: (data) => _SummaryBanner(
              totalGiven: data.totalGiven,
              debtCount: data.debts.where((d) => !d.isCleared).length,
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          // ── List ───────────────────────────────────────────────────────
          Expanded(
            child: debtsAsync.when(
              data: (data) => data.debts.isEmpty
                  ? AppEmptyState(
                      title: filter.status != null
                          ? 'No cleared debts yet'
                          : 'No debts found',
                      subtitle: 'Tap + to record a debt',
                      icon: Icons.account_balance_wallet_outlined,
                      actionLabel: filter.status == null ? 'Add Debt' : null,
                      onAction: filter.status == null
                          ? () => unawaited(context.push(AppRoutes.addDebt))
                          : null,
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
                          onRepay: () => unawaited(
                            context.push(
                              AppRoutes.recordPayment,
                              extra: data.debts[i],
                            ),
                          ),
                          onEdit: () =>
                              _showEditSheet(context, ref, data.debts[i]),
                          onWriteOff: () =>
                              _confirmWriteOff(context, ref, data.debts[i]),
                          onDelete: () =>
                              _confirmDelete(context, ref, data.debts[i].id),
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
        heroTag: 'debts_fab',
        onPressed: () => unawaited(context.push(AppRoutes.addDebt)),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  void _showEditSheet(BuildContext context, WidgetRef ref, DebtModel debt) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _EditDebtSheet(debt: debt, ref: ref),
    );
  }

  Future<void> _confirmWriteOff(
    BuildContext context,
    WidgetRef ref,
    DebtModel debt,
  ) async {
    final confirmed = await AppDialog.confirm(
      context,
      title: 'Write Off Debt?',
      message: 'Mark ${debt.contactName}\'s debt of '
          '${FormatUtils.formatNaira(debt.balance)} as written off. '
          'This cannot be undone.',
      confirmLabel: 'Write Off',
      isDangerous: true,
    );
    if (confirmed != true || !context.mounted) return;

    final ok = await ref.read(debtMutationProvider.notifier).writeOff(debt.id);
    if (!context.mounted) return;
    if (ok) {
      AppSnackbar.success(context, 'Debt written off');
      final f = ref.read(debtFilterProvider);
      ref.invalidate(debtsProvider(f));
    } else {
      final err = ref.read(debtMutationProvider).error;
      AppSnackbar.error(context, err?.toString() ?? 'Failed');
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final confirmed = await AppDialog.confirm(
      context,
      title: 'Delete Debt?',
      message: 'This action cannot be undone.',
      confirmLabel: 'Delete',
      isDangerous: true,
    );
    if (confirmed != true || !context.mounted) return;

    final ok = await ref.read(debtMutationProvider.notifier).delete(id);
    if (!context.mounted) return;
    if (ok) {
      AppSnackbar.success(context, 'Debt deleted');
      final f = ref.read(debtFilterProvider);
      ref.invalidate(debtsProvider(f));
    } else {
      final err = ref.read(debtMutationProvider).error;
      AppSnackbar.error(context, err?.toString() ?? 'Failed to delete');
    }
  }
}

// ── Summary banner ────────────────────────────────────────────────────────────

class _SummaryBanner extends StatelessWidget {
  const _SummaryBanner({required this.totalGiven, required this.debtCount});

  final int totalGiven;
  final int debtCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.sm,
        AppSpacing.base,
        0,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: context.cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.cs.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.income.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.trending_up_rounded,
              color: AppColors.income,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total owed to you',
                  style: AppTextStyles.caption
                      .copyWith(color: context.cs.onSurfaceVariant),
                ),
                Text(
                  FormatUtils.formatNaira(totalGiven),
                  style:
                      AppTextStyles.amountSm.copyWith(color: AppColors.income),
                ),
              ],
            ),
          ),
          if (debtCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.income.withAlpha(20),
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(
                '$debtCount active',
                style: AppTextStyles.labelSm.copyWith(color: AppColors.income),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Filter chip ───────────────────────────────────────────────────────────────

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
          color: selected
              ? activeColor.withAlpha(20)
              : context.cs.surfaceContainerHighest,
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

// ── Debt tile ─────────────────────────────────────────────────────────────────

class _DebtTile extends StatelessWidget {
  const _DebtTile({
    required this.debt,
    required this.onRepay,
    required this.onEdit,
    required this.onWriteOff,
    required this.onDelete,
  });

  final DebtModel debt;
  final VoidCallback onRepay;
  final VoidCallback onEdit;
  final VoidCallback onWriteOff;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    const color = AppColors.income;

    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.xs,
        8,
        AppSpacing.xs,
      ),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.arrow_upward_rounded, color: color, size: 18),
      ),
      title: Text(debt.contactName, style: AppTextStyles.labelLg),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            debt.description?.isNotEmpty == true
                ? debt.description!
                : FormatUtils.formatRelativeDate(debt.createdAt),
            style: AppTextStyles.caption
                .copyWith(color: context.cs.onSurfaceVariant),
          ),
          _StatusPill(status: debt.status),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                FormatUtils.formatNaira(debt.amount),
                style: AppTextStyles.amountSm.copyWith(color: color),
              ),
              if (debt.balance > 0 && debt.balance != debt.amount)
                Text(
                  'Bal: ${FormatUtils.formatNaira(debt.balance)}',
                  style: AppTextStyles.caption
                      .copyWith(color: context.cs.onSurfaceVariant),
                ),
            ],
          ),
          PopupMenuButton<_DebtAction>(
            icon: Icon(
              Icons.more_vert_rounded,
              color: context.cs.onSurfaceVariant,
              size: 20,
            ),
            onSelected: (action) {
              switch (action) {
                case _DebtAction.repay:
                  onRepay();
                case _DebtAction.edit:
                  onEdit();
                case _DebtAction.writeOff:
                  onWriteOff();
                case _DebtAction.delete:
                  onDelete();
              }
            },
            itemBuilder: (_) => [
              if (!debt.isCleared)
                const PopupMenuItem(
                  value: _DebtAction.repay,
                  child: ListTile(
                    leading: Icon(Icons.payments_outlined),
                    title: Text('Record Payment'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
              const PopupMenuItem(
                value: _DebtAction.edit,
                child: ListTile(
                  leading: Icon(Icons.edit_outlined),
                  title: Text('Edit'),
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                ),
              ),
              if (!debt.isCleared)
                const PopupMenuItem(
                  value: _DebtAction.writeOff,
                  child: ListTile(
                    leading: Icon(Icons.block_outlined),
                    title: Text('Write Off'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
              const PopupMenuItem(
                value: _DebtAction.delete,
                child: ListTile(
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                  ),
                  title: Text(
                    'Delete',
                    style: TextStyle(color: AppColors.error),
                  ),
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _DebtAction { repay, edit, writeOff, delete }

// ── Status pill ───────────────────────────────────────────────────────────────

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final DebtStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      DebtStatus.pending => ('Pending', AppColors.warning),
      DebtStatus.partial => ('Partial', AppColors.info),
      DebtStatus.paid => ('Cleared', AppColors.income),
      DebtStatus.overdue => ('Overdue', AppColors.error),
      DebtStatus.writtenOff => ('Written Off', AppColors.debtCleared),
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

// ── Edit debt bottom sheet ────────────────────────────────────────────────────

class _EditDebtSheet extends StatefulWidget {
  const _EditDebtSheet({required this.debt, required this.ref});

  final DebtModel debt;
  final WidgetRef ref;

  @override
  State<_EditDebtSheet> createState() => _EditDebtSheetState();
}

class _EditDebtSheetState extends State<_EditDebtSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _noteController;
  DateTime? _dueDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.debt.contactName);
    _noteController =
        TextEditingController(text: widget.debt.description ?? '');
    _dueDate = widget.debt.dueDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) {
      AppSnackbar.error(context, 'Name is required');
      return;
    }
    setState(() => _isLoading = true);
    try {
      final updated =
          await widget.ref.read(debtMutationProvider.notifier).update(
                widget.debt.id,
                UpdateDebtRequest(
                  contactName: _nameController.text.trim(),
                  description: _noteController.text.trim().isEmpty
                      ? null
                      : _noteController.text.trim(),
                  dueDate: _dueDate,
                ),
              );
      if (!mounted) return;
      if (updated != null) {
        final f = widget.ref.read(debtFilterProvider);
        widget.ref.invalidate(debtsProvider(f));
        Navigator.of(context).pop();
        AppSnackbar.success(context, 'Debt updated');
      } else {
        final err = widget.ref.read(debtMutationProvider).error;
        AppSnackbar.error(context, err?.toString() ?? 'Failed');
      }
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
          Text('Edit Debt', style: AppTextStyles.h4),
          const SizedBox(height: 20),
          AppTextField(
            controller: _nameController,
            label: 'Borrower Name',
            hint: 'Contact name',
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _noteController,
            label: 'Note (optional)',
            hint: 'What is this for?',
            maxLines: 2,
            textInputAction: TextInputAction.done,
            prefixIcon: const Icon(Icons.notes_rounded, size: 20),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate:
                    _dueDate ?? DateTime.now().add(const Duration(days: 7)),
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
              );
              if (picked != null) setState(() => _dueDate = picked);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              decoration: BoxDecoration(
                color: context.cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: context.cs.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 20,
                    color: context.cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _dueDate == null
                          ? 'Due date (optional)'
                          : FormatUtils.formatDate(_dueDate!),
                      style: _dueDate == null
                          ? AppTextStyles.bodyMd.copyWith(
                              color: context.cs.onSurfaceVariant,
                            )
                          : AppTextStyles.bodyMd,
                    ),
                  ),
                  if (_dueDate != null)
                    GestureDetector(
                      onTap: () => setState(() => _dueDate = null),
                      child: Icon(
                        Icons.clear_rounded,
                        size: 18,
                        color: context.cs.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Save Changes',
            onPressed: _save,
            isLoading: _isLoading,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
