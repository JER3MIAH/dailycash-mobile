import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/features/debts/data/models/debt_requests.dart';
import 'package:dailycash/src/features/debts/data/providers/debts_providers.dart';
import 'package:dailycash/src/shared/services/app_snackbar.dart';
import 'package:dailycash/src/shared/utils/validators.dart';
import 'package:dailycash/src/shared/widgets/app_button.dart';
import 'package:dailycash/src/shared/widgets/app_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class AddDebtScreen extends ConsumerStatefulWidget {
  const AddDebtScreen({super.key});

  @override
  ConsumerState<AddDebtScreen> createState() => _AddDebtScreenState();
}

class _AddDebtScreenState extends ConsumerState<AddDebtScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _direction = 'GIVEN';
  DateTime? _dueDate;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (ctx, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: AppColors.primary,
              ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final amountStr = _amountController.text.replaceAll(',', '');
    final amountNaira = double.tryParse(amountStr) ?? 0;
    final amountKobo = (amountNaira * 100).round();

    setState(() => _isLoading = true);
    try {
      final debt = await ref.read(debtMutationProvider.notifier).create(
            CreateDebtRequest(
              direction: _direction,
              amount: amountKobo,
              contactName: _nameController.text.trim(),
              description: _descriptionController.text.trim(),
              dueDate: _dueDate,
            ),
          );

      if (!mounted) return;
      if (debt != null) {
        final filter = ref.read(debtFilterProvider);
        ref.invalidate(debtsProvider(filter));
        AppSnackbar.success(context, 'Debt recorded');
        Navigator.of(context).pop();
      } else {
        final err = ref.read(debtMutationProvider).error;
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
        title: Text('Add Debt', style: AppTextStyles.h4),
        leading: const CloseButton(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.base),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Direction ────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: _DirectionButton(
                      label: 'I Lent',
                      subtitle: 'Money owed to me',
                      icon: Icons.arrow_upward_rounded,
                      color: AppColors.income,
                      selected: _direction == 'GIVEN',
                      onTap: () => setState(() => _direction = 'GIVEN'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DirectionButton(
                      label: 'I Owe',
                      subtitle: 'Money I need to pay',
                      icon: Icons.arrow_downward_rounded,
                      color: AppColors.expense,
                      selected: _direction == 'RECEIVED',
                      onTap: () => setState(() => _direction = 'RECEIVED'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Contact name ─────────────────────────────────────────
              AppTextField(
                controller: _nameController,
                label: _direction == 'GIVEN' ? 'Borrower Name' : 'Lender Name',
                hint: 'Full name',
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),

              // ── Amount ───────────────────────────────────────────────
              AppTextField(
                controller: _amountController,
                label: 'Amount (₦)',
                hint: '0.00',
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                prefixIcon:
                    const Icon(Icons.currency_exchange_rounded, size: 20),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                ],
                validator: Validators.amount,
              ),
              const SizedBox(height: 16),

              // ── Due date ─────────────────────────────────────────────
              Text('Due Date (optional)', style: AppTextStyles.labelMd),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: _pickDueDate,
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
                          _dueDate != null
                              ? DateFormat('EEEE, d MMMM yyyy').format(_dueDate!)
                              : 'No due date set',
                          style: AppTextStyles.bodyMd.copyWith(
                            color: _dueDate != null
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                      if (_dueDate != null)
                        GestureDetector(
                          onTap: () => setState(() => _dueDate = null),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        )
                      else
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
                label: 'Note (optional)',
                hint: 'What is this for?',
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                prefixIcon: const Icon(Icons.notes_rounded, size: 20),
              ),
              const SizedBox(height: 32),

              AppButton(
                label: 'Save Debt',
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
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String subtitle;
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
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? color.withAlpha(20) : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? color : AppColors.textSecondary, size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTextStyles.labelLg.copyWith(
                color: selected ? color : AppColors.textSecondary,
              ),
            ),
            Text(
              subtitle,
              style: AppTextStyles.caption.copyWith(
                color: selected ? color.withAlpha(180) : AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
