import 'package:dailycash/src/core/network/api_client.dart';
import 'package:dailycash/src/core/network/api_endpoints.dart';
import 'package:dailycash/src/features/contacts/data/models/contact_models.dart';
import 'package:dailycash/src/features/contacts/data/models/contact_requests.dart';

class ContactsRemoteDatasource {
  const ContactsRemoteDatasource({required this.apiClient});

  final ApiClient apiClient;

  Future<ContactListResponse> getContacts({String? search}) =>
      apiClient.get<ContactListResponse>(
        ApiEndpoints.contacts,
        queryParameters: {
          if (search != null && search.isNotEmpty) 'search': search,
        },
        parser: (json) =>
            ContactListResponse.fromJson(json as Map<String, dynamic>),
      );

  Future<ContactModel> createContact(CreateContactRequest request) =>
      apiClient.post<ContactModel>(
        ApiEndpoints.contacts,
        data: request.toJson(),
        parser: (json) =>
            ContactModel.fromJson(json as Map<String, dynamic>),
      );

  Future<ContactModel> updateContact(
    String id,
    UpdateContactRequest request,
  ) =>
      apiClient.put<ContactModel>(
        ApiEndpoints.contactById(id),
        data: request.toJson(),
        parser: (json) =>
            ContactModel.fromJson(json as Map<String, dynamic>),
      );

  Future<void> deleteContact(String id) =>
      apiClient.delete(ApiEndpoints.contactById(id));
}
