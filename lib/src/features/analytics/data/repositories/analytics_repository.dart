import 'package:dailycash/src/core/network/app_exceptions.dart';
import 'package:dailycash/src/features/analytics/data/datasources/analytics_remote_datasource.dart';
import 'package:dailycash/src/features/analytics/data/models/analytics_models.dart';

class AnalyticsRepository {
  const AnalyticsRepository({required this.datasource});

  final AnalyticsRemoteDatasource datasource;

  Future<PeriodData> getPeriodData({required int days}) async {
    try {
      return await datasource.getPeriodData(days: days);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }
}
