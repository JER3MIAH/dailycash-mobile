import 'dart:async';

import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_spacing.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/core/navigation/app_routes.dart';
import 'package:dailycash/src/features/contacts/data/models/contact_models.dart';
import 'package:dailycash/src/features/contacts/data/providers/contacts_providers.dart';
import 'package:dailycash/src/shared/services/app_snackbar.dart';
import 'package:dailycash/src/shared/utils/format_utils.dart';
import 'package:dailycash/src/shared/widgets/app_empty_state.dart';
import 'package:dailycash/src/shared/widgets/app_loading.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ContactsScreen extends ConsumerStatefulWidget {
  const ContactsScreen({super.key});

  @override
  ConsumerState<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends ConsumerState<ContactsScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      ref.read(contactSearchQueryProvider.notifier).state = value.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    final contactsAsync = ref.watch(contactsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Contacts', style: AppTextStyles.h4),
        leading: const BackButton(),
      ),
      body: Column(
        children: [
          // ── Search bar ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base,
              AppSpacing.sm,
              AppSpacing.base,
              AppSpacing.sm,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearch,
              decoration: InputDecoration(
                hintText: 'Search contacts…',
                hintStyle: AppTextStyles.bodyMd.copyWith(
                  color: context.cs.onSurfaceVariant,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: context.cs.onSurfaceVariant,
                  size: 20,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(contactSearchQueryProvider.notifier).state =
                              '';
                        },
                      )
                    : null,
                filled: true,
                fillColor: context.cs.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: context.cs.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: context.cs.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.primary, width: 1.5),
                ),
              ),
            ),
          ),

          // ── List ───────────────────────────────────────────────────
          Expanded(
            child: contactsAsync.when(
              data: (data) => data.contacts.isEmpty
                  ? AppEmptyState(
                      title: 'No contacts yet',
                      subtitle: 'Add people you do business with',
                      icon: Icons.people_outline_rounded,
                      actionLabel: 'Add Contact',
                      onAction: () =>
                          unawaited(context.push(AppRoutes.addContact)),
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () async => ref.invalidate(contactsProvider),
                      child: ListView.separated(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                        itemCount: data.contacts.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1, indent: 56),
                        itemBuilder: (_, i) => _ContactTile(
                          contact: data.contacts[i],
                          onDelete: () =>
                              _delete(context, ref, data.contacts[i].id),
                        ),
                      ),
                    ),
              loading: () => const AppLoading(),
              error: (e, _) => AppErrorState(
                message: e.toString(),
                onRetry: () => ref.invalidate(contactsProvider),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'contacts_fab',
        onPressed: () => unawaited(context.push(AppRoutes.addContact)),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.person_add_rounded, color: Colors.white),
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final ok = await ref.read(contactMutationProvider.notifier).delete(id);
    if (!context.mounted) return;
    if (ok) {
      AppSnackbar.success(context, 'Contact deleted');
      ref.invalidate(contactsProvider);
    } else {
      final err = ref.read(contactMutationProvider).error;
      AppSnackbar.error(context, err?.toString() ?? 'Failed to delete');
    }
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.contact,
    required this.onDelete,
  });

  final ContactModel contact;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final initials = FormatUtils.initials(contact.name);

    return Dismissible(
      key: Key(contact.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.errorSurface,
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete contact?'),
            content: const Text('This action cannot be undone.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => onDelete(),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.xs,
        ),
        leading: CircleAvatar(
          radius: 20,
          backgroundColor: context.cs.primaryContainer,
          child: Text(
            initials,
            style: AppTextStyles.labelMd.copyWith(color: AppColors.primary),
          ),
        ),
        title: Text(contact.name, style: AppTextStyles.labelLg),
        subtitle: Text(
          contact.phone ?? contact.email ?? 'No contact info',
          style: AppTextStyles.caption,
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: context.cs.onSurfaceVariant,
        ),
      ),
    );
  }
}
