import 'package:dailycash/src/core/network/api_client.dart';
import 'package:dailycash/src/core/network/api_endpoints.dart';
import 'package:dailycash/src/features/transactions/data/models/transaction_models.dart';
import 'package:dailycash/src/features/transactions/data/models/transaction_requests.dart';

class TransactionsRemoteDatasource {
  const TransactionsRemoteDatasource({required this.apiClient});

  final ApiClient apiClient;

  Future<TransactionListResponse> getTransactions({
    int page = 1,
    int limit = 20,
    String? direction,
    String? category,
    DateTime? startDate,
    DateTime? endDate,
  }) =>
      apiClient.get<TransactionListResponse>(
        ApiEndpoints.transactions,
        queryParameters: {
          'page': page,
          'limit': limit,
          if (direction != null) 'direction': direction,
          if (category != null) 'category': category,
          if (startDate != null)
            'startDate': startDate.toIso8601String(),
          if (endDate != null) 'endDate': endDate.toIso8601String(),
        },
        parser: (json) =>
            TransactionListResponse.fromJson(json as Map<String, dynamic>),
      );

  Future<TransactionModel> createTransaction(
    CreateTransactionRequest request,
  ) =>
      apiClient.post<TransactionModel>(
        ApiEndpoints.transactions,
        data: request.toJson(),
        parser: (json) =>
            TransactionModel.fromJson(json as Map<String, dynamic>),
      );

  Future<TransactionModel> updateTransaction(
    String id,
    UpdateTransactionRequest request,
  ) =>
      apiClient.put<TransactionModel>(
        ApiEndpoints.transactionById(id),
        data: request.toJson(),
        parser: (json) =>
            TransactionModel.fromJson(json as Map<String, dynamic>),
      );

  Future<void> deleteTransaction(String id) =>
      apiClient.delete(ApiEndpoints.transactionById(id));
}
