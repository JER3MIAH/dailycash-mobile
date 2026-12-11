import 'package:dailycash/src/core/network/app_exceptions.dart';
import 'package:dailycash/src/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:dailycash/src/features/dashboard/data/models/dashboard_models.dart';

class DashboardRepository {
  const DashboardRepository({required this.datasource});

  final DashboardRemoteDatasource datasource;

  Future<DashboardSummary> getSummary() async {
    try {
      return await datasource.getSummary();
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }
}
