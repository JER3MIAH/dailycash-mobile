import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/core/network/api_endpoints.dart';
import 'package:dailycash/src/core/network/network_providers.dart';
import 'package:dailycash/src/shared/utils/format_utils.dart';
import 'package:dailycash/src/shared/utils/parse_utils.dart';
import 'package:dailycash/src/shared/widgets/app_button.dart';
import 'package:dailycash/src/shared/widgets/app_empty_state.dart';
import 'package:dailycash/src/shared/widgets/app_loading.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WalletInfo {
  const WalletInfo({required this.balance, required this.bankName, required this.accountNumber});

  factory WalletInfo.fromJson(Map<String, dynamic> json) => WalletInfo(
        balance: parseToInt(json['balance']),
        bankName: parseToString(json['bankName']),
        accountNumber: parseToString(json['accountNumber']),
      );

  final int balance;
  final String bankName;
  final String accountNumber;
}

final _walletProvider = FutureProvider.autoDispose<WalletInfo>((ref) async {
  final client = ref.read(apiClientProvider);
  return client.get<WalletInfo>(
    ApiEndpoints.wallet,
    parser: (json) => WalletInfo.fromJson(json as Map<String, dynamic>),
  );
});

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletAsync = ref.watch(_walletProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Wallet', style: AppTextStyles.h4),
        leading: const BackButton(),
      ),
      body: walletAsync.when(
        data: (wallet) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.base),
          child: Column(
            children: [
              // ── Balance card ─────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Referral Balance',
                      style: AppTextStyles.bodyMd.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      FormatUtils.formatNaira(wallet.balance),
                      style: AppTextStyles.amountXl.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Icon(Icons.account_balance_outlined,
                            color: Colors.white70, size: 16,),
                        const SizedBox(width: 6),
                        Text(
                          '${wallet.bankName} · ${wallet.accountNumber}',
                          style: AppTextStyles.caption.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              AppButton(
                label: 'Withdraw',
                onPressed: wallet.balance > 0 ? () {} : null,
                icon: Icons.arrow_upward_rounded,
              ),
              const SizedBox(height: 12),
              Text(
                'Minimum withdrawal: ₦1,000',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        loading: () => const AppLoading(),
        error: (e, _) => AppErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(_walletProvider),
        ),
      ),
    );
  }
}
