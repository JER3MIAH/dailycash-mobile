import 'package:dailycash/src/core/network/app_exceptions.dart';
import 'package:dailycash/src/features/contacts/data/datasources/contacts_remote_datasource.dart';
import 'package:dailycash/src/features/contacts/data/models/contact_models.dart';
import 'package:dailycash/src/features/contacts/data/models/contact_requests.dart';

class ContactsRepository {
  const ContactsRepository({required this.datasource});

  final ContactsRemoteDatasource datasource;

  Future<ContactListResponse> getContacts({String? search}) async {
    try {
      return await datasource.getContacts(search: search);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<ContactModel> createContact(CreateContactRequest request) async {
    try {
      return await datasource.createContact(request);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<ContactModel> updateContact(
    String id,
    UpdateContactRequest request,
  ) async {
    try {
      return await datasource.updateContact(id, request);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<void> deleteContact(String id) async {
    try {
      await datasource.deleteContact(id);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }
}
