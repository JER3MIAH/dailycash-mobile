import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/core/navigation/app_routes.dart';
import 'package:dailycash/src/features/transactions/data/models/transaction_models.dart';
import 'package:dailycash/src/features/transactions/data/providers/transactions_providers.dart';
import 'package:dailycash/src/shared/utils/format_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

void showTransactionDetailSheet(
  BuildContext context,
  WidgetRef ref, {
  required TransactionEditData editData,
  required bool isIncome,
  required int amount,
  int charge = 0,
  required DateTime createdAt,
  String? recordedBy,
  required VoidCallback onMutated,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => _TxDetailSheet(
      editData: editData,
      isIncome: isIncome,
      amount: amount,
      charge: charge,
      createdAt: createdAt,
      recordedBy: recordedBy,
      ref: ref,
      pageContext: context,
      onMutated: onMutated,
    ),
  );
}

class _TxDetailSheet extends StatefulWidget {
  const _TxDetailSheet({
    required this.editData,
    required this.isIncome,
    required this.amount,
    required this.charge,
    required this.createdAt,
    this.recordedBy,
    required this.ref,
    required this.pageContext,
    required this.onMutated,
  });

  final TransactionEditData editData;
  final bool isIncome;
  final int amount;
  final int charge;
  final DateTime createdAt;
  final String? recordedBy;
  final WidgetRef ref;
  final BuildContext pageContext;
  final VoidCallback onMutated;

  @override
  State<_TxDetailSheet> createState() => _TxDetailSheetState();
}

class _TxDetailSheetState extends State<_TxDetailSheet> {
  bool _confirmingDelete = false;
  bool _deleting = false;

  Future<void> _doDelete() async {
    setState(() => _deleting = true);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await widget.ref
        .read(transactionMutationProvider.notifier)
        .delete(widget.editData.id);
    if (!mounted) return;
    if (ok) {
      nav.pop();
      final filter = widget.ref.read(transactionFilterProvider);
      widget.ref.invalidate(transactionsProvider(filter));
      widget.onMutated();
    } else {
      setState(() {
        _deleting = false;
        _confirmingDelete = false;
      });
      messenger.showSnackBar(
        const SnackBar(content: Text('Failed to delete')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return _confirmingDelete ? _buildConfirm(context) : _buildDetail(context);
  }

  Widget _buildDetail(BuildContext context) {
    final ed = widget.editData;
    final color = widget.isIncome ? AppColors.income : AppColors.expense;
    final displayAmount = widget.charge > 0 ? widget.charge : widget.amount;

    final today = DateTime.now();
    final isBackdated = !(ed.date.year == today.year &&
        ed.date.month == today.month &&
        ed.date.day == today.day);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Handle ──────────────────────────────────────────────────
        Container(
          margin: const EdgeInsets.only(top: 10, bottom: 4),
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: context.cs.outlineVariant,
            borderRadius: BorderRadius.circular(2),
          ),
        ),

        // ── Hero ────────────────────────────────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.base,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          color: color.withAlpha(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withAlpha(35),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  widget.isIncome
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded,
                  color: color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.isIncome ? '+' : '-'}${FormatUtils.formatNaira(displayAmount)}',
                      style: AppTextStyles.amountXl.copyWith(color: color),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ed.description.isNotEmpty ? ed.description : ed.category,
                      style: AppTextStyles.bodyMd.copyWith(
                        color: context.cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── Detail rows ──────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            children: [
              _DetailRow(
                icon: Icons.label_outline_rounded,
                label: 'Category',
                value: ed.category,
              ),
              _DetailRow(
                icon: Icons.credit_card_rounded,
                label: 'Payment method',
                value: _formatMethod(ed.paymentMethod),
              ),
              _DetailRow(
                icon: Icons.calendar_today_outlined,
                label: 'Transaction date',
                value: DateFormat('d MMM yyyy').format(ed.date),
                badge: isBackdated ? 'Backdated' : null,
              ),
              _DetailRow(
                icon: Icons.access_time_rounded,
                label: 'Recorded at',
                value: DateFormat('d MMM yyyy, h:mm a')
                    .format(widget.createdAt.toLocal()),
              ),
              if (widget.charge > 0)
                _DetailRow(
                  icon: Icons.payments_outlined,
                  label: 'Customer paid',
                  value: FormatUtils.formatNaira(widget.amount),
                ),
              if (widget.recordedBy != null && widget.recordedBy!.isNotEmpty)
                _DetailRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Recorded by',
                  value: widget.recordedBy!,
                ),
            ],
          ),
        ),

        // ── Actions ──────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.base,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.pageContext.push(
                      AppRoutes.addTransaction,
                      extra: ed,
                    );
                  },
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _confirmingDelete = true),
                  icon: const Icon(Icons.delete_outline_rounded, size: 16),
                  label: const Text('Delete'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    foregroundColor: AppColors.error,
                    side: BorderSide(color: AppColors.error.withAlpha(80)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConfirm(BuildContext context) {
    final ed = widget.editData;
    final isIncome = widget.isIncome;
    final displayAmount = widget.charge > 0 ? widget.charge : widget.amount;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.errorSurface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.error,
              size: 24,
            ),
          ),
          const SizedBox(height: 16),
          Text('Delete transaction?', style: AppTextStyles.h4),
          const SizedBox(height: 6),
          Text(
            '${ed.description.isNotEmpty ? ed.description : ed.category} · '
            '${isIncome ? '+' : '-'}${FormatUtils.formatNaira(displayAmount)}',
            style: AppTextStyles.bodyMd
                .copyWith(color: context.cs.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'This cannot be undone.',
            style: AppTextStyles.caption
                .copyWith(color: context.cs.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _deleting
                      ? null
                      : () => setState(() => _confirmingDelete = false),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _deleting ? null : _doDelete,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _deleting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Delete'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  String _formatMethod(String raw) => switch (raw.toUpperCase()) {
        'CASH' => 'Cash',
        'TRANSFER' => 'Bank Transfer',
        'POS_MACHINE' => 'POS Machine',
        _ => raw,
      };
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.badge,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Icon(icon, size: 16, color: context.cs.onSurfaceVariant),
          const SizedBox(width: 10),
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: AppTextStyles.caption
                  .copyWith(color: context.cs.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: Text(value, style: AppTextStyles.labelMd),
          ),
          if (badge != null) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.debt.withAlpha(25),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                badge!,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.debt,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
