import 'package:dailycash/src/core/network/network_providers.dart';
import 'package:dailycash/src/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:dailycash/src/features/dashboard/data/models/dashboard_models.dart';
import 'package:dailycash/src/features/dashboard/data/repositories/dashboard_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _dashboardDatasourceProvider =
    Provider<DashboardRemoteDatasource>((ref) {
  return DashboardRemoteDatasource(apiClient: ref.watch(apiClientProvider));
});

final _dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(
    datasource: ref.watch(_dashboardDatasourceProvider),
  );
});

final dashboardProvider =
    FutureProvider.autoDispose<DashboardSummary>((ref) async {
  return ref.read(_dashboardRepositoryProvider).getSummary();
});
