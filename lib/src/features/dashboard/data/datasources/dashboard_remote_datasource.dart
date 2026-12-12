import 'package:dailycash/src/core/network/api_client.dart';
import 'package:dailycash/src/core/network/api_endpoints.dart';
import 'package:dailycash/src/features/analytics/data/models/analytics_models.dart';
import 'package:dailycash/src/features/dashboard/data/models/dashboard_models.dart';

class DashboardRemoteDatasource {
  const DashboardRemoteDatasource({required this.apiClient});

  final ApiClient apiClient;

  Future<DashboardSummary> getSummary() async {
    final snapshotFuture = apiClient.get<AnalyticsSummary>(
      ApiEndpoints.analyticsSnapshot,
      queryParameters: {'period': 'day'},
      parser: (json) => AnalyticsSummary.fromJson(json as Map<String, dynamic>),
    );

    final txFuture = apiClient.get<List<RecentTransactionItem>>(
      ApiEndpoints.transactions,
      queryParameters: {'limit': '5'},
      parser: (json) {
        final raw = json is List
            ? json
            : (json as Map<String, dynamic>)['data'] ?? json;
        return (raw as List<dynamic>)
            .map(
              (e) => RecentTransactionItem.fromJson(e as Map<String, dynamic>),
            )
            .toList();
      },
    );

    final results = await Future.wait<dynamic>([snapshotFuture, txFuture]);
    final snapshot = results[0] as AnalyticsSummary;
    final transactions = results[1] as List<RecentTransactionItem>;

    return DashboardSummary(
      todayIn: snapshot.totalIncome,
      todayOut: snapshot.totalExpense,
      todayNet: snapshot.netBalance,
      recentTransactions: transactions,
    );
  }
}
