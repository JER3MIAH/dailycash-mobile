import 'package:dailycash/src/core/network/network_providers.dart';
import 'package:dailycash/src/features/contacts/data/datasources/contacts_remote_datasource.dart';
import 'package:dailycash/src/features/contacts/data/models/contact_models.dart';
import 'package:dailycash/src/features/contacts/data/models/contact_requests.dart';
import 'package:dailycash/src/features/contacts/data/repositories/contacts_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _contactsDatasourceProvider =
    Provider<ContactsRemoteDatasource>((ref) {
  return ContactsRemoteDatasource(apiClient: ref.watch(apiClientProvider));
});

final contactsRepositoryProvider = Provider<ContactsRepository>((ref) {
  return ContactsRepository(
    datasource: ref.watch(_contactsDatasourceProvider),
  );
});

final contactSearchQueryProvider = StateProvider<String>((ref) => '');

final contactsProvider =
    FutureProvider.autoDispose<ContactListResponse>((ref) async {
  final query = ref.watch(contactSearchQueryProvider);
  return ref.read(contactsRepositoryProvider).getContacts(
        search: query.isEmpty ? null : query,
      );
});

// ── Mutation notifier ─────────────────────────────────────────────────────────

final contactMutationProvider =
    NotifierProvider<ContactMutationNotifier, AsyncValue<void>>(
  ContactMutationNotifier.new,
);

class ContactMutationNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<ContactModel?> create(CreateContactRequest request) async {
    state = const AsyncValue.loading();
    try {
      final contact =
          await ref.read(contactsRepositoryProvider).createContact(request);
      state = const AsyncValue.data(null);
      return contact;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<bool> delete(String id) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(contactsRepositoryProvider).deleteContact(id);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}
