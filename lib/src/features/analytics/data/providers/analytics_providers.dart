import 'package:dailycash/src/core/network/network_providers.dart';
import 'package:dailycash/src/features/analytics/data/datasources/analytics_remote_datasource.dart';
import 'package:dailycash/src/features/analytics/data/models/analytics_models.dart';
import 'package:dailycash/src/features/analytics/data/repositories/analytics_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _analyticsDatasourceProvider =
    Provider<AnalyticsRemoteDatasource>((ref) {
  return AnalyticsRemoteDatasource(apiClient: ref.watch(apiClientProvider));
});

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  return AnalyticsRepository(
    datasource: ref.watch(_analyticsDatasourceProvider),
  );
});

// ── Period state ──────────────────────────────────────────────────────────────

final analyticsPeriodProvider = StateProvider<String>((ref) => 'month');

// ── Providers ─────────────────────────────────────────────────────────────────

final analyticsSummaryProvider =
    FutureProvider.autoDispose.family<AnalyticsSummary, String>((ref, period) {
  return ref.read(analyticsRepositoryProvider).getSummary(period: period);
});

final analyticsChartProvider = FutureProvider.autoDispose
    .family<AnalyticsChartResponse, String>((ref, period) {
  return ref.read(analyticsRepositoryProvider).getChart(period: period);
});

final analyticsCategoriesProvider = FutureProvider.autoDispose
    .family<AnalyticsCategoriesResponse, String>((ref, period) {
  return ref
      .read(analyticsRepositoryProvider)
      .getCategories(period: period, direction: 'OUT');
});
