import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../admin_config.dart';
import '../../admin_strings.dart';
import '../../domain/entities/admin_collection.dart';
import '../../domain/repositories/admin_repository.dart';
import '../cubit/admin_cubit.dart';
import 'admin_form_screen.dart';

/// The records of one collection: thumbnail, title, edit and delete.
/// Loads from the backend with an error + retry state. Pure UI (rule 12).
class AdminRecordsScreen extends StatelessWidget {
  const AdminRecordsScreen({
    super.key,
    required this.appId,
    required this.repository,
    required this.config,
    required this.collection,
    this.pickImage,
  });

  final String appId;
  final AdminRepository repository;
  final AdminConfig config;
  final AdminCollection collection;
  final AdminImagePicker? pickImage;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminCubit(
        repository: repository,
        appId: appId,
        collection: collection,
      )..load(),
      child: _View(
        repository: repository,
        config: config,
        pickImage: pickImage,
      ),
    );
  }
}

class _View extends StatelessWidget {
  const _View({
    required this.repository,
    required this.config,
    required this.pickImage,
  });

  final AdminRepository repository;
  final AdminConfig config;
  final AdminImagePicker? pickImage;

  Future<void> _edit(BuildContext context, AdminRecord? record) async {
    final cubit = context.read<AdminCubit>();
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AdminFormScreen(
          appId: cubit.appId,
          repository: repository,
          config: config,
          collection: cubit.collection,
          record: record,
          pickImage: pickImage,
        ),
      ),
    );
    if (saved == true) await cubit.load();
  }

  Future<void> _confirmDelete(BuildContext context, AdminRecord r) async {
    final s = AdminStrings.forAppLanguage;
    final cubit = context.read<AdminCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.deleteItemTitle),
        content: Text(
          s.deleteItemBody(r.text(cubit.collection.titleKey) ?? ''),
        ),
        actions: [
          TextButton(
            key: const Key('admin.delete.cancel'),
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          TextButton(
            key: const Key('admin.delete.confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (ok == true && r.id != null) await cubit.delete(r.id!);
  }

  @override
  Widget build(BuildContext context) {
    final s = AdminStrings.forAppLanguage;
    final collection = context.read<AdminCubit>().collection;
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: SafeArea(
        child: Column(
          children: [
            MidnightAppBar(
              title: collection.label,
              onBack: () => Navigator.of(context).maybePop(),
              trailing: IconButton(
                key: const Key('admin.add'),
                icon: Icon(Icons.add_rounded, color: Midnight.ink),
                onPressed: () => _edit(context, null),
              ),
            ),
            Expanded(
              child: BlocBuilder<AdminCubit, AdminState>(
                builder: (context, state) {
                  switch (state.status) {
                    case AdminStatus.idle:
                    case AdminStatus.loading:
                      return const Center(child: CircularProgressIndicator());
                    case AdminStatus.failure:
                      return ErrorRetry(
                        message: state.errorMessage ?? s.itemsLoadFailed,
                        onRetry: () => context.read<AdminCubit>().retry(),
                      );
                    case AdminStatus.ready:
                      if (state.records.isEmpty) {
                        return Center(
                          child: Text(
                            s.noItems,
                            key: const Key('admin.empty'),
                            style: TextStyle(color: Midnight.muted),
                          ),
                        );
                      }
                      return ListView(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        children: [
                          if (state.errorMessage != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(
                                state.errorMessage!,
                                style: const TextStyle(
                                  color: Color(0xFFFF6B6B),
                                ),
                              ),
                            ),
                          for (final r in state.records)
                            _Row(
                              record: r,
                              collection: collection,
                              deleting: state.deletingId == r.id,
                              onEdit: () => _edit(context, r),
                              onDelete: () => _confirmDelete(context, r),
                            ),
                        ],
                      );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.record,
    required this.collection,
    required this.deleting,
    required this.onEdit,
    required this.onDelete,
  });

  final AdminRecord record;
  final AdminCollection collection;
  final bool deleting;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final subtitleKey = collection.subtitleKey;
    final subtitle = subtitleKey == null ? null : record.text(subtitleKey);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        key: Key('admin.record.${record.id}'),
        radius: 16,
        padding: const EdgeInsets.all(12),
        onTap: onEdit,
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Midnight.glass2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ContentImage(
                imageUrl: record.text('imageUrl'),
                iconKey: record.text('iconKey'),
                color: Midnight.label,
                iconSize: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.text(collection.titleKey) ?? '',
                    style: TextStyle(
                      color: Midnight.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Midnight.muted, fontSize: 12),
                    ),
                ],
              ),
            ),
            if (deleting)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              IconButton(
                key: Key('admin.delete.${record.id}'),
                icon: Icon(Icons.delete_outline_rounded, color: Midnight.muted),
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }
}
