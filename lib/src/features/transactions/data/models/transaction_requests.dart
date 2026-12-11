class CreateTransactionRequest {
  const CreateTransactionRequest({
    required this.direction,
    required this.amount,
    required this.category,
    required this.paymentMethod,
    required this.date,
    this.description = '',
    this.contactId,
  });

  final String direction;
  final int amount;
  final String category;
  final String paymentMethod;
  final DateTime date;
  final String description;
  final String? contactId;

  Map<String, dynamic> toJson() => {
        'direction': direction,
        'amount': amount,
        'category': category,
        'paymentMethod': paymentMethod,
        'date': date.toIso8601String(),
        'description': description,
        if (contactId != null) 'contactId': contactId,
      };
}

class UpdateTransactionRequest {
  const UpdateTransactionRequest({
    this.amount,
    this.category,
    this.paymentMethod,
    this.date,
    this.description,
  });

  final int? amount;
  final String? category;
  final String? paymentMethod;
  final DateTime? date;
  final String? description;

  Map<String, dynamic> toJson() => {
        if (amount != null) 'amount': amount,
        if (category != null) 'category': category,
        if (paymentMethod != null) 'paymentMethod': paymentMethod,
        if (date != null) 'date': date!.toIso8601String(),
        if (description != null) 'description': description,
      };
}
