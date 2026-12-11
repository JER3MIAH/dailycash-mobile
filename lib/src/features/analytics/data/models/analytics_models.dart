import 'package:dailycash/src/shared/utils/parse_utils.dart';

class AnalyticsSummary {
  const AnalyticsSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.netBalance,
    required this.transactionCount,
    required this.period,
  });

  factory AnalyticsSummary.fromJson(Map<String, dynamic> json) =>
      AnalyticsSummary(
        totalIncome: parseToInt(json['totalIncome']),
        totalExpense: parseToInt(json['totalExpense']),
        netBalance: parseToInt(json['netBalance']),
        transactionCount: parseToInt(json['transactionCount']),
        period: parseToString(json['period']),
      );

  final int totalIncome;
  final int totalExpense;
  final int netBalance;
  final int transactionCount;
  final String period;
}

class ChartDataPoint {
  const ChartDataPoint({
    required this.label,
    required this.income,
    required this.expense,
  });

  factory ChartDataPoint.fromJson(Map<String, dynamic> json) => ChartDataPoint(
        label: parseToString(json['label']),
        income: parseToInt(json['income']),
        expense: parseToInt(json['expense']),
      );

  final String label;
  final int income;
  final int expense;
}

class AnalyticsChartResponse {
  const AnalyticsChartResponse({required this.points});

  factory AnalyticsChartResponse.fromJson(Map<String, dynamic> json) =>
      AnalyticsChartResponse(
        points: parseToList(
          json['data'] ?? json['points'] ?? [],
          ChartDataPoint.fromJson,
        ),
      );

  final List<ChartDataPoint> points;
}

class CategoryBreakdown {
  const CategoryBreakdown({
    required this.category,
    required this.amount,
    required this.count,
    required this.percentage,
  });

  factory CategoryBreakdown.fromJson(Map<String, dynamic> json) =>
      CategoryBreakdown(
        category: parseToString(json['category']),
        amount: parseToInt(json['amount']),
        count: parseToInt(json['count']),
        percentage: parseToDouble(json['percentage']),
      );

  final String category;
  final int amount;
  final int count;
  final double percentage;
}

class AnalyticsCategoriesResponse {
  const AnalyticsCategoriesResponse({required this.categories});

  factory AnalyticsCategoriesResponse.fromJson(Map<String, dynamic> json) =>
      AnalyticsCategoriesResponse(
        categories: parseToList(
          json['data'] ?? json['categories'] ?? [],
          CategoryBreakdown.fromJson,
        ),
      );

  final List<CategoryBreakdown> categories;
}
