import 'package:dailycash/src/core/network/network_providers.dart';
import 'package:dailycash/src/features/analytics/data/datasources/analytics_remote_datasource.dart';
import 'package:dailycash/src/features/analytics/data/models/analytics_models.dart';
import 'package:dailycash/src/features/analytics/data/repositories/analytics_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _analyticsDatasourceProvider = Provider<AnalyticsRemoteDatasource>((ref) {
  return AnalyticsRemoteDatasource(apiClient: ref.watch(apiClientProvider));
});

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  return AnalyticsRepository(
    datasource: ref.watch(_analyticsDatasourceProvider),
  );
});

// Number of days for the selected period (7 / 30 / 90)
final analyticsPeriodProvider = StateProvider<int>((ref) => 30);

final analyticsPeriodDataProvider =
    FutureProvider.autoDispose.family<PeriodData, int>((ref, days) {
  return ref.read(analyticsRepositoryProvider).getPeriodData(days: days);
});
