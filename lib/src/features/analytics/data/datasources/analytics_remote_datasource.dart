import 'package:dailycash/src/core/network/api_client.dart';
import 'package:dailycash/src/core/network/api_endpoints.dart';
import 'package:dailycash/src/features/analytics/data/models/analytics_models.dart';

class AnalyticsRemoteDatasource {
  const AnalyticsRemoteDatasource({required this.apiClient});

  final ApiClient apiClient;

  Future<PeriodData> getPeriodData({required int days}) {
    final now = DateTime.now();
    final toDate = _fmt(now);
    final fromDate = _fmt(now.subtract(Duration(days: days)));
    return apiClient.get<PeriodData>(
      ApiEndpoints.analyticsPeriod,
      queryParameters: {'dateFrom': fromDate, 'dateTo': toDate},
      parser: (json) => PeriodData.fromJson(json as Map<String, dynamic>),
    );
  }

  static String _fmt(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
}
