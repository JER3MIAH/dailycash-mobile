class CreateTransactionRequest {
  const CreateTransactionRequest({
    required this.direction,
    required this.amount,
    required this.category,
    required this.paymentMethod,
    required this.date,
    this.description = '',
    this.contactId,
    this.charge,
    this.costOfGoods,
    this.isCredit,
    this.amountPaid,
    this.contactName,
    this.contactPhone,
  });

  final String direction;
  final int amount;
  final String category;
  final String paymentMethod;
  final DateTime date;
  final String description;
  final String? contactId;
  final int? charge;
  final int? costOfGoods;
  final bool? isCredit;
  final int? amountPaid;
  final String? contactName;
  final String? contactPhone;

  Map<String, dynamic> toJson() => {
        'direction': direction,
        'amount': amount,
        'category': category,
        'paymentMethod': paymentMethod,
        'date': date.toIso8601String(),
        'description': description,
        if (contactId != null) 'contactId': contactId,
        if (charge != null) 'charge': charge,
        if (costOfGoods != null) 'costOfGoods': costOfGoods,
        if (isCredit != null) 'isCredit': isCredit,
        if (amountPaid != null) 'amountPaid': amountPaid,
        if (contactName != null) 'contactName': contactName,
        if (contactPhone != null) 'contactPhone': contactPhone,
      };
}

class UpdateTransactionRequest {
  const UpdateTransactionRequest({
    this.direction,
    this.amount,
    this.category,
    this.paymentMethod,
    this.date,
    this.description,
    this.charge,
    this.costOfGoods,
  });

  final String? direction;
  final int? amount;
  final String? category;
  final String? paymentMethod;
  final DateTime? date;
  final String? description;
  final int? charge;
  final int? costOfGoods;

  Map<String, dynamic> toJson() => {
        if (direction != null) 'direction': direction,
        if (amount != null) 'amount': amount,
        if (category != null) 'category': category,
        if (paymentMethod != null) 'paymentMethod': paymentMethod,
        if (date != null) 'date': date!.toIso8601String(),
        if (description != null) 'description': description,
        if (charge != null) 'charge': charge,
        if (costOfGoods != null) 'costOfGoods': costOfGoods,
      };
}
