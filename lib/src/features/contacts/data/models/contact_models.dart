import 'package:dailycash/src/shared/utils/parse_utils.dart';

class ContactModel {
  const ContactModel({
    required this.id,
    required this.name,
    required this.businessId,
    required this.createdAt,
    this.phone,
    this.email,
    this.notes,
    this.totalDebt,
    this.totalCredit,
  });

  factory ContactModel.fromJson(Map<String, dynamic> json) => ContactModel(
        id: parseToString(json['id']),
        name: parseToString(json['name']),
        businessId: parseToString(json['businessId']),
        createdAt: parseToDateTimeOrNow(json['createdAt']),
        phone: parseToStringOrNull(json['phone']),
        email: parseToStringOrNull(json['email']),
        notes: parseToStringOrNull(json['notes']),
        totalDebt: parseToInt(json['totalDebt']),
        totalCredit: parseToInt(json['totalCredit']),
      );

  final String id;
  final String name;
  final String businessId;
  final DateTime createdAt;
  final String? phone;
  final String? email;
  final String? notes;
  final int? totalDebt;
  final int? totalCredit;
}

class ContactListResponse {
  const ContactListResponse({
    required this.contacts,
    required this.total,
  });

  factory ContactListResponse.fromJson(Map<String, dynamic> json) =>
      ContactListResponse(
        contacts: parseToList(
          json['data'] ?? json['contacts'] ?? [],
          ContactModel.fromJson,
        ),
        total: parseToInt(json['total']),
      );

  final List<ContactModel> contacts;
  final int total;
}
