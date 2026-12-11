class CreateContactRequest {
  const CreateContactRequest({
    required this.name,
    this.phone,
    this.email,
    this.notes,
  });

  final String name;
  final String? phone;
  final String? email;
  final String? notes;

  Map<String, dynamic> toJson() => {
        'name': name,
        if (phone != null && phone!.isNotEmpty) 'phone': phone,
        if (email != null && email!.isNotEmpty) 'email': email,
        if (notes != null && notes!.isNotEmpty) 'notes': notes,
      };
}

class UpdateContactRequest {
  const UpdateContactRequest({
    this.name,
    this.phone,
    this.email,
    this.notes,
  });

  final String? name;
  final String? phone;
  final String? email;
  final String? notes;

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        if (notes != null) 'notes': notes,
      };
}
