import 'package:dailycash/src/core/network/app_exceptions.dart';
import 'package:dailycash/src/features/transactions/data/datasources/transactions_remote_datasource.dart';
import 'package:dailycash/src/features/transactions/data/models/transaction_models.dart';
import 'package:dailycash/src/features/transactions/data/models/transaction_requests.dart';

class TransactionsRepository {
  const TransactionsRepository({required this.datasource});

  final TransactionsRemoteDatasource datasource;

  Future<TransactionListResponse> getTransactions({
    int page = 1,
    String? direction,
    String? category,
  }) async {
    try {
      return await datasource.getTransactions(
        page: page,
        direction: direction,
        category: category,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<TransactionModel> createTransaction(
    CreateTransactionRequest request,
  ) async {
    try {
      return await datasource.createTransaction(request);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<TransactionModel> updateTransaction(
    String id,
    UpdateTransactionRequest request,
  ) async {
    try {
      return await datasource.updateTransaction(id, request);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<void> deleteTransaction(String id) async {
    try {
      await datasource.deleteTransaction(id);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }
}
