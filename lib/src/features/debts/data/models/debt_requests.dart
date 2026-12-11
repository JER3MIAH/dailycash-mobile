class CreateDebtRequest {
  const CreateDebtRequest({
    required this.direction,
    required this.amount,
    required this.contactName,
    this.contactId,
    this.description,
    this.dueDate,
  });

  final String direction;
  final int amount;
  final String contactName;
  final String? contactId;
  final String? description;
  final DateTime? dueDate;

  Map<String, dynamic> toJson() => {
        'direction': direction,
        'amount': amount,
        'contactName': contactName,
        if (contactId != null) 'contactId': contactId,
        if (description != null && description!.isNotEmpty)
          'description': description,
        if (dueDate != null) 'dueDate': dueDate!.toIso8601String(),
      };
}

class RecordRepaymentRequest {
  const RecordRepaymentRequest({required this.amount});

  final int amount;

  Map<String, dynamic> toJson() => {'amount': amount};
}

class UpdateDebtRequest {
  const UpdateDebtRequest({
    required this.contactName,
    this.description,
    this.dueDate,
  });

  final String contactName;
  final String? description;
  final DateTime? dueDate;

  Map<String, dynamic> toJson() => {
        'contactName': contactName,
        if (description != null) 'description': description,
        if (dueDate != null) 'dueDate': dueDate!.toIso8601String(),
      };
}
