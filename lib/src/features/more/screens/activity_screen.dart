import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/core/network/api_endpoints.dart';
import 'package:dailycash/src/core/network/network_providers.dart';
import 'package:dailycash/src/shared/utils/format_utils.dart';
import 'package:dailycash/src/shared/utils/parse_utils.dart';
import 'package:dailycash/src/shared/widgets/app_empty_state.dart';
import 'package:dailycash/src/shared/widgets/app_loading.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ActivityLog {
  const ActivityLog({
    required this.id,
    required this.action,
    required this.description,
    required this.createdAt,
  });

  factory ActivityLog.fromJson(Map<String, dynamic> json) => ActivityLog(
        id: parseToString(json['id']),
        action: parseToString(json['action']),
        description: parseToString(json['description']),
        createdAt: parseToDateTimeOrNow(json['createdAt']),
      );

  final String id;
  final String action;
  final String description;
  final DateTime createdAt;
}

class ActivityListResponse {
  const ActivityListResponse({required this.logs});

  factory ActivityListResponse.fromJson(Map<String, dynamic> json) =>
      ActivityListResponse(
        logs: parseToList(
          json['data'] ?? json['logs'] ?? [],
          ActivityLog.fromJson,
        ),
      );

  final List<ActivityLog> logs;
}

final _activityProvider =
    FutureProvider.autoDispose<ActivityListResponse>((ref) async {
  final client = ref.read(apiClientProvider);
  return client.get<ActivityListResponse>(
    ApiEndpoints.activity,
    parser: (json) =>
        ActivityListResponse.fromJson(json as Map<String, dynamic>),
  );
});

class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activityAsync = ref.watch(_activityProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Activity Log', style: AppTextStyles.h4),
        leading: const BackButton(),
      ),
      body: activityAsync.when(
        data: (data) => data.logs.isEmpty
            ? const AppEmptyState(
                title: 'No activity yet',
                subtitle: 'Your actions will appear here',
                icon: Icons.history_rounded,
              )
            : RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async => ref.invalidate(_activityProvider),
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.base,
                  ),
                  itemCount: data.logs.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, indent: 56),
                  itemBuilder: (_, i) => _ActivityTile(log: data.logs[i]),
                ),
              ),
        loading: () => const AppLoading(),
        error: (e, _) => AppErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(_activityProvider),
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.log});

  final ActivityLog log;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.xs,
      ),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(
          Icons.bolt_rounded,
          size: 18,
          color: AppColors.primary,
        ),
      ),
      title: Text(log.action, style: AppTextStyles.labelMd),
      subtitle: Text(log.description, style: AppTextStyles.caption),
      trailing: Text(
        FormatUtils.formatRelativeDate(log.createdAt),
        style: AppTextStyles.caption,
      ),
    );
  }
}
