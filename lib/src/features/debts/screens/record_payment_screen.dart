import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/features/debts/data/models/debt_models.dart';
import 'package:dailycash/src/features/debts/data/models/debt_requests.dart';
import 'package:dailycash/src/features/debts/data/providers/debts_providers.dart';
import 'package:dailycash/src/shared/services/app_snackbar.dart';
import 'package:dailycash/src/shared/utils/format_utils.dart';
import 'package:dailycash/src/shared/utils/validators.dart';
import 'package:dailycash/src/shared/widgets/app_button.dart';
import 'package:dailycash/src/shared/widgets/app_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RecordPaymentScreen extends ConsumerStatefulWidget {
  const RecordPaymentScreen({super.key, required this.debt});

  final DebtModel debt;

  @override
  ConsumerState<RecordPaymentScreen> createState() =>
      _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends ConsumerState<RecordPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final amountStr = _amountController.text.replaceAll(',', '');
    final amountNaira = double.tryParse(amountStr) ?? 0;
    final amountKobo = (amountNaira * 100).round();

    final balance = widget.debt.balance;
    if (amountKobo > balance) {
      AppSnackbar.error(
        context,
        'Amount exceeds balance of ${FormatUtils.formatNaira(balance)}',
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final updated = await ref.read(debtMutationProvider.notifier).repay(
            widget.debt.id,
            RecordRepaymentRequest(amount: amountKobo),
          );

      if (!mounted) return;
      if (updated != null) {
        final filter = ref.read(debtFilterProvider);
        ref.invalidate(debtsProvider(filter));
        AppSnackbar.success(context, 'Payment recorded');
        Navigator.of(context).pop();
      } else {
        final err = ref.read(debtMutationProvider).error;
        AppSnackbar.error(context, err?.toString() ?? 'Failed to record');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final debt = widget.debt;
    final isGiven = debt.isGiven;
    final color = isGiven ? AppColors.income : AppColors.expense;

    return Scaffold(
      appBar: AppBar(
        title: Text('Record Payment', style: AppTextStyles.h4),
        leading: const CloseButton(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.base),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Debt summary card ────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(AppSpacing.base),
              decoration: BoxDecoration(
                color: color.withAlpha(12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withAlpha(60)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withAlpha(25),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person_outline_rounded,
                      color: color,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          debt.contactName,
                          style: AppTextStyles.labelLg,
                        ),
                        Text(
                          isGiven ? 'Owes you' : 'You owe',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        FormatUtils.formatNaira(debt.amount),
                        style: AppTextStyles.amountSm.copyWith(
                          color: context.cs.onSurfaceVariant,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      Text(
                        FormatUtils.formatNaira(debt.balance),
                        style: AppTextStyles.amountSm.copyWith(color: color),
                      ),
                      Text('remaining', style: AppTextStyles.caption),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // ── Amount ───────────────────────────────────────────────
            Form(
              key: _formKey,
              child: AppTextField(
                controller: _amountController,
                label: 'Payment Amount (₦)',
                hint: '0.00',
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.done,
                prefixIcon:
                    const Icon(Icons.currency_exchange_rounded, size: 20),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                ],
                validator: Validators.amount,
              ),
            ),
            const SizedBox(height: 12),

            // ── Full amount shortcut ──────────────────────────────────
            GestureDetector(
              onTap: () => _amountController.text =
                  (debt.balance / 100).toStringAsFixed(2),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: context.cs.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Pay full balance — ${FormatUtils.formatNaira(debt.balance)}',
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),

            AppButton(
              label: 'Record Payment',
              onPressed: _submit,
              isLoading: _isLoading,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
