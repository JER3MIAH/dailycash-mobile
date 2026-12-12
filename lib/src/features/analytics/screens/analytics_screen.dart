import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/core/utils/haptics.dart';
import 'package:dailycash/src/features/analytics/data/models/analytics_models.dart';
import 'package:dailycash/src/features/analytics/data/providers/analytics_providers.dart';
import 'package:dailycash/src/shared/utils/format_utils.dart';
import 'package:dailycash/src/shared/widgets/app_empty_state.dart';
import 'package:dailycash/src/shared/widgets/app_loading.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(analyticsPeriodProvider);
    final dataAsync = ref.watch(analyticsPeriodDataProvider(days));

    return Scaffold(
      appBar: AppBar(
        title: Text('Analytics', style: AppTextStyles.h4),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async =>
            ref.invalidate(analyticsPeriodDataProvider(days)),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.base),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Period selector ────────────────────────────────────────
              _PeriodSelector(
                current: days,
                onChanged: (d) =>
                    ref.read(analyticsPeriodProvider.notifier).state = d,
              ).animate().fadeIn(duration: 280.ms),
              const SizedBox(height: 20),

              // ── Data ──────────────────────────────────────────────────
              dataAsync.when(
                data: (data) => _AnalyticsBody(data: data),
                loading: () => _LoadingBody(),
                error: (e, _) => AppErrorState(
                  message: e.toString(),
                  onRetry: () =>
                      ref.invalidate(analyticsPeriodDataProvider(days)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Period selector ────────────────────────────────────────────────────────────

class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({required this.current, required this.onChanged});

  final int current;
  final void Function(int) onChanged;

  static const _options = [(7, '7 days'), (30, '30 days'), (90, '90 days')];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _options.map((o) {
        final (value, label) = o;
        final selected = current == value;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () {
              Haptics.selection();
              onChanged(value);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary
                    : context.cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color:
                      selected ? AppColors.primary : context.cs.outlineVariant,
                ),
              ),
              child: Text(
                label,
                style: AppTextStyles.labelMd.copyWith(
                  color: selected ? Colors.white : context.cs.onSurfaceVariant,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Analytics body ────────────────────────────────────────────────────────────

class _AnalyticsBody extends StatelessWidget {
  const _AnalyticsBody({required this.data});

  final PeriodData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Metric cards ───────────────────────────────────────────
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                label: 'Revenue',
                amount: data.totalRevenue,
                color: AppColors.income,
                icon: Icons.arrow_downward_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                label: 'Expenses',
                amount: data.totalExpenses,
                color: AppColors.expense,
                icon: Icons.arrow_upward_rounded,
              ),
            ),
          ],
        )
            .animate(delay: 50.ms)
            .fadeIn(duration: 280.ms)
            .slideY(begin: 0.06, end: 0, duration: 280.ms),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                label: data.isProfitable ? 'Net Profit' : 'Net Loss',
                amount: data.netProfit.abs(),
                color: data.isProfitable ? AppColors.income : AppColors.expense,
                icon: data.isProfitable
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                label: 'Transactions',
                amount: null,
                count: data.transactionCount,
                color: AppColors.primary,
                icon: Icons.swap_vert_rounded,
                subtitle: data.topCategory.isNotEmpty
                    ? 'Top: ${data.topCategory}'
                    : null,
              ),
            ),
          ],
        )
            .animate(delay: 90.ms)
            .fadeIn(duration: 280.ms)
            .slideY(begin: 0.06, end: 0, duration: 280.ms),
        const SizedBox(height: 28),

        // ── Trend chart ─────────────────────────────────────────────
        Text('Revenue vs Expenses', style: AppTextStyles.labelLg)
            .animate(delay: 130.ms)
            .fadeIn(duration: 280.ms),
        const SizedBox(height: 4),
        _ChartLegend().animate(delay: 150.ms).fadeIn(duration: 280.ms),
        const SizedBox(height: 12),
        SizedBox(
          height: 180,
          child: data.trend.isEmpty
              ? _EmptyChart()
              : _TrendChart(trend: data.trend),
        )
            .animate(delay: 160.ms)
            .fadeIn(duration: 300.ms)
            .slideY(begin: 0.05, end: 0, duration: 300.ms),
        const SizedBox(height: 28),

        // ── Revenue by category ─────────────────────────────────────
        if (data.revenueByCategory.isNotEmpty) ...[
          _CategorySection(
            title: 'Revenue by Category',
            data: data.revenueByCategory,
            color: AppColors.income,
          ).animate(delay: 200.ms).fadeIn(duration: 280.ms),
          const SizedBox(height: 28),
        ],

        // ── Expenses by category ─────────────────────────────────────
        if (data.expenseByCategory.isNotEmpty) ...[
          _CategorySection(
            title: 'Expenses by Category',
            data: data.expenseByCategory,
            color: AppColors.expense,
          ).animate(delay: 240.ms).fadeIn(duration: 280.ms),
          const SizedBox(height: 20),
        ],
      ],
    );
  }
}

// ── Metric card ───────────────────────────────────────────────────────────────

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.color,
    required this.icon,
    this.amount,
    this.count,
    this.subtitle,
  });

  final String label;
  final int? amount;
  final int? count;
  final Color color;
  final IconData icon;
  final String? subtitle;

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
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.caption.copyWith(color: color),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (amount != null)
            Text(
              FormatUtils.formatNaira(amount!),
              style: AppTextStyles.amountSm.copyWith(color: color),
            )
          else
            Text(
              '$count',
              style: AppTextStyles.amountSm.copyWith(color: color),
            ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: AppTextStyles.caption
                  .copyWith(color: context.cs.onSurfaceVariant, fontSize: 10),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

// ── Chart legend ──────────────────────────────────────────────────────────────

class _ChartLegend extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        _LegendDot(color: AppColors.income, label: 'Revenue'),
        SizedBox(width: 16),
        _LegendDot(color: AppColors.expense, label: 'Expenses'),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTextStyles.caption
              .copyWith(color: context.cs.onSurfaceVariant),
        ),
      ],
    );
  }
}

// ── Trend line chart ──────────────────────────────────────────────────────────

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.trend});

  final List<TrendPoint> trend;

  @override
  Widget build(BuildContext context) {
    final revenueSpots = trend
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.revenue.toDouble()))
        .toList();
    final expenseSpots = trend
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.expenses.toDouble()))
        .toList();

    final allValues = trend
        .expand((p) => [p.revenue.toDouble(), p.expenses.toDouble()])
        .toList();
    final maxY = allValues.isEmpty
        ? 100.0
        : (allValues.reduce((a, b) => a > b ? a : b) * 1.2).ceilToDouble();

    final step = trend.length <= 7
        ? 1
        : trend.length <= 30
            ? 5
            : 15;

    return LineChart(
      LineChartData(
        maxY: maxY,
        minY: 0,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (v) => FlLine(
            color: context.cs.outlineVariant.withAlpha(60),
            strokeWidth: 1,
          ),
        ),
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
              reservedSize: 24,
              getTitlesWidget: (val, meta) {
                final idx = val.toInt();
                if (idx < 0 || idx >= trend.length || idx % step != 0) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    _fmtDate(trend[idx].date, trend.length),
                    style: AppTextStyles.caption.copyWith(fontSize: 9),
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          _buildLine(revenueSpots, AppColors.income),
          _buildLine(expenseSpots, AppColors.expense),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (spots) => spots.map((s) {
              final color =
                  s.barIndex == 0 ? AppColors.income : AppColors.expense;
              return LineTooltipItem(
                FormatUtils.formatNaira(s.y.toInt()),
                AppTextStyles.caption.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  LineChartBarData _buildLine(List<FlSpot> spots, Color color) {
    return LineChartBarData(
      spots: spots,
      color: color,
      barWidth: 2,
      isCurved: true,
      curveSmoothness: 0.3,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        color: color.withAlpha(20),
      ),
    );
  }

  static String _fmtDate(String isoDate, int totalPoints) {
    final parts = isoDate.split('-');
    if (parts.length < 3) return isoDate;
    final month = int.tryParse(parts[1]) ?? 1;
    final day = int.tryParse(parts[2]) ?? 1;
    if (totalPoints <= 7) {
      final dt = DateTime.tryParse(isoDate);
      if (dt == null) return '$day';
      const abbrev = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return abbrev[dt.weekday - 1];
    }
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[month - 1]} $day';
  }
}

// ── Category section ──────────────────────────────────────────────────────────

class _CategorySection extends StatelessWidget {
  const _CategorySection({
    required this.title,
    required this.data,
    required this.color,
  });

  final String title;
  final Map<String, int> data;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final sorted = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(6).toList();
    final maxVal = top.isNotEmpty ? top.first.value : 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.labelLg),
        const SizedBox(height: 12),
        ...top.asMap().entries.map(
              (e) => _CategoryBar(
                label: e.value.key,
                amount: e.value.value,
                fraction: maxVal > 0 ? e.value.value / maxVal : 0,
                color: color,
              )
                  .animate(delay: (e.key * 40).ms)
                  .fadeIn(duration: 260.ms)
                  .slideX(begin: 0.04, end: 0, duration: 260.ms),
            ),
      ],
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.label,
    required this.amount,
    required this.fraction,
    required this.color,
  });

  final String label;
  final int amount;
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.bodyMd,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                FormatUtils.formatNaira(amount),
                style: AppTextStyles.caption.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: fraction,
              backgroundColor: color.withAlpha(20),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty / loading states ────────────────────────────────────────────────────

class _EmptyChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'No data for this period',
        style:
            AppTextStyles.bodyMd.copyWith(color: context.cs.onSurfaceVariant),
      ),
    );
  }
}

class _LoadingBody extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: AppShimmerBox(
                width: double.infinity,
                height: 88,
                borderRadius: 16,
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: AppShimmerBox(
                width: double.infinity,
                height: 88,
                borderRadius: 16,
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: AppShimmerBox(
                width: double.infinity,
                height: 88,
                borderRadius: 16,
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: AppShimmerBox(
                width: double.infinity,
                height: 88,
                borderRadius: 16,
              ),
            ),
          ],
        ),
        SizedBox(height: 28),
        AppShimmerBox(width: 160, height: 18),
        SizedBox(height: 12),
        AppShimmerBox(width: double.infinity, height: 180, borderRadius: 12),
      ],
    );
  }
}
