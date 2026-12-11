import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/features/transactions/data/models/transaction_models.dart';
import 'package:dailycash/src/features/transactions/data/models/transaction_requests.dart';
import 'package:dailycash/src/features/transactions/data/providers/transactions_providers.dart';
import 'package:dailycash/src/shared/services/app_snackbar.dart';
import 'package:dailycash/src/shared/utils/validators.dart';
import 'package:dailycash/src/shared/widgets/app_button.dart';
import 'package:dailycash/src/shared/widgets/app_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _direction = 'IN';
  String? _category;
  String _paymentMethod = 'CASH';
  DateTime _date = DateTime.now();
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  List<String> get _categories => _direction == 'IN'
      ? TransactionCategories.income
      : TransactionCategories.expense;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: AppColors.primary,
              ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_category == null) {
      AppSnackbar.error(context, 'Please select a category');
      return;
    }

    final amountStr = _amountController.text.replaceAll(',', '');
    final amountNaira = double.tryParse(amountStr) ?? 0;
    final amountKobo = (amountNaira * 100).round();

    setState(() => _isLoading = true);
    try {
      final tx = await ref.read(transactionMutationProvider.notifier).create(
            CreateTransactionRequest(
              direction: _direction,
              amount: amountKobo,
              category: _category!,
              paymentMethod: _paymentMethod,
              date: _date,
              description: _descriptionController.text.trim(),
            ),
          );

      if (!mounted) return;
      if (tx != null) {
        final filter = ref.read(transactionFilterProvider);
        ref.invalidate(transactionsProvider(filter));
        AppSnackbar.success(context, 'Transaction recorded');
        Navigator.of(context).pop();
      } else {
        final err = ref.read(transactionMutationProvider).error;
        AppSnackbar.error(context, err?.toString() ?? 'Failed to save');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Transaction', style: AppTextStyles.h4),
        leading: const CloseButton(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.base),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Direction toggle ─────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: _DirectionButton(
                      label: 'Cash In',
                      icon: Icons.arrow_downward_rounded,
                      color: AppColors.income,
                      selected: _direction == 'IN',
                      onTap: () => setState(() {
                        _direction = 'IN';
                        _category = null;
                      }),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DirectionButton(
                      label: 'Cash Out',
                      icon: Icons.arrow_upward_rounded,
                      color: AppColors.expense,
                      selected: _direction == 'OUT',
                      onTap: () => setState(() {
                        _direction = 'OUT';
                        _category = null;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Amount ───────────────────────────────────────────────
              AppTextField(
                controller: _amountController,
                label: 'Amount (₦)',
                hint: '0.00',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                prefixIcon: const Icon(Icons.currency_exchange_rounded, size: 20),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                ],
                validator: Validators.amount,
              ),
              const SizedBox(height: 16),

              // ── Category ─────────────────────────────────────────────
              Text('Category', style: AppTextStyles.labelMd),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories
                    .map(
                      (c) => GestureDetector(
                        onTap: () => setState(() => _category = c),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _category == c
                                ? AppColors.primaryContainer
                                : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(
                              color: _category == c
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: Text(
                            c,
                            style: AppTextStyles.labelMd.copyWith(
                              color: _category == c
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 20),

              // ── Payment method ───────────────────────────────────────
              Text('Payment Method', style: AppTextStyles.labelMd),
              const SizedBox(height: 10),
              Row(
                children: [
                  _MethodButton(
                    label: 'Cash',
                    value: 'CASH',
                    current: _paymentMethod,
                    onTap: (v) => setState(() => _paymentMethod = v),
                  ),
                  const SizedBox(width: 8),
                  _MethodButton(
                    label: 'Transfer',
                    value: 'TRANSFER',
                    current: _paymentMethod,
                    onTap: (v) => setState(() => _paymentMethod = v),
                  ),
                  const SizedBox(width: 8),
                  _MethodButton(
                    label: 'POS',
                    value: 'POS_MACHINE',
                    current: _paymentMethod,
                    onTap: (v) => setState(() => _paymentMethod = v),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ── Date ─────────────────────────────────────────────────
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          DateFormat('EEEE, d MMMM yyyy').format(_date),
                          style: AppTextStyles.bodyMd,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Description ──────────────────────────────────────────
              AppTextField(
                controller: _descriptionController,
                label: 'Description (optional)',
                hint: 'Add a note…',
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                prefixIcon: const Icon(Icons.notes_rounded, size: 20),
              ),
              const SizedBox(height: 32),

              AppButton(
                label: 'Save Transaction',
                onPressed: _submit,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _DirectionButton extends StatelessWidget {
  const _DirectionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? color.withAlpha(20) : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? color : AppColors.textSecondary, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTextStyles.labelLg.copyWith(
                color: selected ? color : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodButton extends StatelessWidget {
  const _MethodButton({
    required this.label,
    required this.value,
    required this.current,
    required this.onTap,
  });

  final String label;
  final String value;
  final String current;
  final void Function(String) onTap;

  @override
  Widget build(BuildContext context) {
    final selected = current == value;
    return GestureDetector(
      onTap: () => onTap(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryContainer : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelMd.copyWith(
            color: selected ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
