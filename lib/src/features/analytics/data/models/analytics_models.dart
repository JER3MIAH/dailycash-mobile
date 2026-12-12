import 'package:dailycash/src/shared/utils/parse_utils.dart';

class TrendPoint {
  const TrendPoint({
    required this.date,
    required this.revenue,
    required this.expenses,
  });

  factory TrendPoint.fromJson(Map<String, dynamic> json) => TrendPoint(
        date: parseToString(json['date']),
        revenue: parseToInt(json['revenue']),
        expenses: parseToInt(json['expenses']),
      );

  final String date;
  final int revenue;
  final int expenses;
}

class PeriodData {
  const PeriodData({
    required this.totalRevenue,
    required this.totalExpenses,
    required this.netProfit,
    required this.transactionCount,
    required this.avgTransaction,
    required this.topCategory,
    required this.revenueByCategory,
    required this.expenseByCategory,
    required this.trend,
  });

  factory PeriodData.fromJson(Map<String, dynamic> json) {
    Map<String, int> parseCat(dynamic raw) {
      if (raw == null || raw is! Map) return {};
      return (raw as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, (v as num?)?.toInt() ?? 0));
    }

    return PeriodData(
      totalRevenue: parseToInt(json['totalRevenue']),
      totalExpenses: parseToInt(json['totalExpenses']),
      netProfit: parseToInt(json['netProfit']),
      transactionCount: parseToInt(json['transactionCount']),
      avgTransaction: parseToInt(json['avgTransaction']),
      topCategory: parseToString(json['topCategory']),
      revenueByCategory: parseCat(json['revenueByCategory']),
      expenseByCategory: parseCat(json['expenseByCategory']),
      trend: parseToList(json['trend'] ?? [], TrendPoint.fromJson),
    );
  }

  final int totalRevenue;
  final int totalExpenses;
  final int netProfit;
  final int transactionCount;
  final int avgTransaction;
  final String topCategory;
  final Map<String, int> revenueByCategory;
  final Map<String, int> expenseByCategory;
  final List<TrendPoint> trend;

  bool get isProfitable => netProfit >= 0;
}
