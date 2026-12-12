import 'package:dailycash/src/shared/utils/parse_utils.dart';

enum DebtDirection { given, received }

enum DebtStatus { pending, partial, paid, overdue, writtenOff }

class DebtModel {
  const DebtModel({
    required this.id,
    required this.direction,
    required this.amount,
    required this.amountPaid,
    required this.status,
    required this.contactName,
    required this.businessId,
    required this.createdAt,
    this.contactId,
    this.description,
    this.dueDate,
    this.updatedAt,
  });

  factory DebtModel.fromJson(Map<String, dynamic> json) => DebtModel(
        id: parseToString(json['id']),
        direction: parseToString(json['direction']) == 'GIVEN'
            ? DebtDirection.given
            : DebtDirection.received,
        amount: parseToInt(json['amount']),
        amountPaid: parseToInt(json['amountPaid']),
        status: _parseStatus(parseToString(json['status'])),
        contactName: parseToString(json['contactName']),
        businessId: parseToString(json['businessId']),
        createdAt: parseToDateTimeOrNow(json['createdAt']),
        contactId: parseToStringOrNull(json['contactId']),
        description: parseToStringOrNull(json['description']),
        dueDate: parseToDateTime(json['dueDate']),
        updatedAt: parseToDateTime(json['updatedAt']),
      );

  final String id;
  final DebtDirection direction;
  final int amount;
  final int amountPaid;
  final DebtStatus status;
  final String contactName;
  final String businessId;
  final DateTime createdAt;
  final String? contactId;
  final String? description;
  final DateTime? dueDate;
  final DateTime? updatedAt;

  int get balance => amount - amountPaid;
  bool get isGiven => direction == DebtDirection.given;
  bool get isPaid => status == DebtStatus.paid;
  bool get isWrittenOff => status == DebtStatus.writtenOff;
  bool get isCleared => isPaid || isWrittenOff;

  static DebtStatus _parseStatus(String value) => switch (value) {
        'PARTIAL' => DebtStatus.partial,
        'CLEARED' => DebtStatus.paid,
        'OVERDUE' => DebtStatus.overdue,
        'WRITTEN_OFF' => DebtStatus.writtenOff,
        _ => DebtStatus.pending,
      };
}

class DebtListResponse {
  const DebtListResponse({
    required this.debts,
    required this.total,
    required this.totalGiven,
    required this.totalReceived,
  });

  factory DebtListResponse.fromJson(Map<String, dynamic> json) =>
      DebtListResponse(
        debts: parseToList(
          json['data'] ?? json['debts'] ?? [],
          DebtModel.fromJson,
        ),
        total: parseToInt(json['total']),
        totalGiven: parseToInt(json['totalGiven']),
        totalReceived: parseToInt(json['totalReceived']),
      );

  final List<DebtModel> debts;
  final int total;
  final int totalGiven;
  final int totalReceived;
}
