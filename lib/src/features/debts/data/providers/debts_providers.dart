import 'package:dailycash/src/core/network/network_providers.dart';
import 'package:dailycash/src/features/debts/data/datasources/debts_remote_datasource.dart';
import 'package:dailycash/src/features/debts/data/models/debt_models.dart';
import 'package:dailycash/src/features/debts/data/models/debt_requests.dart';
import 'package:dailycash/src/features/debts/data/repositories/debts_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _debtsDatasourceProvider = Provider<DebtsRemoteDatasource>((ref) {
  return DebtsRemoteDatasource(apiClient: ref.watch(apiClientProvider));
});

final debtsRepositoryProvider = Provider<DebtsRepository>((ref) {
  return DebtsRepository(datasource: ref.watch(_debtsDatasourceProvider));
});

// ── Filter state ──────────────────────────────────────────────────────────────

class DebtFilter {
  const DebtFilter({this.direction, this.status});

  final String? direction;
  final String? status;

  DebtFilter copyWith({String? direction, String? status}) => DebtFilter(
        direction: direction ?? this.direction,
        status: status ?? this.status,
      );
}

final debtFilterProvider =
    StateProvider<DebtFilter>((ref) => const DebtFilter());

// ── List provider ─────────────────────────────────────────────────────────────

final debtsProvider = FutureProvider.autoDispose
    .family<DebtListResponse, DebtFilter>((ref, filter) async {
  return ref.read(debtsRepositoryProvider).getDebts(
        direction: filter.direction,
        status: filter.status,
      );
});

// ── Mutation notifier ─────────────────────────────────────────────────────────

final debtMutationProvider =
    NotifierProvider<DebtMutationNotifier, AsyncValue<void>>(
  DebtMutationNotifier.new,
);

class DebtMutationNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<DebtModel?> create(CreateDebtRequest request) async {
    state = const AsyncValue.loading();
    try {
      final debt = await ref.read(debtsRepositoryProvider).createDebt(request);
      state = const AsyncValue.data(null);
      return debt;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<DebtModel?> repay(String id, RecordRepaymentRequest request) async {
    state = const AsyncValue.loading();
    try {
      final debt =
          await ref.read(debtsRepositoryProvider).recordRepayment(id, request);
      state = const AsyncValue.data(null);
      return debt;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<DebtModel?> update(String id, UpdateDebtRequest request) async {
    state = const AsyncValue.loading();
    try {
      final debt =
          await ref.read(debtsRepositoryProvider).updateDebt(id, request);
      state = const AsyncValue.data(null);
      return debt;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<bool> writeOff(String id) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(debtsRepositoryProvider).writeOff(id);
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
      await ref.read(debtsRepositoryProvider).deleteDebt(id);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}
