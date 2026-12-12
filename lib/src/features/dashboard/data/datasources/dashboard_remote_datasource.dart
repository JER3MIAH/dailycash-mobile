import 'package:dailycash/src/core/network/api_client.dart';
import 'package:dailycash/src/core/network/api_endpoints.dart';
import 'package:dailycash/src/features/analytics/data/models/analytics_models.dart';
import 'package:dailycash/src/features/dashboard/data/models/dashboard_models.dart';

class DashboardRemoteDatasource {
  const DashboardRemoteDatasource({required this.apiClient});

  final ApiClient apiClient;

  static String _fmtDate(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  Future<DashboardSummary> getSummary() async {
    final today = _fmtDate(DateTime.now());
    final snapshotFuture = apiClient.get<PeriodData>(
      ApiEndpoints.analyticsPeriod,
      queryParameters: {'dateFrom': today, 'dateTo': today},
      parser: (json) => PeriodData.fromJson(json as Map<String, dynamic>),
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
    final snapshot = results[0] as PeriodData;
    final transactions = results[1] as List<RecentTransactionItem>;

    return DashboardSummary(
      todayIn: snapshot.totalRevenue,
      todayOut: snapshot.totalExpenses,
      todayNet: snapshot.netProfit,
      recentTransactions: transactions,
    );
  }
}
