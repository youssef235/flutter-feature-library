import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../store_admin_api.dart';
import '../pui.dart';
import 'shell.dart';
import 'store_pages.dart';

/// صفحة الأقسام: the groups the catalog is organised by. A list with a drag
/// handle, not a table, because the order is the thing the owner changes most.
class DashStoreCategoriesPage extends StatefulWidget {
  const DashStoreCategoriesPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  @override
  State<DashStoreCategoriesPage> createState() => _DashStoreCategoriesPageState();
}

class _DashStoreCategoriesPageState extends State<DashStoreCategoriesPage> {
  static const _size = 50;

  List<StoreCategory> _items = const [];
  int _total = 0;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  StoreAdminApi? get _api => adminApiOf(widget.store);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = _api;
    if (api == null) {
      setState(() {
        _loading = false;
        _error = 'تعذّر الوصول إلى السيرفر. سجّل دخولك مجددًا.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final paged = await api.categories(widget.app.id, size: _size);
      if (!mounted) return;
      setState(() {
        _items = paged.items;
        _total = paged.total;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = storeErrorMessage(e);
      });
    }
  }

  Future<void> _openForm([StoreCategory? category]) async {
    final api = _api;
    if (api == null) return;
    final saved = await showDialog<StoreCategory>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _CategoryForm(
        t: widget.t,
        api: api,
        appId: widget.app.id,
        category: category,
      ),
    );
    if (saved == null || !mounted) return;
    storeSnack(
      context,
      category == null ? 'تم إضافة القسم' : 'تم حفظ التعديلات',
      ok: true,
    );
    await _load();
  }

  Future<void> _delete(StoreCategory c) async {
    final api = _api;
    if (api == null) return;
    final yes = await storeConfirm(
      context,
      title: 'حذف القسم «${c.name}»؟',
      confirm: 'حذف',
    );
    if (!yes || !mounted) return;
    setState(() => _busy = true);
    try {
      await api.deleteCategory(widget.app.id, c.id);
      if (!mounted) return;
      storeSnack(context, 'تم حذف القسم', ok: true);
      await _load();
    } catch (e) {
      if (!mounted) return;
      if (storeErrorCode(e) == 'CATEGORY_NOT_EMPTY') {
        final open = await _blockedByProducts(storeErrorMessage(e));
        if (open && mounted) {
          Navigator.of(context).pushReplacementNamed(
            '/apps/${widget.app.id}/products?category=${Uri.encodeComponent(c.id)}',
          );
        }
      } else {
        storeSnack(context, storeErrorMessage(e));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The server refuses to delete a category that still has products. The
  /// dialog offers the products page filtered to that category.
  Future<bool> _blockedByProducts(String message) async {
    final t = widget.t;
    final answer = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: t.panel,
          title: Text('القسم فيه منتجات', style: t.a(16)),
          content: Text(message, style: t.p(12.5, FontWeight.w400, t.ink)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text('إلغاء', style: t.p(12.5, FontWeight.w400, t.muted)),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(
                'افتح ${StorePageKind.products.labelFor(widget.app)}',
                style: t.p(12.5, FontWeight.w600, t.accent),
              ),
            ),
          ],
        ),
      ),
    );
    return answer ?? false;
  }

  /// The list order is the stored `position`. A drag sends the new position of
  /// every row that moved, then reloads so the list shows what the server kept.
  Future<void> _reorder(int oldIndex, int newIndex) async {
    final api = _api;
    if (api == null || _busy) return;
    final next = [..._items];
    final moved = next.removeAt(oldIndex);
    next.insert(newIndex, moved);
    setState(() => _items = next);
    setState(() => _busy = true);
    try {
      for (var i = 0; i < next.length; i++) {
        if (next[i].position == i) continue;
        await api.updateCategory(widget.app.id, next[i].id, {'position': i});
      }
      if (!mounted) return;
      storeSnack(context, 'تم حفظ التعديلات', ok: true);
      await _load();
    } catch (e) {
      if (!mounted) return;
      storeSnack(context, storeErrorMessage(e));
      await _load();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _demo() async {
    final api = _api;
    if (api == null) return;
    setState(() => _busy = true);
    try {
      final counts = await api.demoContent(widget.app.id);
      if (!mounted) return;
      storeSnack(
        context,
        'تم تحميل ${dashDigits('${counts['products'] ?? 0}')} منتج '
        'و${dashDigits('${counts['categories'] ?? 0}')} أقسام',
        ok: true,
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      storeSnack(context, storeErrorMessage(e));
      // The empty state may be stale: the store already has content.
      await _load();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              _total == 0
                  ? 'لا توجد أقسام بعد'
                  : '${dashDigits('$_total')} أقسام',
              style: t.p(12, FontWeight.w400, t.muted),
            ),
            const Spacer(),
            PuiButton(
              label: 'أضف قسم',
              onPressed: _busy ? null : () => _openForm(),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_loading)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: t.accent),
              ),
            ),
          )
        else if (_error != null)
          _ErrorBox(t: t, text: _error!, onRetry: _load)
        else if (_items.isEmpty)
          _Empty(t: t, busy: _busy, onAdd: _openForm, onDemo: _demo)
        else
          Container(
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: _items.length,
              onReorderItem: _reorder,
              itemBuilder: (context, i) {
                final c = _items[i];
                return Container(
                  key: ValueKey<String>(c.id),
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: t.line)),
                  ),
                  child: Row(
                    children: [
                      ReorderableDragStartListener(
                        index: i,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Icon(
                            Icons.drag_indicator,
                            size: 18,
                            color: t.muted,
                          ),
                        ),
                      ),
                      Container(
                        width: 36,
                        height: 36,
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: t.shade,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: c.imageUrl.isNotEmpty
                            ? Image.network(
                                c.imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Icon(
                                  Icons.broken_image_outlined,
                                  size: 16,
                                  color: t.muted,
                                ),
                              )
                            : Icon(
                                Icons.category_outlined,
                                size: 16,
                                color: t.muted,
                              ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.p(12.5, FontWeight.w600, t.ink),
                            ),
                            if (c.subtitle.isNotEmpty)
                              Text(
                                c.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.p(11.5, FontWeight.w400, t.muted),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          '${dashDigits('${c.productCount}')} منتج',
                          style: t.p(11.5, FontWeight.w400, t.muted),
                        ),
                      ),
                      TextButton(
                        onPressed: () => _openForm(c),
                        child: Text(
                          'تعديل',
                          style: t.p(11.5, FontWeight.w600, t.accent),
                        ),
                      ),
                      TextButton(
                        onPressed: () => _delete(c),
                        child: Text(
                          'حذف',
                          style: t.p(
                            11.5,
                            FontWeight.w600,
                            const Color(0xFF8C1D18),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({
    required this.t,
    required this.busy,
    required this.onAdd,
    required this.onDemo,
  });

  final Dash t;
  final bool busy;
  final VoidCallback onAdd;
  final VoidCallback onDemo;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
    decoration: BoxDecoration(
      color: t.panel,
      border: Border.all(color: t.line),
      borderRadius: BorderRadius.circular(2),
    ),
    child: Column(
      children: [
        Text('لا توجد أقسام بعد', style: t.a(16)),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PuiButton(label: 'أضف قسم', onPressed: busy ? null : onAdd),
            const SizedBox(width: 10),
            PuiButton(
              label: 'حمّل كتالوج تجريبي',
              onPressed: busy ? null : onDemo,
              loading: busy,
              ghost: true,
            ),
          ],
        ),
      ],
    ),
  );
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.t, required this.text, required this.onRetry});

  final Dash t;
  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: t.panel,
      border: Border.all(color: const Color(0xFF8C1D18)),
      borderRadius: BorderRadius.circular(2),
    ),
    child: Column(
      children: [
        Text(text, style: t.p(12.5, FontWeight.w400, const Color(0xFF8C1D18))),
        const SizedBox(height: 12),
        PuiButton(label: 'جرّب مجددًا', onPressed: onRetry, ghost: true),
      ],
    ),
  );
}

class _CategoryForm extends StatefulWidget {
  const _CategoryForm({
    required this.t,
    required this.api,
    required this.appId,
    this.category,
  });

  final Dash t;
  final StoreAdminApi api;
  final String appId;
  final StoreCategory? category;

  @override
  State<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends State<_CategoryForm> {
  late final _name = TextEditingController(text: widget.category?.name ?? '');
  late final _subtitle = TextEditingController(
    text: widget.category?.subtitle ?? '',
  );
  late final _position = TextEditingController(
    text: widget.category == null ? '' : '${widget.category!.position}',
  );
  String? _imageUrl;
  String _iconKey = '';

  bool _saving = false;
  String? _nameError;
  List<String> _iconKeys = const [];
  bool _iconsLoading = false;

  @override
  void initState() {
    super.initState();
    _imageUrl = (widget.category?.imageUrl.isEmpty ?? true)
        ? null
        : widget.category!.imageUrl;
    _iconKey = widget.category?.iconKey ?? '';
    _loadIcons();
  }

  Future<void> _loadIcons() async {
    setState(() => _iconsLoading = true);
    try {
      final keys = await widget.api.iconKeys();
      if (!mounted) return;
      setState(() {
        _iconKeys = keys;
        _iconsLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _iconsLoading = false);
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _subtitle, _position]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final name = _name.text.trim();
    if (name.isEmpty || name.length > 120) {
      setState(() => _nameError = 'اكتب اسم القسم (لحد ١٢٠ حرف).');
      return;
    }
    setState(() {
      _saving = true;
      _nameError = null;
    });
    final body = <String, dynamic>{
      'name': name,
      'subtitle': _subtitle.text.trim(),
      'iconKey': _iconKey,
      if (_imageUrl != null) 'imageUrl': _imageUrl,
      if (_position.text.trim().isNotEmpty)
        'position': int.tryParse(_position.text.trim()) ?? 0,
    };
    try {
      final saved = widget.category == null
          ? await widget.api.createCategory(widget.appId, body)
          : await widget.api.updateCategory(
              widget.appId,
              widget.category!.id,
              body,
            );
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } catch (e) {
      if (!mounted) return;
      final message = storeErrorMessage(e);
      setState(() {
        _saving = false;
        if (storeErrorCode(e) == 'INVALID_NAME') {
          _nameError = message;
        }
      });
      if (storeErrorCode(e) != 'INVALID_NAME') {
        storeSnack(context, message);
      }
    }
  }

  Future<void> _pickIcon() async {
    final t = widget.t;
    final picked = await showDialog<String>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: t.panel,
          title: Text('الأيقونة', style: t.a(16)),
          content: SizedBox(
            width: 420,
            height: 320,
            child: _iconsLoading
                ? const Center(child: CircularProgressIndicator())
                : _iconKeys.isEmpty
                ? Text(
                    'لا توجد أيقونات من السيرفر الآن.',
                    style: t.p(12, FontWeight.w400, t.muted),
                  )
                : SingleChildScrollView(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final k in _iconKeys)
                          InkWell(
                            onTap: () => Navigator.of(ctx).pop(k),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: k == _iconKey ? t.accent : t.shade,
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: Text(
                                k,
                                style: t.p(
                                  11.5,
                                  FontWeight.w400,
                                  k == _iconKey
                                      ? const Color(0xFFFFFFFF)
                                      : t.ink,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('إلغاء', style: t.p(12.5, FontWeight.w400, t.muted)),
            ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _iconKey = picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: t.panel,
        insetPadding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.category == null ? 'قسم جديد' : 'تعديل القسم',
                  style: t.a(18),
                ),
                const SizedBox(height: 18),
                StoreField(
                  t: t,
                  label: 'اسم القسم',
                  controller: _name,
                  error: _nameError,
                  required: true,
                ),
                const SizedBox(height: 14),
                StoreField(t: t, label: 'الوصف', controller: _subtitle),
                const SizedBox(height: 14),
                StoreImageField(
                  t: t,
                  label: 'صورة القسم',
                  url: _imageUrl,
                  onChanged: (url) => setState(() => _imageUrl = url),
                  upload: (bytes, name, type) => widget.api.uploadImage(
                    bytes: bytes,
                    filename: name,
                    contentType: type,
                    appId: widget.appId,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'الأيقونة',
                            style: t.p(11.5, FontWeight.w600, t.ink),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _iconKey.isEmpty ? 'لا توجد أيقونة مختارة' : _iconKey,
                            style: t.p(12, FontWeight.w400, t.muted),
                          ),
                        ],
                      ),
                    ),
                    PuiButton(
                      label: _iconKey.isEmpty ? 'اختار أيقونة' : 'تغيير',
                      onPressed: _iconsLoading ? null : _pickIcon,
                      ghost: true,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                StoreField(
                  t: t,
                  label: 'الترتيب',
                  controller: _position,
                  hint: 'سيبه فاضي وهو يتحط في الآخر',
                  keyboard: const TextInputType.numberWithOptions(decimal: false),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    PuiButton(
                      label: 'حفظ',
                      onPressed: _saving ? null : _save,
                      loading: _saving,
                    ),
                    const SizedBox(width: 10),
                    PuiButton(
                      label: 'إلغاء',
                      onPressed: _saving
                          ? null
                          : () => Navigator.of(context).pop(),
                      ghost: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
