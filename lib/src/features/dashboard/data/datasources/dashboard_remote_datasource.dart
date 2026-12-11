import 'package:dailycash/src/core/network/api_client.dart';
import 'package:dailycash/src/features/dashboard/data/models/dashboard_models.dart';

class DashboardRemoteDatasource {
  const DashboardRemoteDatasource({required this.apiClient});

  final ApiClient apiClient;

  Future<DashboardSummary> getSummary() => apiClient.get<DashboardSummary>(
        '/dashboard/summary',
        parser: (json) =>
            DashboardSummary.fromJson(json as Map<String, dynamic>),
      );
}
