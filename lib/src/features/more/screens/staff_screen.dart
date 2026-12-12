import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/core/network/api_endpoints.dart';
import 'package:dailycash/src/core/network/network_providers.dart';
import 'package:dailycash/src/core/utils/haptics.dart';
import 'package:dailycash/src/shared/utils/format_utils.dart';
import 'package:dailycash/src/shared/utils/parse_utils.dart';
import 'package:dailycash/src/shared/widgets/app_button.dart';
import 'package:dailycash/src/shared/widgets/app_empty_state.dart';
import 'package:dailycash/src/shared/widgets/app_loading.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
    parser: (json) {
      if (json is List) {
        return StaffListResponse(
          staff: parseToList(json, StaffMember.fromJson),
        );
      }
      return StaffListResponse.fromJson(json as Map<String, dynamic>);
    },
  );
});

class StaffScreen extends ConsumerWidget {
  const StaffScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staffAsync = ref.watch(_staffProvider);

    return Scaffold(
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
              ).animate().fadeIn(duration: 300.ms)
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
                  itemBuilder: (_, i) => _StaffTile(member: data.staff[i])
                      .animate(delay: (i * 50).ms)
                      .fadeIn(duration: 260.ms)
                      .slideX(begin: 0.04, end: 0, duration: 260.ms),
                ),
              ),
        loading: () => ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.base),
          itemCount: 5,
          separatorBuilder: (_, __) => const Divider(height: 1, indent: 56),
          itemBuilder: (_, __) => const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.base,
              vertical: 10,
            ),
            child: Row(
              children: [
                AppShimmerBox(width: 40, height: 40, borderRadius: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppShimmerBox(width: double.infinity, height: 14),
                      SizedBox(height: 6),
                      AppShimmerBox(width: 120, height: 12),
                    ],
                  ),
                ),
                SizedBox(width: 12),
                AppShimmerBox(width: 60, height: 24, borderRadius: 100),
              ],
            ),
          ),
        ),
        error: (e, _) => AppErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(_staffProvider),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'staff_fab',
        onPressed: () {
          Haptics.medium();
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => _InviteStaffSheet(
              onInvited: () => ref.invalidate(_staffProvider),
            ),
          );
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.person_add_outlined, color: Colors.white),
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
      onTap: () => Haptics.light(),
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: context.cs.primaryContainer,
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
          color: context.cs.primaryContainer,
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

class _InviteStaffSheet extends ConsumerStatefulWidget {
  const _InviteStaffSheet({required this.onInvited});

  final VoidCallback onInvited;

  @override
  ConsumerState<_InviteStaffSheet> createState() => _InviteStaffSheetState();
}

class _InviteStaffSheetState extends ConsumerState<_InviteStaffSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  // Default state matches web defaults
  String _contactAccess = 'none';
  String _txAccess = 'manage';
  String _txScope = 'own';

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  List<String> _buildPermissions() {
    final perms = <String>[];
    if (_contactAccess == 'view') perms.add('contacts:view');
    if (_contactAccess == 'manage') perms.add('contacts:manage');
    if (_txAccess == 'view') perms.add('transactions:view');
    if (_txAccess == 'manage') perms.add('transactions:manage');
    if (_txAccess != 'none') {
      if (_txScope == 'staff') perms.add('transactions:scope:staff');
      if (_txScope == 'all') perms.add('transactions:scope:all');
    }
    return perms;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final client = ref.read(apiClientProvider);
      await client.post<void>(
        ApiEndpoints.staffInvite,
        data: {
          'name': _nameCtrl.text.trim(),
          'email': _emailCtrl.text.trim(),
          'permissions': _buildPermissions(),
        },
      );
      if (mounted) {
        Navigator.of(context).pop();
        widget.onInvited();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Invitation sent to ${_emailCtrl.text.trim()}',
              style: AppTextStyles.caption.copyWith(color: Colors.white),
            ),
            backgroundColor: AppColors.income,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: context.cs.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.base,
            AppSpacing.base,
            AppSpacing.base,
            AppSpacing.xl,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // drag handle
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: AppSpacing.base),
                    decoration: BoxDecoration(
                      color: context.cs.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                Text('Invite Staff', style: AppTextStyles.h4),
                const SizedBox(height: 4),
                Text(
                  "They'll receive an email with a link to join",
                  style: AppTextStyles.bodyMd
                      .copyWith(color: context.cs.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.xl),

                // ── Fields ───────────────────────────────────────────────
                TextFormField(
                  controller: _nameCtrl,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    hintText: 'e.g. Amaka Obi',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().length < 2) {
                      return 'Name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.base),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Email address',
                    hintText: 'staff@example.com',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Email is required';
                    }
                    if (!v.contains('@') || !v.contains('.')) {
                      return 'Invalid email address';
                    }
                    return null;
                  },
                ),

                // ── Permissions ──────────────────────────────────────────
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'PERMISSIONS',
                  style: AppTextStyles.caption.copyWith(
                    color: context.cs.onSurfaceVariant,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: AppSpacing.base),

                _PermissionRow(
                  label: 'Contacts',
                  value: _contactAccess,
                  onChanged: (v) {
                    Haptics.selection();
                    setState(() => _contactAccess = v);
                  },
                ),
                const SizedBox(height: 14),
                _PermissionRow(
                  label: 'Transactions & Debts',
                  value: _txAccess,
                  onChanged: (v) {
                    Haptics.selection();
                    setState(() {
                      _txAccess = v;
                      if (v == 'none') _txScope = 'own';
                    });
                  },
                ),

                // ── Visibility scope (only when tx access is not none) ──
                if (_txAccess != 'none') ...[
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'VISIBILITY',
                    style: AppTextStyles.caption.copyWith(
                      color: context.cs.onSurfaceVariant,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  _ScopeOption(
                    value: 'own',
                    selected: _txScope == 'own',
                    label: 'Own transactions only',
                    description:
                        'Only sees transactions they personally recorded',
                    onTap: () {
                      Haptics.selection();
                      setState(() => _txScope = 'own');
                    },
                  ),
                  const SizedBox(height: 8),
                  _ScopeOption(
                    value: 'staff',
                    selected: _txScope == 'staff',
                    label: 'All staff transactions',
                    description:
                        "Sees transactions from all staff, but not the owner's",
                    onTap: () {
                      Haptics.selection();
                      setState(() => _txScope = 'staff');
                    },
                  ),
                  const SizedBox(height: 8),
                  _ScopeOption(
                    value: 'all',
                    selected: _txScope == 'all',
                    label: 'Full business view',
                    description:
                        'Sees all transactions including owner. Also unlocks analytics',
                    onTap: () {
                      Haptics.selection();
                      setState(() => _txScope = 'all');
                    },
                  ),
                ],

                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.base),
                  Text(
                    _error!,
                    style:
                        AppTextStyles.caption.copyWith(color: context.cs.error),
                  ),
                ],

                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: 'Send Invite',
                  isLoading: _loading,
                  icon: Icons.send_outlined,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Permission row ────────────────────────────────────────────────────────────

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String value; // 'none' | 'view' | 'manage'
  final void Function(String) onChanged;

  static const _options = [
    ('none', 'No access'),
    ('view', 'View only'),
    ('manage', 'Manage'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelMd),
        const SizedBox(height: 8),
        Row(
          children: _options.map((opt) {
            final selected = value == opt.$1;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 6),
                child: GestureDetector(
                  onTap: () => onChanged(opt.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primary
                          : context.cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected
                            ? AppColors.primary
                            : context.cs.outlineVariant,
                      ),
                    ),
                    child: Text(
                      opt.$2,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(
                        color: selected ? Colors.white : context.cs.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ── Scope option ──────────────────────────────────────────────────────────────

class _ScopeOption extends StatelessWidget {
  const _ScopeOption({
    required this.value,
    required this.selected,
    required this.label,
    required this.description,
    required this.onTap,
  });

  final String value;
  final bool selected;
  final String label;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withAlpha(12)
              : context.cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : context.cs.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    selected ? AppColors.primary : Colors.transparent,
                border: Border.all(
                  color: selected
                      ? AppColors.primary
                      : context.cs.outlineVariant,
                  width: 2,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check, size: 11, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.labelMd),
                  Text(
                    description,
                    style: AppTextStyles.caption.copyWith(
                      color: context.cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
