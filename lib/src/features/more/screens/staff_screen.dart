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

class StaffMember {
  const StaffMember({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  factory StaffMember.fromJson(Map<String, dynamic> json) => StaffMember(
        id: parseToString(json['id']),
        name: parseToString(json['name']),
        email: parseToString(json['email']),
        role: parseToString(json['role']),
        createdAt: parseToDateTimeOrNow(json['createdAt']),
      );

  final String id;
  final String name;
  final String email;
  final String role;
  final DateTime createdAt;
}

class StaffListResponse {
  const StaffListResponse({required this.staff});

  factory StaffListResponse.fromJson(Map<String, dynamic> json) =>
      StaffListResponse(
        staff: parseToList(
          json['data'] ?? json['staff'] ?? [],
          StaffMember.fromJson,
        ),
      );

  final List<StaffMember> staff;
}

final _staffProvider =
    FutureProvider.autoDispose<StaffListResponse>((ref) async {
  final client = ref.read(apiClientProvider);
  return client.get<StaffListResponse>(
    ApiEndpoints.staff,
    parser: (json) =>
        StaffListResponse.fromJson(json as Map<String, dynamic>),
  );
});

class StaffScreen extends ConsumerWidget {
  const StaffScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staffAsync = ref.watch(_staffProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Staff', style: AppTextStyles.h4),
        leading: const BackButton(),
      ),
      body: staffAsync.when(
        data: (data) => data.staff.isEmpty
            ? const AppEmptyState(
                title: 'No staff members',
                subtitle: 'Invite staff to help manage your business',
                icon: Icons.badge_outlined,
              )
            : RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async => ref.invalidate(_staffProvider),
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.base,
                  ),
                  itemCount: data.staff.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, indent: 56),
                  itemBuilder: (_, i) => _StaffTile(member: data.staff[i]),
                ),
              ),
        loading: () => const AppLoading(),
        error: (e, _) => AppErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(_staffProvider),
        ),
      ),
    );
  }
}

class _StaffTile extends StatelessWidget {
  const _StaffTile({required this.member});

  final StaffMember member;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.xs,
      ),
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: AppColors.primaryContainer,
        child: Text(
          FormatUtils.initials(member.name),
          style: AppTextStyles.labelMd.copyWith(color: AppColors.primary),
        ),
      ),
      title: Text(member.name, style: AppTextStyles.labelLg),
      subtitle: Text(member.email, style: AppTextStyles.caption),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          member.role,
          style: AppTextStyles.caption.copyWith(color: AppColors.primary),
        ),
      ),
    );
  }
}
