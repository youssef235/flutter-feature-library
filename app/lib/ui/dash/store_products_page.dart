import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../store_admin_api.dart';
import '../build_choices.dart';
import '../pui.dart';
import 'shell.dart';
import 'store_pages.dart';

/// صفحة المنتجات: the table the owner works in, the form behind
/// «أضف منتج», and the empty state that can load the demo catalog.
class DashStoreProductsPage extends StatefulWidget {
  const DashStoreProductsPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
    this.categoryFilter,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  /// Opens the page narrowed to one category, from «افتح المنتجات».
  final String? categoryFilter;

  @override
  State<DashStoreProductsPage> createState() => _DashStoreProductsPageState();
}

class _DashStoreProductsPageState extends State<DashStoreProductsPage> {
  static const _size = 20;

  final _search = TextEditingController();
  List<StoreProduct> _items = const [];
  List<StoreCategory> _categories = const [];
  int _page = 0;
  int _total = 0;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  StoreAdminApi? get _api => adminApiOf(widget.store);

  @override
  void initState() {
    super.initState();
    _load();
    _loadCategories();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    final api = _api;
    if (api == null) return;
    try {
      final paged = await api.categories(widget.app.id);
      if (!mounted) return;
      setState(() => _categories = paged.items);
    } catch (_) {
      // The dropdown says so; the table itself still works.
    }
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
      final paged = await api.products(widget.app.id, page: _page, size: _size);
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

  String _categoryName(String id) {
    for (final c in _categories) {
      if (c.id == id) return c.name;
    }
    return '—';
  }

  List<StoreProduct> get _visible {
    final q = _search.text.trim();
    final byCategory = widget.categoryFilter == null
        ? _items
        : _items.where((p) => p.categoryId == widget.categoryFilter).toList();
    if (q.isEmpty) return byCategory;
    return byCategory
        .where((p) => p.name.toLowerCase().contains(q.toLowerCase()))
        .toList();
  }

  Future<void> _openForm([StoreProduct? product]) async {
    final api = _api;
    if (api == null) return;
    final saved = await showDialog<StoreProduct>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ProductForm(
        t: widget.t,
        api: api,
        appId: widget.app.id,
        categories: _categories,
        product: product,
      ),
    );
    if (saved == null || !mounted) return;
    storeSnack(
      context,
      product == null ? 'تم إضافة المنتج' : 'تم حفظ التعديلات',
      ok: true,
    );
    await _load();
    await _loadCategories();
  }

  Future<void> _delete(StoreProduct p) async {
    final api = _api;
    if (api == null) return;
    final yes = await storeConfirm(
      context,
      title: 'حذف المنتج؟ لن يمكن التراجع',
      confirm: 'حذف',
    );
    if (!yes || !mounted) return;
    setState(() => _busy = true);
    try {
      await api.deleteProduct(widget.app.id, p.id);
      if (!mounted) return;
      storeSnack(context, 'تم حذف المنتج', ok: true);
      await _load();
    } catch (e) {
      if (!mounted) return;
      storeSnack(context, storeErrorMessage(e));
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
      await _loadCategories();
    } catch (e) {
      if (!mounted) return;
      storeSnack(context, storeErrorMessage(e));
      // The empty state may be stale: the store already has content.
      await _load();
      await _loadCategories();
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
            Expanded(
              child: Container(
                height: 38,
                decoration: BoxDecoration(
                  color: t.field,
                  border: Border.all(color: t.line),
                  borderRadius: BorderRadius.circular(2),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  style: t.p(12.5, FontWeight.w400, t.ink),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    hintText: 'دوّر باسم المنتج',
                    hintStyle: t.p(12, FontWeight.w400, t.muted),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            PuiButton(
              label: 'أضف منتج',
              onPressed: _busy ? null : () => _openForm(),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // The app the customer opens carries the catalogue of its last build:
        // an owner who adds a product here sees it in the dashboard and not in
        // the preview, and nothing told him why. One line and the build
        // action, right above the list he is editing.
        if (!widget.app.building)
          Container(
            key: const Key('store.build.notice'),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: t.field,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 16, color: t.muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'التعديلات هنا بتظهر في التطبيق بعد بناء جديد.',
                    style: t.p(11.5, FontWeight.w500, t.ink),
                  ),
                ),
                const SizedBox(width: 12),
                PuiButton(
                  label: 'بناء',
                  onPressed: _busy
                      ? null
                      : () => showBuildSheet(
                          context,
                          store: widget.store,
                          app: widget.app,
                        ),
                ),
              ],
            ),
          ),
        // The content pages open before the app is built, so say plainly that a
        // build is running and this edit is not in it.
        if (widget.app.building)
          Container(
            key: const Key('store.building.notice'),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: t.field,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Row(
              children: [
                Icon(Icons.hourglass_top_rounded, size: 16, color: t.muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'التطبيق قيد البناء. ما تعدّله هنا يُحفظ، وسيظهر في '
                    'النسخة القادمة — البناء الجاري الآن لن يأخذ هذا التعديل.',
                    style: t.p(11.5, FontWeight.w500, t.ink),
                  ),
                ),
              ],
            ),
          ),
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
          _Notice(t: t, text: _error!, onRetry: _load)
        else if (_items.isEmpty)
          _EmptyState(t: t, busy: _busy, onAdd: _openForm, onDemo: _demo)
        else ...[
          _Table(
            t: t,
            items: _visible,
            categoryName: _categoryName,
            onEdit: _openForm,
            onDelete: _delete,
          ),
          const SizedBox(height: 12),
          StorePager(
            t: t,
            page: _page,
            size: _size,
            total: _total,
            onPage: (p) {
              setState(() => _page = p);
              _load();
            },
          ),
        ],
      ],
    );
  }
}

class _Table extends StatelessWidget {
  const _Table({
    required this.t,
    required this.items,
    required this.categoryName,
    required this.onEdit,
    required this.onDelete,
  });

  final Dash t;
  final List<StoreProduct> items;
  final String Function(String) categoryName;
  final void Function(StoreProduct) onEdit;
  final void Function(StoreProduct) onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: t.panel,
        border: Border.all(color: t.line),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Column(
        children: [
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: t.field,
              border: Border(bottom: BorderSide(color: t.line)),
            ),
            child: Row(
              children: [
                const SizedBox(width: 60),
                Expanded(flex: 4, child: _h('الاسم')),
                Expanded(flex: 2, child: _h('القسم')),
                Expanded(flex: 2, child: _h('السعر')),
                Expanded(flex: 2, child: _h('قديم')),
                Expanded(flex: 1, child: _h('جديد')),
                const SizedBox(width: 40),
              ],
            ),
          ),
          for (final p in items)
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: t.line)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: t.shade,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: p.imageUrl.isEmpty
                        ? Icon(Icons.image_outlined, size: 18, color: t.muted)
                        : Image.network(
                            p.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.broken_image_outlined,
                              size: 16,
                              color: t.muted,
                            ),
                          ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      p.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.p(12.5, FontWeight.w400, t.ink),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      categoryName(p.categoryId),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.p(12, FontWeight.w400, t.muted),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      '${dashDigits(_money(p.price))} ج',
                      // A price is a number: the numeral style, same family as
                      // the label beside it.
                      style: t.n(12.5, FontWeight.w600),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      p.oldPrice == null ? '—' : '${dashDigits(_money(p.oldPrice!))} ج',
                      style: t.p(12, FontWeight.w400, t.muted),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: p.isNew
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: t.accent.withValues(alpha: .12),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: Text(
                              'جديد',
                              style: t.p(11, FontWeight.w600, t.accent),
                            ),
                          )
                        : Text('—', style: t.p(11, FontWeight.w400, t.muted)),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'خيارات',
                    icon: Icon(Icons.more_horiz, size: 18, color: t.muted),
                    onSelected: (v) => v == 'edit' ? onEdit(p) : onDelete(p),
                    itemBuilder: (_) => [
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: Text('تعديل', style: t.p(12.5, FontWeight.w400, t.ink)),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Text(
                          'حذف',
                          style: t.p(12.5, FontWeight.w400, const Color(0xFF8C1D18)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'لا يوجد منتج بهذا الاسم في هذه الصفحة.',
                style: t.p(12, FontWeight.w400, t.muted),
              ),
            ),
        ],
      ),
    );
  }

  Widget _h(String s) => Text(s, style: t.p(11.5, FontWeight.w600, t.muted));

  static String _money(double v) {
    if (v == v.roundToDouble()) return v.toStringAsFixed(0);
    return v.toStringAsFixed(2);
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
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
        Text('لا توجد منتجات في المتجر بعد', style: t.a(16)),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PuiButton(label: 'أضف منتج', onPressed: busy ? null : onAdd),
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

class _Notice extends StatelessWidget {
  const _Notice({required this.t, required this.text, required this.onRetry});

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

/// The add/edit form. It sends only the keys it changed on an edit, and shows
/// the server's message under the field its `code` names.
class _ProductForm extends StatefulWidget {
  const _ProductForm({
    required this.t,
    required this.api,
    required this.appId,
    required this.categories,
    this.product,
  });

  final Dash t;
  final StoreAdminApi api;
  final String appId;
  final List<StoreCategory> categories;
  final StoreProduct? product;

  @override
  State<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<_ProductForm> {
  late final _name = TextEditingController(text: widget.product?.name ?? '');
  late final _brand = TextEditingController(text: widget.product?.brand ?? '');
  late final _desc = TextEditingController(
    text: widget.product?.description ?? '',
  );
  late final _price = TextEditingController(
    text: widget.product == null ? '' : _plain(widget.product!.price),
  );
  late final _oldPrice = TextEditingController(
    text: widget.product?.oldPrice == null
        ? ''
        : _plain(widget.product!.oldPrice!),
  );
  late String? _categoryId = widget.product?.categoryId;
  late bool _isNew = widget.product?.isNew ?? false;
  late List<String> _sizes = [...?widget.product?.sizes];
  late List<String> _colors = [...?widget.product?.colors];
  String? _imageUrl;

  bool _saving = false;
  String? _nameError;
  String? _priceError;
  String? _categoryError;

  static String _plain(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

  @override
  void initState() {
    super.initState();
    _imageUrl = (widget.product?.imageUrl.isEmpty ?? true)
        ? null
        : widget.product!.imageUrl;
  }

  @override
  void dispose() {
    for (final c in [_name, _brand, _desc, _price, _oldPrice]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Client-side mirror of the server's rules, so the person sees the same
  /// answer before a round trip. The server stays the judge.
  bool _validate() {
    final name = _name.text.trim();
    final price = double.tryParse(_price.text.trim());
    final old = _oldPrice.text.trim().isEmpty
        ? null
        : double.tryParse(_oldPrice.text.trim());
    setState(() {
      _nameError = name.isEmpty || name.length > 120
          ? 'اكتب اسم المنتج (لحد ١٢٠ حرف).'
          : null;
      _priceError = price == null || price <= 0
          ? 'السعر لازم يكون أكبر من صفر.'
          : (old != null && old <= 0
                ? 'السعر القديم لازم يكون أكبر من صفر.'
                : null);
      _categoryError = _categoryId == null ? 'اختار قسم من أقسام التطبيق.' : null;
    });
    return _nameError == null && _priceError == null && _categoryError == null;
  }

  Map<String, dynamic> _body() {
    final price = double.tryParse(_price.text.trim()) ?? 0;
    final oldText = _oldPrice.text.trim();
    final old = oldText.isEmpty ? null : double.tryParse(oldText);
    return {
      'categoryId': _categoryId,
      'name': _name.text.trim(),
      'brand': _brand.text.trim(),
      'description': _desc.text.trim(),
      'price': price,
      'oldPrice': old,
      'isNew': _isNew,
      'sizes': _sizes,
      'colors': _colors,
      if (_imageUrl != null) 'imageUrl': _imageUrl,
    };
  }

  Future<void> _save() async {
    if (_saving || !_validate()) return;
    setState(() => _saving = true);
    try {
      final saved = widget.product == null
          ? await widget.api.createProduct(widget.appId, _body())
          : await widget.api.updateProduct(
              widget.appId,
              widget.product!.id,
              _body(),
            );
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } catch (e) {
      if (!mounted) return;
      final code = storeErrorCode(e);
      final message = storeErrorMessage(e);
      setState(() {
        _saving = false;
        switch (code) {
          case 'INVALID_NAME':
            _nameError = message;
          case 'INVALID_PRICE':
            _priceError = message;
          case 'CATEGORY_NOT_FOUND':
            _categoryError = message;
        }
      });
      if (!const {
        'INVALID_NAME',
        'INVALID_PRICE',
        'CATEGORY_NOT_FOUND',
      }.contains(code)) {
        storeSnack(context, message);
      }
    }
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
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.product == null ? 'منتج جديد' : 'تعديل المنتج',
                  style: t.a(18),
                ),
                const SizedBox(height: 18),
                StoreImageField(
                  t: t,
                  label: 'صورة المنتج',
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
                StoreField(
                  t: t,
                  label: 'اسم المنتج',
                  controller: _name,
                  error: _nameError,
                  required: true,
                ),
                const SizedBox(height: 14),
                Text('القسم', style: t.p(11.5, FontWeight.w600, t.ink)),
                const SizedBox(height: 6),
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: t.field,
                    border: Border.all(
                      color: _categoryError == null
                          ? t.line
                          : const Color(0xFF8C1D18),
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _categoryId,
                      isExpanded: true,
                      dropdownColor: t.panel,
                      hint: Text(
                        widget.categories.isEmpty
                            ? 'لا توجد أقسام في هذا التطبيق'
                            : 'اختار القسم',
                        style: t.p(12, FontWeight.w400, t.muted),
                      ),
                      items: [
                        for (final c in widget.categories)
                          DropdownMenuItem<String>(
                            value: c.id,
                            child: Text(
                              c.name,
                              style: t.p(12.5, FontWeight.w400, t.ink),
                            ),
                          ),
                      ],
                      onChanged: widget.categories.isEmpty
                          ? null
                          : (v) => setState(() => _categoryId = v),
                    ),
                  ),
                ),
                if (_categoryError != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _categoryError!,
                    style: t.p(11, FontWeight.w400, const Color(0xFF8C1D18)),
                  ),
                ],
                const SizedBox(height: 14),
                StoreField(t: t, label: 'الماركة', controller: _brand),
                const SizedBox(height: 14),
                StoreField(
                  t: t,
                  label: 'الوصف',
                  controller: _desc,
                  multiline: true,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: StoreField(
                        t: t,
                        label: 'السعر',
                        controller: _price,
                        error: _priceError,
                        keyboard: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        required: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StoreField(
                        t: t,
                        label: 'السعر قبل الخصم',
                        controller: _oldPrice,
                        keyboard: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text('جديد', style: t.p(11.5, FontWeight.w600, t.ink)),
                    const SizedBox(width: 10),
                    Switch(
                      value: _isNew,
                      activeThumbColor: t.accent,
                      onChanged: (v) => setState(() => _isNew = v),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                StoreChipsField(
                  t: t,
                  label: 'المقاسات',
                  values: _sizes,
                  onChanged: (v) => setState(() => _sizes = v),
                ),
                const SizedBox(height: 14),
                StoreChipsField(
                  t: t,
                  label: 'الألوان',
                  values: _colors,
                  onChanged: (v) => setState(() => _colors = v),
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
