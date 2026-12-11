import 'package:dailycash/src/core/network/api_client.dart';
import 'package:dailycash/src/core/network/api_endpoints.dart';
import 'package:dailycash/src/features/analytics/data/models/analytics_models.dart';

class AnalyticsRemoteDatasource {
  const AnalyticsRemoteDatasource({required this.apiClient});

  final ApiClient apiClient;

  Future<AnalyticsSummary> getSummary({String period = 'month'}) =>
      apiClient.get<AnalyticsSummary>(
        ApiEndpoints.analyticsSummary,
        queryParameters: {'period': period},
        parser: (json) =>
            AnalyticsSummary.fromJson(json as Map<String, dynamic>),
      );

  Future<AnalyticsChartResponse> getChart({String period = 'month'}) =>
      apiClient.get<AnalyticsChartResponse>(
        ApiEndpoints.analyticsChart,
        queryParameters: {'period': period},
        parser: (json) =>
            AnalyticsChartResponse.fromJson(json as Map<String, dynamic>),
      );

  Future<AnalyticsCategoriesResponse> getCategories({
    String period = 'month',
    String direction = 'OUT',
  }) =>
      apiClient.get<AnalyticsCategoriesResponse>(
        ApiEndpoints.analyticsCategories,
        queryParameters: {'period': period, 'direction': direction},
        parser: (json) =>
            AnalyticsCategoriesResponse.fromJson(json as Map<String, dynamic>),
      );
}
