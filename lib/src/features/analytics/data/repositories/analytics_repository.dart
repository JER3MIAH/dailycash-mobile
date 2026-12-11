import 'package:dailycash/src/core/network/app_exceptions.dart';
import 'package:dailycash/src/features/analytics/data/datasources/analytics_remote_datasource.dart';
import 'package:dailycash/src/features/analytics/data/models/analytics_models.dart';

class AnalyticsRepository {
  const AnalyticsRepository({required this.datasource});

  final AnalyticsRemoteDatasource datasource;

  Future<AnalyticsSummary> getSummary({String period = 'month'}) async {
    try {
      return await datasource.getSummary(period: period);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<AnalyticsChartResponse> getChart({String period = 'month'}) async {
    try {
      return await datasource.getChart(period: period);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<AnalyticsCategoriesResponse> getCategories({
    String period = 'month',
    String direction = 'OUT',
  }) async {
    try {
      return await datasource.getCategories(
        period: period,
        direction: direction,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }
}
