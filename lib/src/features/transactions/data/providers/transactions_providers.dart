import 'package:dailycash/src/core/network/network_providers.dart';
import 'package:dailycash/src/features/transactions/data/datasources/transactions_remote_datasource.dart';
import 'package:dailycash/src/features/transactions/data/models/transaction_models.dart';
import 'package:dailycash/src/features/transactions/data/models/transaction_requests.dart';
import 'package:dailycash/src/features/transactions/data/repositories/transactions_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _transactionsDatasourceProvider =
    Provider<TransactionsRemoteDatasource>((ref) {
  return TransactionsRemoteDatasource(apiClient: ref.watch(apiClientProvider));
});

final transactionsRepositoryProvider = Provider<TransactionsRepository>((ref) {
  return TransactionsRepository(
    datasource: ref.watch(_transactionsDatasourceProvider),
  );
});

// ── Filter state ──────────────────────────────────────────────────────────────

class TransactionFilter {
  const TransactionFilter({this.direction, this.category});

  final String? direction;
  final String? category;

  TransactionFilter copyWith({String? direction, String? category}) =>
      TransactionFilter(
        direction: direction ?? this.direction,
        category: category ?? this.category,
      );
}

final transactionFilterProvider =
    StateProvider<TransactionFilter>((ref) => const TransactionFilter());

// ── List provider ─────────────────────────────────────────────────────────────

final transactionsProvider = FutureProvider.autoDispose
    .family<TransactionListResponse, TransactionFilter>((ref, filter) async {
  return ref.read(transactionsRepositoryProvider).getTransactions(
        direction: filter.direction,
        category: filter.category,
      );
});

// ── Mutation notifier ─────────────────────────────────────────────────────────

final transactionMutationProvider =
    NotifierProvider<TransactionMutationNotifier, AsyncValue<void>>(
  TransactionMutationNotifier.new,
);

class TransactionMutationNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<TransactionModel?> create(CreateTransactionRequest request) async {
    state = const AsyncValue.loading();
    try {
      final tx = await ref
          .read(transactionsRepositoryProvider)
          .createTransaction(request);
      state = const AsyncValue.data(null);
      return tx;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<bool> update(String id, UpdateTransactionRequest request) async {
    state = const AsyncValue.loading();
    try {
      await ref
          .read(transactionsRepositoryProvider)
          .updateTransaction(id, request);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> delete(String id) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(transactionsRepositoryProvider).deleteTransaction(id);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}
