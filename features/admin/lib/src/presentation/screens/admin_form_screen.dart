import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../admin_config.dart';
import '../../admin_strings.dart';
import '../../domain/entities/admin_collection.dart';
import '../../domain/repositories/admin_repository.dart';
import '../cubit/admin_form_cubit.dart';

/// Add / edit one record: text fields, an icon grid from the shared icon
/// table, and an image (upload and/or URL). Pure UI (rule 12).
class AdminFormScreen extends StatelessWidget {
  const AdminFormScreen({
    super.key,
    required this.appId,
    required this.repository,
    required this.config,
    required this.collection,
    this.record,
    this.pickImage,
  });

  final String appId;
  final AdminRepository repository;
  final AdminConfig config;
  final AdminCollection collection;
  final AdminRecord? record;
  final AdminImagePicker? pickImage;

  @override
  Widget build(BuildContext context) {
    final s = AdminStrings.forAppLanguage;
    return BlocProvider(
      create: (_) => AdminFormCubit(
        repository: repository,
        appId: appId,
        collection: collection,
        initial: record,
      ),
      child: BlocListener<AdminFormCubit, AdminFormState>(
        listenWhen: (a, b) => a.saved != b.saved && b.saved != null,
        listener: (context, _) => Navigator.of(context).pop(true),
        child: MidnightScaffold(
          tint: MidnightTint.app,
          child: SafeArea(
            child: Column(
              children: [
                MidnightAppBar(
                  title: record == null ? s.add : s.edit,
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: _Fields(
                    collection: collection,
                    repository: repository,
                    appId: appId,
                    initial: record ?? const AdminRecord(),
                    allowUrl: config.allowImageUrlEntry,
                    pickImage: pickImage,
                    collections: config.collections,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Fields extends StatelessWidget {
  const _Fields({
    required this.collection,
    required this.repository,
    required this.appId,
    required this.initial,
    required this.allowUrl,
    required this.pickImage,
    required this.collections,
  });

  final List<AdminCollection> collections;
  final AdminCollection collection;
  final AdminRepository repository;
  final String appId;
  final AdminRecord initial;
  final bool allowUrl;
  final AdminImagePicker? pickImage;

  @override
  Widget build(BuildContext context) {
    final s = AdminStrings.forAppLanguage;
    final cubit = context.read<AdminFormCubit>();
    return BlocBuilder<AdminFormCubit, AdminFormState>(
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            for (final f in collection.fields) ...[
              if (f.type != AdminFieldType.toggle)
                Text(
                  f.required ? '${f.label} *' : f.label,
                  style: TextStyle(
                    color: state.missing.contains(f.key)
                        ? const Color(0xFFFF6B6B)
                        : Midnight.label,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              if (f.type != AdminFieldType.toggle) const SizedBox(height: 6),
              switch (f.type) {
                AdminFieldType.icon => _IconGrid(
                  selected: state.record.text(f.key),
                  onSelect: (k) => cubit.setValue(f.key, k),
                ),
                AdminFieldType.toggle => SwitchListTile(
                  key: Key('admin.field.${f.key}'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(f.label),
                  value:
                      state.record.values[f.key] as bool? ??
                      f.key == 'published',
                  onChanged: (v) => cubit.setValue(f.key, v),
                ),
                AdminFieldType.reference => _ReferenceField(
                  field: f,
                  repository: repository,
                  appId: appId,
                  collections: collections,
                  value: state.record.text(f.key),
                  onChanged: (v) => cubit.setValue(f.key, v),
                ),
                AdminFieldType.image => _ImageField(
                  field: f,
                  state: state,
                  allowUrl: allowUrl,
                  pickImage: pickImage,
                ),
                _ => TextFormField(
                  key: Key('admin.field.${f.key}'),
                  initialValue: initial.text(f.key),
                  keyboardType: f.type == AdminFieldType.number
                      ? TextInputType.number
                      : null,
                  maxLines: f.type == AdminFieldType.multiline ? 3 : 1,
                  onChanged: (v) => cubit.setValue(
                    f.key,
                    f.type == AdminFieldType.number ? num.tryParse(v) : v,
                  ),
                ),
              },
              const SizedBox(height: 14),
            ],
            if (state.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  state.errorMessage!,
                  key: const Key('admin.error'),
                  style: const TextStyle(color: Color(0xFFFF6B6B)),
                ),
              ),
            FilledButton(
              key: const Key('admin.save'),
              onPressed: state.saving || state.uploading ? null : cubit.save,
              child: Text(state.saving ? s.saving : s.save),
            ),
          ],
        );
      },
    );
  }
}

class _IconGrid extends StatelessWidget {
  const _IconGrid({required this.selected, required this.onSelect});

  final String? selected;
  final void Function(String?) onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _tile(
          key: const Key('admin.icon.none'),
          icon: Icons.block_rounded,
          on: selected == null,
          onTap: () => onSelect(null),
        ),
        for (final e in contentIcons.entries)
          _tile(
            key: Key('admin.icon.${e.key}'),
            icon: e.value,
            on: selected == e.key,
            onTap: () => onSelect(e.key),
          ),
      ],
    );
  }

  Widget _tile({
    required Key key,
    required IconData icon,
    required bool on,
    required VoidCallback onTap,
  }) => InkWell(
    key: key,
    borderRadius: BorderRadius.circular(12),
    onTap: onTap,
    child: Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: on
            ? MidnightTint.app.acc.withValues(alpha: 0.25)
            : Midnight.glass2,
        border: Border.all(
          color: on ? MidnightTint.app.acc : Midnight.line,
          width: on ? 2 : 1,
        ),
      ),
      child: Icon(icon, size: 22, color: Midnight.ink),
    ),
  );
}

class _ImageField extends StatelessWidget {
  const _ImageField({
    required this.field,
    required this.state,
    required this.allowUrl,
    required this.pickImage,
  });

  final AdminField field;
  final AdminFormState state;
  final bool allowUrl;
  final AdminImagePicker? pickImage;

  @override
  Widget build(BuildContext context) {
    final s = AdminStrings.forAppLanguage;
    final cubit = context.read<AdminFormCubit>();
    final url = state.record.text(field.key);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 110,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Midnight.glass2,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Midnight.line),
          ),
          child: ContentImage(
            imageUrl: url,
            iconKey: state.record.text('iconKey'),
            color: Midnight.muted,
            iconSize: 36,
          ),
        ),
        const SizedBox(height: 8),
        if (allowUrl)
          TextFormField(
            key: Key('admin.field.${field.key}'),
            initialValue: url,
            decoration: InputDecoration(hintText: s.imageUrlHint),
            onChanged: (v) => cubit.setValue(field.key, v),
          ),
        if (pickImage != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OutlinedButton.icon(
              key: const Key('admin.upload'),
              onPressed: state.uploading
                  ? null
                  : () async {
                      final picked = await pickImage!();
                      if (picked != null) {
                        await cubit.uploadImage(picked, field.key);
                      }
                    },
              icon: const Icon(Icons.upload_rounded, size: 18),
              label: Text(state.uploading ? s.uploading : s.uploadImage),
            ),
          ),
      ],
    );
  }
}

/// A dropdown of another collection's records; stores the chosen id.
class _ReferenceField extends StatefulWidget {
  const _ReferenceField({
    required this.field,
    required this.repository,
    required this.appId,
    required this.collections,
    required this.value,
    required this.onChanged,
  });

  final AdminField field;
  final AdminRepository repository;
  final String appId;
  final List<AdminCollection> collections;
  final String? value;
  final void Function(String?) onChanged;

  @override
  State<_ReferenceField> createState() => _ReferenceFieldState();
}

class _ReferenceFieldState extends State<_ReferenceField> {
  late Future<List<AdminRecord>> _future;

  AdminCollection? get _target {
    for (final c in widget.collections) {
      if (c.id == widget.field.refCollection) return c;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = widget.repository.list(widget.appId, widget.field.refCollection!);
  }

  @override
  Widget build(BuildContext context) {
    final s = AdminStrings.forAppLanguage;
    return FutureBuilder<List<AdminRecord>>(
      future: _future,
      builder: (context, snap) {
        if (snap.hasError) {
          return Row(
            children: [
              Expanded(
                child: Text(
                  s.choicesLoadFailed,
                  style: TextStyle(color: Midnight.muted),
                ),
              ),
              TextButton(
                key: Key('admin.ref.retry.${widget.field.key}'),
                onPressed: () => setState(_load),
                child: Text(s.retry),
              ),
            ],
          );
        }
        if (!snap.hasData) {
          return const LinearProgressIndicator();
        }
        final titleKey = _target?.titleKey ?? 'name';
        final records = snap.data!.where((r) => r.id != null).toList();
        final ids = records.map((r) => r.id).toSet();
        return DropdownButtonFormField<String>(
          key: Key('admin.field.${widget.field.key}'),
          initialValue: ids.contains(widget.value) ? widget.value : null,
          items: [
            for (final r in records)
              DropdownMenuItem(
                value: r.id,
                child: Text(r.text(titleKey) ?? r.id!),
              ),
          ],
          onChanged: widget.onChanged,
        );
      },
    );
  }
}
