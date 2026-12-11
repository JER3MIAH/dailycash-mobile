import 'package:dailycash/src/core/network/api_client.dart';
import 'package:dailycash/src/core/network/api_endpoints.dart';
import 'package:dailycash/src/features/debts/data/models/debt_models.dart';
import 'package:dailycash/src/features/debts/data/models/debt_requests.dart';

class DebtsRemoteDatasource {
  const DebtsRemoteDatasource({required this.apiClient});

  final ApiClient apiClient;

  Future<DebtListResponse> getDebts({
    String? direction,
    String? status,
  }) =>
      apiClient.get<DebtListResponse>(
        ApiEndpoints.debts,
        queryParameters: {
          if (direction != null) 'direction': direction,
          if (status != null) 'status': status,
        },
        parser: (json) =>
            DebtListResponse.fromJson(json as Map<String, dynamic>),
      );

  Future<DebtModel> createDebt(CreateDebtRequest request) =>
      apiClient.post<DebtModel>(
        ApiEndpoints.debts,
        data: request.toJson(),
        parser: (json) => DebtModel.fromJson(json as Map<String, dynamic>),
      );

  Future<DebtModel> recordRepayment(
    String id,
    RecordRepaymentRequest request,
  ) =>
      apiClient.post<DebtModel>(
        ApiEndpoints.debtPayments(id),
        data: request.toJson(),
        parser: (json) => DebtModel.fromJson(json as Map<String, dynamic>),
      );

  Future<void> deleteDebt(String id) =>
      apiClient.delete(ApiEndpoints.debtById(id));
}
