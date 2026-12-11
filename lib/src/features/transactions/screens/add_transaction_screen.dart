import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/features/debts/data/models/debt_requests.dart';
import 'package:dailycash/src/features/debts/data/providers/debts_providers.dart';
import 'package:dailycash/src/features/transactions/data/models/transaction_models.dart';
import 'package:dailycash/src/features/transactions/data/models/transaction_requests.dart';
import 'package:dailycash/src/features/transactions/data/providers/transactions_providers.dart';
import 'package:dailycash/src/shared/services/app_snackbar.dart';
import 'package:dailycash/src/shared/utils/format_utils.dart';
import 'package:dailycash/src/shared/utils/validators.dart';
import 'package:dailycash/src/shared/widgets/app_button.dart';
import 'package:dailycash/src/shared/widgets/app_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key, this.initialDirection, this.editData});

  final String? initialDirection;
  final TransactionEditData? editData;

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _chargeController = TextEditingController();
  final _costOfGoodsController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _amountPaidController = TextEditingController();

  late String _direction;
  String? _category;
  String _paymentMethod = 'CASH';
  DateTime _date = DateTime.now();
  bool _isCreditSale = false;
  bool _showMoreDetails = false;
  bool _isLoading = false;

  bool get _isPosLike =>
      _direction == 'IN' && (_category == 'POS' || _category == 'Transfer');

  double get _amountNaira =>
      double.tryParse(_amountController.text.replaceAll(',', '')) ?? 0;

  double get _amountPaidNaira =>
      double.tryParse(_amountPaidController.text.replaceAll(',', '')) ?? 0;

  int get _debtBalanceKobo {
    final debt = (_amountNaira - _amountPaidNaira) * 100;
    return debt.round().clamp(0, (_amountNaira * 100).round());
  }

  bool get _fullyPaid => _amountNaira > 0 && _amountPaidNaira >= _amountNaira;

  bool get _isEditing => widget.editData != null;

  @override
  void initState() {
    super.initState();
    final edit = widget.editData;
    if (edit != null) {
      _direction = edit.direction;
      _category = edit.category;
      _paymentMethod = edit.paymentMethod;
      _date = edit.date;
      _amountController.text = _koboToStr(edit.amount);
      if (edit.charge > 0) _chargeController.text = _koboToStr(edit.charge);
      if (edit.costOfGoods > 0) {
        _costOfGoodsController.text = _koboToStr(edit.costOfGoods);
      }
      _descriptionController.text = edit.description;
      final today = DateTime.now();
      _showMoreDetails = edit.description.isNotEmpty ||
          edit.costOfGoods > 0 ||
          !(edit.date.year == today.year &&
              edit.date.month == today.month &&
              edit.date.day == today.day);
    } else {
      _direction = widget.initialDirection ?? 'IN';
    }
    _amountController.addListener(() => setState(() {}));
    _amountPaidController.addListener(() => setState(() {}));
  }

  static String _koboToStr(int kobo) =>
      (kobo / 100).toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '');

  @override
  void dispose() {
    _amountController.dispose();
    _chargeController.dispose();
    _costOfGoodsController.dispose();
    _descriptionController.dispose();
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _amountPaidController.dispose();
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
          colorScheme: Theme.of(context)
              .colorScheme
              .copyWith(primary: AppColors.primary),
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
    if (_isCreditSale && _customerNameController.text.trim().isEmpty) {
      AppSnackbar.error(context, 'Customer name is required for credit sales');
      return;
    }

    final amountKobo = (_amountNaira * 100).round();
    final chargeNaira =
        double.tryParse(_chargeController.text.replaceAll(',', '')) ?? 0;
    final chargeKobo = (chargeNaira * 100).round();
    final cogNaira =
        double.tryParse(_costOfGoodsController.text.replaceAll(',', '')) ?? 0;
    final cogKobo = (cogNaira * 100).round();

    setState(() => _isLoading = true);
    try {
      if (_isEditing) {
        final ok = await ref.read(transactionMutationProvider.notifier).update(
              widget.editData!.id,
              UpdateTransactionRequest(
                direction: _direction,
                amount: amountKobo,
                category: _category!,
                paymentMethod: _paymentMethod,
                date: _date,
                description: _descriptionController.text.trim(),
                charge: _isPosLike ? chargeKobo : 0,
                costOfGoods: cogKobo,
              ),
            );
        if (!mounted) return;
        if (ok) {
          final filter = ref.read(transactionFilterProvider);
          ref.invalidate(transactionsProvider(filter));
          AppSnackbar.success(context, 'Transaction updated');
          Navigator.of(context).pop();
        } else {
          final err = ref.read(transactionMutationProvider).error;
          AppSnackbar.error(context, err?.toString() ?? 'Failed to update');
        }
        return;
      }

      final amountPaidKobo = (_amountPaidNaira * 100).round();
      final debtBalance = (amountKobo - amountPaidKobo).clamp(0, amountKobo);
      final isCreditDebt = _isCreditSale && debtBalance > 0;

      final tx = await ref.read(transactionMutationProvider.notifier).create(
            CreateTransactionRequest(
              direction: _direction,
              amount: amountKobo,
              category: _category!,
              paymentMethod: _paymentMethod,
              date: _date,
              description: _descriptionController.text.trim(),
              charge: _isPosLike && chargeKobo > 0 ? chargeKobo : null,
              costOfGoods: cogKobo > 0 ? cogKobo : null,
              isCredit: _isCreditSale ? true : null,
              amountPaid: isCreditDebt ? amountPaidKobo : null,
              contactName:
                  _isCreditSale ? _customerNameController.text.trim() : null,
              contactPhone: _isCreditSale &&
                      _customerPhoneController.text.trim().isNotEmpty
                  ? _customerPhoneController.text.trim()
                  : null,
            ),
          );

      if (!mounted) return;
      if (tx != null) {
        if (isCreditDebt) {
          await ref.read(debtMutationProvider.notifier).create(
                CreateDebtRequest(
                  direction: 'GIVEN',
                  amount: debtBalance,
                  contactName: _customerNameController.text.trim(),
                  description: _descriptionController.text.trim().isNotEmpty
                      ? _descriptionController.text.trim()
                      : 'Sold on credit',
                  dueDate: null,
                ),
              );
          if (!mounted) return;
          final debtFilter = ref.read(debtFilterProvider);
          ref.invalidate(debtsProvider(debtFilter));
        }

        final filter = ref.read(transactionFilterProvider);
        ref.invalidate(transactionsProvider(filter));
        if (!mounted) return;
        AppSnackbar.success(
          context,
          isCreditDebt ? 'Sale & debt recorded' : 'Transaction recorded',
        );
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
    final accentColor =
        _direction == 'IN' ? AppColors.income : AppColors.expense;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Transaction' : 'Add Transaction',
          style: AppTextStyles.h4,
        ),
        leading: const CloseButton(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.base),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Income / Expense toggle ──────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: _DirectionButton(
                      label: 'Income',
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
                      label: 'Expense',
                      icon: Icons.arrow_upward_rounded,
                      color: AppColors.expense,
                      selected: _direction == 'OUT',
                      onTap: () => setState(() {
                        _direction = 'OUT';
                        _category = null;
                        _isCreditSale = false;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Category ─────────────────────────────────────────────
              Text('Category', style: AppTextStyles.labelMd),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories
                    .map(
                      (c) => _CategoryChip(
                        label: c,
                        selected: _category == c,
                        color: accentColor,
                        onTap: () => setState(() {
                          _category = c;
                          if (!_isPosLike) _chargeController.clear();
                        }),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 20),

              // ── Amount ───────────────────────────────────────────────
              AppTextField(
                controller: _amountController,
                label: _isPosLike ? "Customer's amount (₦)" : 'Amount (₦)',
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

              // ── Your fee (POS / Transfer income only) ────────────────
              if (_isPosLike) ...[
                AppTextField(
                  controller: _chargeController,
                  label: 'Your fee (₦)',
                  hint: 'e.g. 100',
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  prefixIcon: const Icon(Icons.percent_rounded, size: 20),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                  ],
                ),
                const SizedBox(height: 16),
              ],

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

              // ── More details toggle ──────────────────────────────────
              GestureDetector(
                onTap: () =>
                    setState(() => _showMoreDetails = !_showMoreDetails),
                child: Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: context.cs.outlineVariant,
                        height: 1,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Text(
                            'More details',
                            style: AppTextStyles.caption
                                .copyWith(color: context.cs.onSurfaceVariant),
                          ),
                          const SizedBox(width: 4),
                          AnimatedRotation(
                            duration: const Duration(milliseconds: 200),
                            turns: _showMoreDetails ? 0.5 : 0,
                            child: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 16,
                              color: context.cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: context.cs.outlineVariant,
                        height: 1,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Expandable details ───────────────────────────────────
              if (_showMoreDetails) ...[
                const SizedBox(height: 20),
                AppTextField(
                  controller: _descriptionController,
                  label: 'Description (optional)',
                  hint: 'Add a note…',
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  prefixIcon: const Icon(Icons.notes_rounded, size: 20),
                ),
                const SizedBox(height: 16),
                // Date picker
                GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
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
                            DateFormat('EEEE, d MMMM yyyy').format(_date),
                            style: AppTextStyles.bodyMd,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: context.cs.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
                // Cost of goods (income only, non-credit)
                if (_direction == 'IN' && !_isCreditSale) ...[
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _costOfGoodsController,
                    label: 'Cost of goods (₦) — optional',
                    hint: '0',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.next,
                    prefixIcon:
                        const Icon(Icons.inventory_2_outlined, size: 20),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                    ],
                  ),
                ],
                // Sold on credit toggle (income only, new transactions only)
                if (_direction == 'IN' && !_isEditing) ...[
                  const SizedBox(height: 16),
                  _CreditSaleSection(
                    isCredit: _isCreditSale,
                    debtBalanceKobo: _debtBalanceKobo,
                    fullyPaid: _fullyPaid,
                    hasAmount: _amountNaira > 0,
                    amountPaidController: _amountPaidController,
                    customerNameController: _customerNameController,
                    customerPhoneController: _customerPhoneController,
                    onToggle: () => setState(() {
                      _isCreditSale = !_isCreditSale;
                      if (!_isCreditSale) {
                        _amountPaidController.clear();
                        _customerNameController.clear();
                        _customerPhoneController.clear();
                        _costOfGoodsController.clear();
                      }
                    }),
                  ),
                ],
              ],

              const SizedBox(height: 32),
              AppButton(
                label: _isEditing
                    ? 'Save Changes'
                    : (_isCreditSale && _debtBalanceKobo > 0)
                        ? 'Record Sale & Debt'
                        : 'Save Transaction',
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

// ── Sold on credit card ──────────────────────────────────────────────────────

class _CreditSaleSection extends StatelessWidget {
  const _CreditSaleSection({
    required this.isCredit,
    required this.debtBalanceKobo,
    required this.fullyPaid,
    required this.hasAmount,
    required this.amountPaidController,
    required this.customerNameController,
    required this.customerPhoneController,
    required this.onToggle,
  });

  final bool isCredit;
  final int debtBalanceKobo;
  final bool fullyPaid;
  final bool hasAmount;
  final TextEditingController amountPaidController;
  final TextEditingController customerNameController;
  final TextEditingController customerPhoneController;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: isCredit
            ? AppColors.debt.withAlpha(15)
            : context.cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCredit
              ? AppColors.debt.withAlpha(100)
              : context.cs.outlineVariant,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isCredit
                          ? AppColors.debt.withAlpha(30)
                          : context.cs.surfaceContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.credit_card_rounded,
                      size: 18,
                      color: isCredit
                          ? AppColors.debt
                          : context.cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sold on credit?',
                          style: AppTextStyles.labelMd.copyWith(
                            color: isCredit ? AppColors.debt : null,
                          ),
                        ),
                        Text(
                          "Customer hasn't paid in full",
                          style: AppTextStyles.caption.copyWith(
                            color: context.cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: isCredit,
                    onChanged: (_) => onToggle(),
                    activeThumbColor: AppColors.debt,
                  ),
                ],
              ),
            ),
          ),
          if (isCredit) ...[
            Divider(height: 1, color: AppColors.debt.withAlpha(60)),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  AppTextField(
                    controller: amountPaidController,
                    label: 'Amount paid upfront (₦)',
                    hint: '0',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.next,
                    prefixIcon: const Icon(Icons.payments_outlined, size: 20),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                    ],
                  ),
                  if (hasAmount) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: fullyPaid
                            ? AppColors.income.withAlpha(20)
                            : AppColors.debt.withAlpha(20),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            fullyPaid
                                ? Icons.check_circle_outline_rounded
                                : Icons.info_outline_rounded,
                            size: 14,
                            color:
                                fullyPaid ? AppColors.income : AppColors.debt,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              fullyPaid
                                  ? 'Fully paid — no debt will be created'
                                  : '${FormatUtils.formatNaira(debtBalanceKobo)} will be recorded as owed to you',
                              style: AppTextStyles.caption.copyWith(
                                color: fullyPaid
                                    ? AppColors.income
                                    : AppColors.debt,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: customerNameController,
                    label: 'Customer name',
                    hint: 'Who owes you?',
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    prefixIcon:
                        const Icon(Icons.person_outline_rounded, size: 20),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Customer name is required'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: customerPhoneController,
                    label: 'Phone number (optional)',
                    hint: '08012345678',
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Supporting widgets ───────────────────────────────────────────────────────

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
          color: selected
              ? color.withAlpha(20)
              : context.cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color : context.cs.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected ? color : context.cs.onSurfaceVariant,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTextStyles.labelLg.copyWith(
                color: selected ? color : context.cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? color.withAlpha(20)
              : context.cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected ? color : context.cs.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelMd.copyWith(
            color: selected ? color : context.cs.onSurface,
          ),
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
          color: selected
              ? context.cs.primaryContainer
              : context.cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected ? AppColors.primary : context.cs.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelMd.copyWith(
            color: selected ? AppColors.primary : context.cs.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
