import 'package:dailycash/src/shared/utils/parse_utils.dart';

class DashboardSummary {
  const DashboardSummary({
    required this.todayIn,
    required this.todayOut,
    required this.todayNet,
    required this.recentTransactions,
  });

  final int todayIn;
  final int todayOut;
  final int todayNet;
  final List<RecentTransactionItem> recentTransactions;

  bool get isProfitable => todayNet >= 0;
}

class RecentTransactionItem {
  const RecentTransactionItem({
    required this.id,
    required this.direction,
    required this.amount,
    required this.charge,
    required this.category,
    required this.description,
    required this.date,
    required this.createdAt,
    required this.paymentMethod,
  });

  factory RecentTransactionItem.fromJson(Map<String, dynamic> json) =>
      RecentTransactionItem(
        id: parseToString(json['id']),
        direction: parseToString(json['direction']),
        amount: parseToInt(json['amount']),
        charge: parseToInt(json['charge']),
        category: parseToString(json['category']),
        description: parseToString(json['description']),
        date: parseToDateTimeOrNow(json['date']),
        createdAt: parseToDateTimeOrNow(json['createdAt']),
        paymentMethod: parseToString(json['paymentMethod']),
      );

  final String id;
  final String direction;
  final int amount;
  final int charge;
  final String category;
  final String description;
  final DateTime date;
  final DateTime createdAt;
  final String paymentMethod;

  bool get isIncome => direction == 'IN';
}
