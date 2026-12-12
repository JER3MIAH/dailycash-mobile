import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/core/network/api_endpoints.dart';
import 'package:dailycash/src/core/network/network_providers.dart';
import 'package:dailycash/src/core/utils/haptics.dart';
import 'package:dailycash/src/shared/utils/format_utils.dart';
import 'package:dailycash/src/shared/utils/parse_utils.dart';
import 'package:dailycash/src/shared/widgets/app_empty_state.dart';
import 'package:dailycash/src/shared/widgets/app_loading.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ActivityLog {
  const ActivityLog({
    required this.id,
    required this.actorName,
    required this.actorType,
    required this.action,
    required this.entity,
    required this.entityLabel,
    required this.createdAt,
  });

  factory ActivityLog.fromJson(Map<String, dynamic> json) => ActivityLog(
        id: parseToString(json['id']),
        actorName: parseToString(json['actorName']),
        actorType: parseToString(json['actorType']),
        action: parseToString(json['action']),
        entity: parseToString(json['entity']),
        entityLabel: parseToString(json['entityLabel']),
        createdAt: parseToDateTimeOrNow(json['createdAt']),
      );

  final String id;
  final String actorName;
  final String actorType;
  final String action;
  final String entity;
  final String entityLabel;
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
      appBar: AppBar(
        title: Text('Activity Log', style: AppTextStyles.h4),
        leading: const BackButton(),
      ),
      body: activityAsync.when(
        data: (data) => data.logs.isEmpty
            ? const AppEmptyState(
                title: 'No activity yet',
                subtitle: 'Your team actions will appear here',
                icon: Icons.history_rounded,
              ).animate().fadeIn(duration: 300.ms)
            : RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async => ref.invalidate(_activityProvider),
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.base,
                  ),
                  itemCount: data.logs.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, indent: 68),
                  itemBuilder: (_, i) => _ActivityTile(log: data.logs[i])
                      .animate(delay: (i * 40).ms)
                      .fadeIn(duration: 260.ms)
                      .slideX(begin: 0.04, end: 0, duration: 260.ms),
                ),
              ),
        loading: () => ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.base),
          itemCount: 8,
          separatorBuilder: (_, __) => const Divider(height: 1, indent: 68),
          itemBuilder: (_, __) => const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.base,
              vertical: 10,
            ),
            child: Row(
              children: [
                AppShimmerBox(width: 40, height: 40, borderRadius: 12),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppShimmerBox(width: double.infinity, height: 14),
                      SizedBox(height: 6),
                      AppShimmerBox(width: 160, height: 12),
                    ],
                  ),
                ),
                SizedBox(width: 12),
                AppShimmerBox(width: 40, height: 12),
              ],
            ),
          ),
        ),
        error: (e, _) => AppErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(_activityProvider),
        ),
      ),
    );
  }
}

// ── Activity tile ─────────────────────────────────────────────────────────────

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.log});

  final ActivityLog log;

  static const _entityIcons = {
    'TRANSACTION': Icons.swap_vert_rounded,
    'DEBT': Icons.people_outline_rounded,
    'DEBT_PAYMENT': Icons.payments_outlined,
    'CONTACT': Icons.person_outline_rounded,
    'STAFF': Icons.badge_outlined,
  };

  static const _entityLabels = {
    'TRANSACTION': 'Transaction',
    'DEBT': 'Debt',
    'DEBT_PAYMENT': 'Payment',
    'CONTACT': 'Contact',
    'STAFF': 'Staff',
  };

  @override
  Widget build(BuildContext context) {
    final icon = _entityIcons[log.entity] ?? Icons.bolt_rounded;
    final entityLabel = _entityLabels[log.entity] ?? log.entity;

    return InkWell(
      onTap: Haptics.light,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: 10,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Entity icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 18, color: AppColors.primary),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Entity label (main identifier)
                  Text(
                    log.entityLabel.isNotEmpty ? log.entityLabel : entityLabel,
                    style: AppTextStyles.labelMd,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  // Action badge + actor
                  Row(
                    children: [
                      _ActionBadge(action: log.action),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'by ${log.actorName}',
                          style: AppTextStyles.caption.copyWith(
                            color: context.cs.onSurfaceVariant,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Relative time
            Text(
              FormatUtils.formatRelativeDate(log.createdAt),
              style: AppTextStyles.caption.copyWith(
                color: context.cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Action badge ──────────────────────────────────────────────────────────────

class _ActionBadge extends StatelessWidget {
  const _ActionBadge({required this.action});

  final String action;

  static const _colors = {
    'CREATE': AppColors.income,
    'UPDATE': AppColors.primary,
    'DELETE': AppColors.expense,
  };

  static const _labels = {
    'CREATE': 'Added',
    'UPDATE': 'Updated',
    'DELETE': 'Deleted',
  };

  @override
  Widget build(BuildContext context) {
    final color = _colors[action] ?? context.cs.onSurfaceVariant;
    final label = _labels[action] ?? action;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 10,
        ),
      ),
    );
  }
}
