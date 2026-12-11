import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/features/analytics/data/models/analytics_models.dart';
import 'package:dailycash/src/features/analytics/data/providers/analytics_providers.dart';
import 'package:dailycash/src/shared/utils/format_utils.dart';
import 'package:dailycash/src/shared/widgets/app_loading.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(analyticsPeriodProvider);
    final summaryAsync = ref.watch(analyticsSummaryProvider(period));
    final chartAsync = ref.watch(analyticsChartProvider(period));
    final categoriesAsync = ref.watch(analyticsCategoriesProvider(period));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Analytics', style: AppTextStyles.h4),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.base),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Period selector ────────────────────────────────────────
            _PeriodSelector(
              current: period,
              onChanged: (p) =>
                  ref.read(analyticsPeriodProvider.notifier).state = p,
            ),
            const SizedBox(height: 20),

            // ── Summary cards ──────────────────────────────────────────
            summaryAsync.when(
              data: (s) => _SummaryRow(summary: s),
              loading: () => const AppShimmerBox(width: double.infinity, height: 90),
              error: (e, _) => _ErrorTile(message: e.toString()),
            ),
            const SizedBox(height: 24),

            // ── Bar chart ─────────────────────────────────────────────
            Text('Income vs Expense', style: AppTextStyles.labelLg),
            const SizedBox(height: 12),
            chartAsync.when(
              data: (c) => c.points.isEmpty
                  ? _EmptyChart()
                  : _BarChart(points: c.points),
              loading: () => const AppShimmerBox(width: double.infinity, height: 200),
              error: (e, _) => _ErrorTile(message: e.toString()),
            ),
            const SizedBox(height: 24),

            // ── Category breakdown ─────────────────────────────────────
            Text('Expense Breakdown', style: AppTextStyles.labelLg),
            const SizedBox(height: 12),
            categoriesAsync.when(
              data: (c) => c.categories.isEmpty
                  ? _EmptyCategories()
                  : _CategoryList(categories: c.categories),
              loading: () => const AppShimmerBox(width: double.infinity, height: 160),
              error: (e, _) => _ErrorTile(message: e.toString()),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({required this.current, required this.onChanged});

  final String current;
  final void Function(String) onChanged;

  static const _options = [
    ('week', 'Week'),
    ('month', 'Month'),
    ('year', 'Year'),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _options.map((o) {
        final (value, label) = o;
        final selected = current == value;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => onChanged(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary
                    : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color:
                      selected ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Text(
                label,
                style: AppTextStyles.labelMd.copyWith(
                  color: selected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.summary});

  final AnalyticsSummary summary;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            label: 'Income',
            amount: summary.totalIncome,
            color: AppColors.income,
            icon: Icons.arrow_downward_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            label: 'Expense',
            amount: summary.totalExpense,
            color: AppColors.expense,
            icon: Icons.arrow_upward_rounded,
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  final String label;
  final int amount;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: color.withAlpha(12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Text(label, style: AppTextStyles.caption),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            FormatUtils.formatNaira(amount),
            style: AppTextStyles.amountSm.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({required this.points});

  final List<ChartDataPoint> points;

  @override
  Widget build(BuildContext context) {
    final maxY = points.fold<double>(0, (m, p) {
      final max = p.income > p.expense ? p.income : p.expense;
      return max.toDouble() > m ? max.toDouble() : m;
    });

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          maxY: maxY * 1.2,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= points.length) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    points[idx].label,
                    style: AppTextStyles.caption,
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(points.length, (i) {
            final p = points[i];
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: p.income.toDouble(),
                  color: AppColors.income,
                  width: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                BarChartRodData(
                  toY: p.expense.toDouble(),
                  color: AppColors.expense,
                  width: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _CategoryList extends StatelessWidget {
  const _CategoryList({required this.categories});

  final List<CategoryBreakdown> categories;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: categories.map((c) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(c.category, style: AppTextStyles.labelMd),
                  Text(
                    FormatUtils.formatNaira(c.amount),
                    style: AppTextStyles.labelMd.copyWith(
                      color: AppColors.expense,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: LinearProgressIndicator(
                  value: c.percentage / 100,
                  minHeight: 6,
                  backgroundColor: AppColors.border,
                  color: AppColors.expense,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'No data for this period',
        style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}

class _EmptyCategories extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'No expense data for this period',
        style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}

class _ErrorTile extends StatelessWidget {
  const _ErrorTile({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        message,
        style:
            AppTextStyles.caption.copyWith(color: AppColors.error),
      ),
    );
  }
}
