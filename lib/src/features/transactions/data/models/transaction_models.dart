import 'package:dailycash/src/shared/utils/parse_utils.dart';

enum TransactionDirection { income, expense }

enum PaymentMethod { cash, transfer, pos, other }

class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.direction,
    required this.amount,
    required this.charge,
    required this.costOfGoods,
    required this.category,
    required this.paymentMethod,
    required this.date,
    required this.createdAt,
    required this.description,
    required this.businessId,
    this.contactId,
    this.recordedBy,
    this.deletedAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      TransactionModel(
        id: parseToString(json['id']),
        direction: parseToString(json['direction']) == 'IN'
            ? TransactionDirection.income
            : TransactionDirection.expense,
        amount: parseToInt(json['amount']),
        charge: parseToInt(json['charge']),
        costOfGoods: parseToInt(json['costOfGoods'] ?? json['cost']),
        category: parseToString(json['category']),
        paymentMethod:
            _parsePaymentMethod(parseToString(json['paymentMethod'])),
        date: parseToDateTimeOrNow(json['date']),
        createdAt: parseToDateTimeOrNow(json['createdAt']),
        description: parseToString(json['description']),
        businessId: parseToString(json['businessId']),
        contactId: parseToStringOrNull(json['contactId']),
        recordedBy: parseToStringOrNull(json['recordedBy']),
        deletedAt: parseToDateTime(json['deletedAt']),
      );

  final String id;
  final TransactionDirection direction;
  final int amount;
  final int charge;
  final int costOfGoods;
  final String category;
  final PaymentMethod paymentMethod;
  final DateTime date;
  final DateTime createdAt;
  final String description;
  final String businessId;
  final String? contactId;
  final String? recordedBy;
  final DateTime? deletedAt;

  bool get isIncome => direction == TransactionDirection.income;

  String get paymentMethodKey => switch (paymentMethod) {
        PaymentMethod.transfer => 'TRANSFER',
        PaymentMethod.pos => 'POS_MACHINE',
        PaymentMethod.other => 'OTHER',
        _ => 'CASH',
      };

  static PaymentMethod _parsePaymentMethod(String value) => switch (value) {
        'TRANSFER' => PaymentMethod.transfer,
        'POS_MACHINE' => PaymentMethod.pos,
        'OTHER' => PaymentMethod.other,
        _ => PaymentMethod.cash,
      };
}

// Lightweight data class used to pass edit state to AddTransactionScreen.
class TransactionEditData {
  const TransactionEditData({
    required this.id,
    required this.direction,
    required this.amount,
    this.charge = 0,
    this.costOfGoods = 0,
    required this.category,
    this.description = '',
    required this.paymentMethod,
    required this.date,
  });

  factory TransactionEditData.fromModel(TransactionModel tx) =>
      TransactionEditData(
        id: tx.id,
        direction: tx.isIncome ? 'IN' : 'OUT',
        amount: tx.amount,
        charge: tx.charge,
        costOfGoods: tx.costOfGoods,
        category: tx.category,
        description: tx.description,
        paymentMethod: tx.paymentMethodKey,
        date: tx.date,
      );

  final String id;
  final String direction;
  final int amount;
  final int charge;
  final int costOfGoods;
  final String category;
  final String description;
  final String paymentMethod;
  final DateTime date;
}

class TransactionListResponse {
  const TransactionListResponse({
    required this.transactions,
    required this.total,
    required this.page,
    required this.limit,
  });

  factory TransactionListResponse.fromJson(Map<String, dynamic> json) =>
      TransactionListResponse(
        transactions: parseToList(
          json['data'] ?? json['transactions'] ?? [],
          TransactionModel.fromJson,
        ),
        total: parseToInt(json['total']),
        page: parseToInt(json['page'], fallback: 1),
        limit: parseToInt(json['limit'], fallback: 20),
      );

  final List<TransactionModel> transactions;
  final int total;
  final int page;
  final int limit;

  bool get hasMore => transactions.length >= limit;
}

// ── Category constants ────────────────────────────────────────────────────────

abstract final class TransactionCategories {
  static const List<String> income = [
    'POS',
    'Transfer',
    'Airtime/Data',
    'Sales',
    'Service',
    'Other',
  ];

  static const List<String> expense = [
    'Supplies',
    'Transport',
    'Salary',
    'Rent',
    'Bills',
    'Other',
  ];
}
