import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/core/network/api_endpoints.dart';
import 'package:dailycash/src/core/network/network_providers.dart';
import 'package:dailycash/src/core/providers/auth_provider.dart';
import 'package:dailycash/src/shared/utils/format_utils.dart';
import 'package:dailycash/src/shared/utils/parse_utils.dart';
import 'package:dailycash/src/shared/widgets/app_empty_state.dart';
import 'package:dailycash/src/shared/widgets/app_loading.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WalletHistoryItem {
  const WalletHistoryItem({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.createdAt,
  });

  factory WalletHistoryItem.fromJson(Map<String, dynamic> json) =>
      WalletHistoryItem(
        id: parseToString(json['id']),
        type: parseToString(json['type']),
        amount: parseToInt(json['amount']),
        description: parseToString(
          json['description'] ?? json['note'] ?? json['reason'] ?? '',
        ),
        createdAt: parseToDateTimeOrNow(json['createdAt'] ?? json['date']),
      );

  final String id;
  final String type;
  final int amount;
  final String description;
  final DateTime createdAt;

  bool get isCredit =>
      type == 'CREDIT' || type == 'EARNING' || type == 'REFERRAL';
}

final _walletHistoryProvider =
    FutureProvider.autoDispose<List<WalletHistoryItem>>((ref) async {
  final client = ref.read(apiClientProvider);
  return client.get<List<WalletHistoryItem>>(
    ApiEndpoints.walletHistory,
    parser: (json) {
      final raw =
          json is List ? json : (json as Map<String, dynamic>)['data'] ?? json;
      return parseToList(raw as List, WalletHistoryItem.fromJson);
    },
  );
});

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(authProvider).user?.referralBalance ?? 0;
    final historyAsync = ref.watch(_walletHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Wallet', style: AppTextStyles.h4),
        leading: const BackButton(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Balance card ───────────────────────────────────────────────
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(AppSpacing.base),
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
                  style: AppTextStyles.bodyMd.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Text(
                  FormatUtils.formatNaira(balance),
                  style: AppTextStyles.amountXl.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 20),
                _WithdrawButton(
                  enabled: balance >= 100000,
                  onPressed: () {},
                ),
                const SizedBox(height: 8),
                Text(
                  'Minimum withdrawal: ₦1,000',
                  style: AppTextStyles.caption.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),

          // ── History label ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base,
              AppSpacing.sm,
              AppSpacing.base,
              AppSpacing.sm,
            ),
            child: Text('Transaction History', style: AppTextStyles.h4),
          ),

          // ── History list ───────────────────────────────────────────────
          Expanded(
            child: historyAsync.when(
              data: (items) => items.isEmpty
                  ? const AppEmptyState(
                      title: 'No history yet',
                      subtitle: 'Your wallet transactions will appear here',
                      icon: Icons.account_balance_wallet_outlined,
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () async =>
                          ref.invalidate(_walletHistoryProvider),
                      child: ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, i) => _HistoryTile(item: items[i]),
                      ),
                    ),
              loading: () => _WalletHistoryShimmer(),
              error: (e, _) => AppErrorState(
                message: e.toString(),
                onRetry: () => ref.invalidate(_walletHistoryProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WithdrawButton extends StatelessWidget {
  const _WithdrawButton({required this.enabled, required this.onPressed});

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final contentColor =
        enabled ? AppColors.primary : Colors.white.withAlpha(160);
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          disabledBackgroundColor: Colors.white.withAlpha(50),
          foregroundColor: AppColors.primary,
          disabledForegroundColor: Colors.white.withAlpha(160),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.arrow_upward_rounded, size: 18, color: contentColor),
            const SizedBox(width: 8),
            Text(
              'Withdraw',
              style: AppTextStyles.buttonLg.copyWith(color: contentColor),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.item});

  final WalletHistoryItem item;

  @override
  Widget build(BuildContext context) {
    final isCredit = item.isCredit;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.xs,
      ),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isCredit
              ? AppColors.income.withAlpha(20)
              : AppColors.expense.withAlpha(20),
          shape: BoxShape.circle,
        ),
        child: Icon(
          isCredit ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
          color: isCredit ? AppColors.income : AppColors.expense,
          size: 18,
        ),
      ),
      title: Text(item.type, style: AppTextStyles.labelLg),
      subtitle: Text(
        item.description.isNotEmpty
            ? item.description
            : FormatUtils.formatRelativeDate(item.createdAt),
        style: AppTextStyles.caption,
      ),
      trailing: Text(
        '${isCredit ? '+' : '-'}${FormatUtils.formatNaira(item.amount)}',
        style: AppTextStyles.amountSm.copyWith(
          color: isCredit ? AppColors.income : AppColors.expense,
        ),
      ),
    );
  }
}

class _WalletHistoryShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: 5,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, __) => const Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: 10,
        ),
        child: Row(
          children: [
            AppShimmerBox(width: 40, height: 40, borderRadius: 20),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppShimmerBox(width: double.infinity, height: 14),
                  SizedBox(height: 6),
                  AppShimmerBox(width: 100, height: 12),
                ],
              ),
            ),
            SizedBox(width: 12),
            AppShimmerBox(width: 80, height: 16),
          ],
        ),
      ),
    );
  }
}
