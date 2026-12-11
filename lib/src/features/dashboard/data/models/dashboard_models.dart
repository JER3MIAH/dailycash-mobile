import 'package:dailycash/src/shared/utils/parse_utils.dart';

class DashboardSummary {
  const DashboardSummary({
    required this.todayIn,
    required this.todayOut,
    required this.todayNet,
    required this.totalInThisMonth,
    required this.totalOutThisMonth,
    required this.outstandingDebt,
    required this.recentTransactions,
    required this.transactionCountToday,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) =>
      DashboardSummary(
        todayIn: parseToInt(json['todayIn']),
        todayOut: parseToInt(json['todayOut']),
        todayNet: parseToInt(json['todayNet']),
        totalInThisMonth: parseToInt(json['totalInThisMonth']),
        totalOutThisMonth: parseToInt(json['totalOutThisMonth']),
        outstandingDebt: parseToInt(json['outstandingDebt']),
        recentTransactions: parseToList(
          json['recentTransactions'] ?? [],
          RecentTransactionItem.fromJson,
        ),
        transactionCountToday: parseToInt(json['transactionCountToday']),
      );

  final int todayIn;
  final int todayOut;
  final int todayNet;
  final int totalInThisMonth;
  final int totalOutThisMonth;
  final int outstandingDebt;
  final List<RecentTransactionItem> recentTransactions;
  final int transactionCountToday;

  bool get isProfitable => todayNet >= 0;
}

class RecentTransactionItem {
  const RecentTransactionItem({
    required this.id,
    required this.direction,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
    required this.paymentMethod,
  });

  factory RecentTransactionItem.fromJson(Map<String, dynamic> json) =>
      RecentTransactionItem(
        id: parseToString(json['id']),
        direction: parseToString(json['direction']),
        amount: parseToInt(json['amount']),
        category: parseToString(json['category']),
        description: parseToString(json['description']),
        date: parseToDateTimeOrNow(json['date']),
        paymentMethod: parseToString(json['paymentMethod']),
      );

  final String id;
  final String direction;
  final int amount;
  final String category;
  final String description;
  final DateTime date;
  final String paymentMethod;

  bool get isIncome => direction == 'IN';
}
