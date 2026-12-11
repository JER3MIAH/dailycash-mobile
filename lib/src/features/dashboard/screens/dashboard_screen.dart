import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/core/navigation/app_routes.dart';
import 'package:dailycash/src/core/providers/auth_provider.dart';
import 'package:dailycash/src/core/utils/haptics.dart';
import 'package:dailycash/src/features/dashboard/data/models/dashboard_models.dart';
import 'package:dailycash/src/features/dashboard/data/providers/dashboard_providers.dart';
import 'package:dailycash/src/features/transactions/data/models/transaction_models.dart';
import 'package:dailycash/src/features/transactions/widgets/transaction_detail_sheet.dart';
import 'package:dailycash/src/shared/utils/format_utils.dart';
import 'package:dailycash/src/shared/widgets/app_card.dart';
import 'package:dailycash/src/shared/widgets/app_empty_state.dart';
import 'package:dailycash/src/shared/widgets/app_loading.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final summaryAsync = ref.watch(dashboardProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => ref.invalidate(dashboardProvider),
          child: CustomScrollView(
            slivers: [
              // ── Header ──────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.base,
                    AppSpacing.base,
                    AppSpacing.base,
                    0,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _greeting(),
                              style: AppTextStyles.bodyMd.copyWith(
                                color: context.cs.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              user?.name.split(' ').first ?? 'there',
                              style: AppTextStyles.h2,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.notifications_outlined),
                        onPressed: () {},
                        color: context.cs.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),

              // ── Summary card ─────────────────────────────────────────
              SliverToBoxAdapter(
                child: summaryAsync.when(
                  data: (summary) => _SummaryCard(summary: summary)
                      .animate()
                      .fadeIn(duration: 350.ms)
                      .slideY(begin: 0.08, end: 0, duration: 350.ms),
                  loading: () => const Padding(
                    padding: EdgeInsets.all(AppSpacing.base),
                    child: AppShimmerBox(width: double.infinity, height: 180),
                  ),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ),

              // ── Quick actions ─────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.base,
                    AppSpacing.base,
                    AppSpacing.base,
                    0,
                  ),
                  child: _QuickActions()
                      .animate(delay: 120.ms)
                      .fadeIn(duration: 350.ms)
                      .slideY(begin: 0.08, end: 0, duration: 350.ms),
                ),
              ),

              // ── Recent transactions header ─────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.base,
                    AppSpacing.xl,
                    AppSpacing.base,
                    AppSpacing.sm,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Recent Transactions', style: AppTextStyles.h4),
                      TextButton(
                        onPressed: () => context.go(AppRoutes.transactions),
                        child: Text(
                          'See all',
                          style: AppTextStyles.labelMd
                              .copyWith(color: AppColors.primary),
                        ),
                      ),
                    ],
                  ).animate(delay: 180.ms).fadeIn(duration: 300.ms),
                ),
              ),

              // ── Recent transactions list ───────────────────────────────
              summaryAsync.when(
                data: (summary) => summary.recentTransactions.isEmpty
                    ? const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.xl),
                          child: AppEmptyState(
                            title: 'No transactions yet',
                            subtitle:
                                'Tap the + button to record your first transaction',
                            icon: Icons.receipt_long_outlined,
                          ),
                        ),
                      )
                    : SliverList.separated(
                        itemCount: summary.recentTransactions.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1, indent: 56),
                        itemBuilder: (context, i) => _TransactionTile(
                          item: summary.recentTransactions[i],
                        )
                            .animate(delay: (220 + i * 50).ms)
                            .fadeIn(duration: 280.ms)
                            .slideX(begin: 0.04, end: 0, duration: 280.ms),
                      ),
                loading: () => SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.base,
                    ),
                    child: Column(
                      children: List.generate(
                        3,
                        (_) => const Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: AppShimmerBox(
                            width: double.infinity,
                            height: 64,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                error: (e, __) => SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Center(
                      child: Text(
                        e.toString(),
                        style: AppTextStyles.bodyMd.copyWith(
                          color: context.cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'dashboard_fab',
        onPressed: () {
          Haptics.medium();
          context.push(AppRoutes.addTransaction);
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.base),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          gradient: AppColors.cardGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppColors.elevatedShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Today\'s Cash Flow',
              style: AppTextStyles.labelMd.copyWith(
                color: Colors.white.withAlpha(180),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              FormatUtils.formatNaira(summary.todayNet),
              style: AppTextStyles.amountXl.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _StatChip(
                    label: 'Cash In',
                    value: FormatUtils.formatNaira(summary.todayIn),
                    color: AppColors.income,
                    icon: Icons.arrow_downward_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatChip(
                    label: 'Cash Out',
                    value: FormatUtils.formatNaira(summary.todayOut),
                    color: AppColors.expense,
                    icon: Icons.arrow_upward_rounded,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withAlpha(40),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 14),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white.withAlpha(160),
                  ),
                ),
                Text(
                  value,
                  style: AppTextStyles.amountSm.copyWith(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.base),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick Actions', style: AppTextStyles.h4),
          const SizedBox(height: 14),
          Row(
            children: [
              _QuickAction(
                icon: Icons.add_circle_outline_rounded,
                label: 'Add\nIncome',
                color: AppColors.income,
                onTap: () =>
                    context.push(AppRoutes.addTransaction, extra: 'IN'),
              ),
              _QuickAction(
                icon: Icons.remove_circle_outline_rounded,
                label: 'Add\nExpense',
                color: AppColors.expense,
                onTap: () =>
                    context.push(AppRoutes.addTransaction, extra: 'OUT'),
              ),
              _QuickAction(
                icon: Icons.person_add_alt_1_outlined,
                label: 'Add\nDebt',
                color: AppColors.debt,
                onTap: () => context.push(AppRoutes.addDebt),
              ),
              _QuickAction(
                icon: Icons.contacts_outlined,
                label: 'Contacts',
                color: AppColors.info,
                onTap: () => context.push(AppRoutes.contacts),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: () {
          Haptics.light();
          onTap();
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TransactionTile extends ConsumerWidget {
  const _TransactionTile({required this.item});

  final RecentTransactionItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isIncome = item.isIncome;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      onTap: () => showTransactionDetailSheet(
        context,
        ref,
        editData: TransactionEditData(
          id: item.id,
          direction: item.direction,
          amount: item.amount,
          charge: item.charge,
          category: item.category,
          description: item.description,
          paymentMethod: item.paymentMethod,
          date: item.date,
        ),
        isIncome: isIncome,
        amount: item.amount,
        charge: item.charge,
        createdAt: item.createdAt,
        onMutated: () => ref.invalidate(dashboardProvider),
      ),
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
          isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
          color: isIncome ? AppColors.income : AppColors.expense,
          size: 18,
        ),
      ),
      title: Text(item.category, style: AppTextStyles.labelLg),
      subtitle: Text(
        item.description.isNotEmpty
            ? item.description
            : FormatUtils.formatRelativeDate(item.date),
        style:
            AppTextStyles.caption.copyWith(color: context.cs.onSurfaceVariant),
      ),
      trailing: Text(
        '${isIncome ? '+' : '-'}${FormatUtils.formatNaira(item.amount)}',
        style: AppTextStyles.amountSm.copyWith(
          color: isIncome ? AppColors.income : AppColors.expense,
        ),
      ),
    );
  }
}
