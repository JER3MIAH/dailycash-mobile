import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/core/providers/auth_provider.dart';
import 'package:dailycash/src/shared/services/app_snackbar.dart';
import 'package:dailycash/src/shared/utils/validators.dart';
import 'package:dailycash/src/shared/widgets/app_button.dart';
import 'package:dailycash/src/shared/widgets/app_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BusinessSetupScreen extends ConsumerStatefulWidget {
  const BusinessSetupScreen({super.key});

  @override
  ConsumerState<BusinessSetupScreen> createState() =>
      _BusinessSetupScreenState();
}

class _BusinessSetupScreenState extends ConsumerState<BusinessSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _selectedType = 'SHOP';
  bool _isLoading = false;

  static const _types = [
    _BusinessType('SHOP', 'Shop / Retail', Icons.storefront_rounded),
    _BusinessType('POS', 'POS Operator', Icons.point_of_sale_rounded),
    _BusinessType('TRADER', 'Trader / Market', Icons.shopping_bag_rounded),
    _BusinessType('SERVICE', 'Service Provider', Icons.build_circle_rounded),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _setup() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(authProvider.notifier).setupBusiness(
            name: _nameController.text,
            type: _selectedType,
          );
    } catch (e) {
      if (mounted) AppSnackbar.error(context, e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.business_center_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 24),
                Text('Set up your business', style: AppTextStyles.h1),
                const SizedBox(height: 8),
                Text(
                  'Tell us about your business to get started',
                  style: AppTextStyles.bodyLg
                      .copyWith(color: context.cs.onSurfaceVariant),
                ),
                const SizedBox(height: 36),
                AppTextField(
                  controller: _nameController,
                  label: 'Business name',
                  hint: 'e.g. Adaeze Boutique',
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  prefixIcon: const Icon(Icons.business_outlined, size: 20),
                  validator: Validators.businessName,
                ),
                const SizedBox(height: 24),
                Text('Business type', style: AppTextStyles.h4),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: _types.map((t) {
                    final selected = _selectedType == t.value;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedType = t.value),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        decoration: BoxDecoration(
                          color: selected
                              ? context.cs.primaryContainer
                              : context.cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : context.cs.outlineVariant,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              t.icon,
                              color: selected
                                  ? AppColors.primary
                                  : context.cs.onSurfaceVariant,
                              size: 26,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              t.label,
                              style: AppTextStyles.labelMd.copyWith(
                                color: selected
                                    ? AppColors.primary
                                    : context.cs.onSurface,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 40),
                AppButton(
                  label: 'Continue',
                  onPressed: _setup,
                  isLoading: _isLoading,
                  trailingIcon: Icons.arrow_forward_rounded,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BusinessType {
  const _BusinessType(this.value, this.label, this.icon);

  final String value;
  final String label;
  final IconData icon;
}
