import 'package:app_core/app_core.dart';

import 'package:material_ui/material_ui.dart';

import '../../apps_api.dart';
import '../../apps_store.dart';
import '../../restaurant_admin_api.dart';
import '../pui.dart';
import 'shell.dart';
import 'store_pages.dart';

/// The admin endpoints of a restaurant menu, over the same client and session
/// token the rest of the dashboard uses. Null when the store has no HTTP api.
RestaurantAdminApi? menuApiOf(AppsStore store) {
  final api = store.api;
  return api is HttpAppsApi ? RestaurantAdminApi(api.client) : null;
}

/// «أقسام المنيو» of a restaurant app: the sections the dishes are grouped by,
/// read and written through `restaurant-admin`, the same place the app's menu
/// screen reads from.
class DashMenuCategoriesPage extends StatefulWidget {
  const DashMenuCategoriesPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  @override
  State<DashMenuCategoriesPage> createState() => _DashMenuCategoriesPageState();
}

class _DashMenuCategoriesPageState extends State<DashMenuCategoriesPage> {
  List<MenuCategory> _categories = const [];
  List<MenuItem> _items = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;

  RestaurantAdminApi? get _api => menuApiOf(widget.store);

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
      final cats = await api.categories(widget.app.id);
      final items = await api.items(widget.app.id);
      if (!mounted) return;
      setState(() {
        _categories = cats;
        _items = items;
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

  int _countIn(String categoryId) =>
      _items.where((i) => i.categoryId == categoryId).length;

  Future<void> _openForm([MenuCategory? category]) async {
    final api = _api;
    if (api == null) return;
    final saved = await showDialog<MenuCategory>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _MenuCategoryForm(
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

  Future<void> _delete(MenuCategory c) async {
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
      storeSnack(context, storeErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openItems(MenuCategory c) {
    Navigator.of(context).pushReplacementNamed(
      '/apps/${widget.app.id}/products?category=${Uri.encodeComponent(c.id)}',
    );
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
              child: Text('أقسام المنيو', style: t.a(20)),
            ),
            PuiButton(
              label: 'أضف قسم',
              onPressed: _busy ? null : () => _openForm(),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'الأقسام التي تظهر في التطبيق. أي تعديل هنا يظهر في المنيو فورًا.',
          style: t.p(11.5, FontWeight.w400, t.muted),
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
          PuiCard(
            child: Row(
              children: [
                Expanded(child: Text(_error!, style: t.p(12, FontWeight.w400, t.ink))),
                PuiButton(label: 'حاول مجددًا', ghost: true, onPressed: _load),
              ],
            ),
          )
        else if (_categories.isEmpty)
          PuiCard(
            child: Column(
              children: [
                Text('لا توجد أقسام في المنيو بعد', style: t.a(15)),
                const SizedBox(height: 6),
                Text(
                  'ابدأ بقسم واحد، وبعدها ضيف الأصناف جواه.',
                  style: t.p(12, FontWeight.w400, t.muted),
                ),
                const SizedBox(height: 14),
                PuiButton(label: 'أضف قسم', onPressed: () => _openForm()),
              ],
            ),
          )
        else
          for (final c in _categories)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PuiCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.name, style: t.p(13, FontWeight.w600, t.ink)),
                          const SizedBox(height: 4),
                          Text(
                            '${_countIn(c.id)} صنف',
                            style: t.p(11.5, FontWeight.w400, t.muted),
                          ),
                        ],
                      ),
                    ),
                    PuiButton(
                      label: 'افتح المنيو',
                      ghost: true,
                      onPressed: () => _openItems(c),
                    ),
                    const SizedBox(width: 8),
                    PuiButton(
                      label: 'تعديل',
                      ghost: true,
                      onPressed: _busy ? null : () => _openForm(c),
                    ),
                    const SizedBox(width: 8),
                    PuiButton(
                      label: 'حذف',
                      ghost: true,
                      onPressed: _busy ? null : () => _delete(c),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

/// «المنيو» of a restaurant app: the dishes, read and written through
/// `restaurant-admin`. The app's menu screen reads the same rows, so a dish
/// saved here is on the customer's screen on the next load.
/// The menu's rows in the order the table shows them: by name, so saving a
/// price never moves a dish to another row (the server's own order follows the
/// last update, which is what made «تعديل» open a different dish).
List<MenuItem> sortedMenuItems(Iterable<MenuItem> items) {
  final rows = [...items];
  // Name first so the owner reads the menu as they wrote it, then the id so
  // two dishes with one name keep one order too: List.sort is not stable, and
  // an order that flips between loads moves «تعديل» to another dish.
  rows.sort((a, b) {
    final byName = a.name.compareTo(b.name);
    return byName != 0 ? byName : a.id.compareTo(b.id);
  });
  return rows;
}

class DashMenuItemsPage extends StatefulWidget {
  const DashMenuItemsPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
    this.categoryFilter,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;
  final String? categoryFilter;

  @override
  State<DashMenuItemsPage> createState() => _DashMenuItemsPageState();
}

class _DashMenuItemsPageState extends State<DashMenuItemsPage> {
  final _search = TextEditingController();
  List<MenuCategory> _categories = const [];
  List<MenuItem> _items = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;

  RestaurantAdminApi? get _api => menuApiOf(widget.store);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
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
      final cats = await api.categories(widget.app.id);
      final items = await api.items(widget.app.id);
      if (!mounted) return;
      setState(() {
        _categories = cats;
        _items = items;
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
    return '';
  }

  /// The rows in the order they are shown. The server's order follows the
  /// last update, so a saved price moved a dish to another row and «تعديل»
  /// then opened a different dish than the one under the pointer. The name
  /// order never moves on an edit, and the row number beside it says which
  /// position each dish holds.
  List<MenuItem> get _visible {
    final q = _search.text.trim();
    final rows = [
      for (final i in _items)
        if (widget.categoryFilter == null ||
            i.categoryId == widget.categoryFilter)
          if (q.isEmpty || i.name.contains(q)) i,
    ];
    return sortedMenuItems(rows);
  }

  Future<void> _openForm([MenuItem? item]) async {
    final api = _api;
    if (api == null) return;
    final saved = await showDialog<MenuItem>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _MenuItemForm(
        t: widget.t,
        api: api,
        appId: widget.app.id,
        categories: _categories,
        item: item,
        initialCategory: widget.categoryFilter,
      ),
    );
    if (saved == null || !mounted) return;
    storeSnack(
      context,
      item == null ? 'تم إضافة الصنف' : 'تم حفظ التعديلات',
      ok: true,
    );
    await _load();
  }

  Future<void> _delete(MenuItem item) async {
    final api = _api;
    if (api == null) return;
    final yes = await storeConfirm(
      context,
      title: 'حذف الصنف «${item.name}»؟',
      confirm: 'حذف',
    );
    if (!yes || !mounted) return;
    setState(() => _busy = true);
    try {
      await api.deleteItem(widget.app.id, item.id);
      if (!mounted) return;
      storeSnack(context, 'تم حذف الصنف', ok: true);
      await _load();
    } catch (e) {
      if (!mounted) return;
      storeSnack(context, storeErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final rows = _visible;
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
                    hintText: 'دوّر باسم الصنف',
                    hintStyle: t.p(12, FontWeight.w400, t.muted),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            PuiButton(
              label: 'أضف صنف',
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
          PuiCard(
            child: Row(
              children: [
                Expanded(child: Text(_error!, style: t.p(12, FontWeight.w400, t.ink))),
                PuiButton(label: 'حاول مجددًا', ghost: true, onPressed: _load),
              ],
            ),
          )
        else if (rows.isEmpty)
          PuiCard(
            child: Column(
              children: [
                Text(
                  widget.categoryFilter == null
                      ? 'لا توجد أصناف في المنيو بعد'
                      : 'لا توجد أصناف في هذا القسم',
                  style: t.a(15),
                ),
                const SizedBox(height: 6),
                Text(
                  _categories.isEmpty
                      ? 'ابدأ بقسم الأول، وبعدها ضيف الصنف جواه.'
                      : 'أي صنف بتضيفه هنا بيظهر في التطبيق على طول.',
                  style: t.p(12, FontWeight.w400, t.muted),
                ),
                const SizedBox(height: 14),
                PuiButton(label: 'أضف صنف', onPressed: () => _openForm()),
              ],
            ),
          )
        else
          PuiCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: t.line),
                  _row(t, rows[i], i),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _row(Dash t, MenuItem item, int index) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    child: Row(
      children: [
        SizedBox(
          width: 22,
          child: Text(
            dashDigits('${index + 1}'),
            style: t.p(11.5, FontWeight.w600, t.muted),
          ),
        ),
        if (item.imageUrl.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Image.network(
              item.imageUrl,
              width: 40,
              height: 40,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => SizedBox(
                width: 40,
                height: 40,
                child: Icon(Icons.image_not_supported_outlined, size: 18, color: t.muted),
              ),
            ),
          )
        else
          Container(
            width: 40,
            height: 40,
            color: t.field,
            child: Icon(Icons.image_outlined, size: 18, color: t.muted),
          ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.name, style: t.p(13, FontWeight.w600, t.ink)),
              const SizedBox(height: 4),
              Text(
                _categoryName(item.categoryId),
                style: t.p(11.5, FontWeight.w400, t.muted),
              ),
            ],
          ),
        ),
        Text(
          AppMoney.price(item.price),
          style: t.p(12.5, FontWeight.w600, t.ink),
        ),
        const SizedBox(width: 16),
        PuiButton(
          label: 'تعديل',
          ghost: true,
          onPressed: _busy ? null : () => _openForm(item),
        ),
        const SizedBox(width: 8),
        PuiButton(
          label: 'حذف',
          ghost: true,
          onPressed: _busy ? null : () => _delete(item),
        ),
      ],
    ),
  );
}

/// The add/edit form of a menu section.
class _MenuCategoryForm extends StatefulWidget {
  const _MenuCategoryForm({
    required this.t,
    required this.api,
    required this.appId,
    this.category,
  });

  final Dash t;
  final RestaurantAdminApi api;
  final String appId;
  final MenuCategory? category;

  @override
  State<_MenuCategoryForm> createState() => _MenuCategoryFormState();
}

class _MenuCategoryFormState extends State<_MenuCategoryForm> {
  late final _name = TextEditingController(text: widget.category?.name ?? '');
  String? _nameError;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'اكتب اسم القسم');
      return;
    }
    setState(() {
      _busy = true;
      _nameError = null;
    });
    try {
      final category = widget.category;
      final saved = category == null
          ? await widget.api.createCategory(widget.appId, name)
          : await widget.api.updateCategory(widget.appId, category.id, {
              'name': name,
            });
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _nameError = storeErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return Dialog(
      backgroundColor: t.panel,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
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
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: PuiButton(
                      label: 'إلغاء',
                      ghost: true,
                      onPressed: _busy
                          ? null
                          : () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PuiButton(
                      label: 'حفظ',
                      loading: _busy,
                      onPressed: _busy ? null : _save,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The add/edit form of a dish. The price is sent as `pricePounds`, the name
/// the admin endpoint stores it under; sending it as `price` saves a zero.
class _MenuItemForm extends StatefulWidget {
  const _MenuItemForm({
    required this.t,
    required this.api,
    required this.appId,
    required this.categories,
    this.item,
    this.initialCategory,
  });

  final Dash t;
  final RestaurantAdminApi api;
  final String appId;
  final List<MenuCategory> categories;
  final MenuItem? item;
  final String? initialCategory;

  @override
  State<_MenuItemForm> createState() => _MenuItemFormState();
}

class _MenuItemFormState extends State<_MenuItemForm> {
  late final _name = TextEditingController(text: widget.item?.name ?? '');
  late final _price = TextEditingController(
    text: widget.item == null || widget.item!.price == 0
        ? ''
        : widget.item!.price.toStringAsFixed(0),
  );
  late final _description = TextEditingController(
    text: widget.item?.description ?? '',
  );
  late final _oldPrice = TextEditingController(
    text: widget.item?.oldPrice == null
        ? ''
        : widget.item!.oldPrice!.toStringAsFixed(0),
  );
  late bool _isNew = widget.item?.isNew ?? false;
  late String? _categoryId =
      widget.item?.categoryId ?? widget.initialCategory;
  late String? _imageUrl = widget.item?.imageUrl;
  String? _nameError;
  String? _priceError;
  String? _oldPriceError;
  String? _categoryError;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _oldPrice.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final priceText = _price.text.trim().replaceAll(',', '.');
    final price = double.tryParse(priceText);
    var bad = false;
    if (name.isEmpty) {
      _nameError = 'اكتب اسم الصنف';
      bad = true;
    }
    if (price == null || price <= 0) {
      _priceError = 'اكتب سعر أكبر من صفر';
      bad = true;
    }
    if (_categoryId == null || _categoryId!.isEmpty) {
      _categoryError = 'اختار قسم من أقسام المنيو';
      bad = true;
    }
    // A price before the discount is optional; when it is there it must be
    // higher than the price, or it is not a discount at all.
    final oldText = _oldPrice.text.trim().replaceAll(',', '.');
    final oldPrice = oldText.isEmpty ? null : double.tryParse(oldText);
    if (oldText.isNotEmpty &&
        (price == null || oldPrice == null || oldPrice <= price)) {
      _oldPriceError = 'السعر قبل الخصم لازم يكون أعلى من السعر';
      bad = true;
    }
    if (bad) {
      setState(() {});
      return;
    }
    setState(() {
      _busy = true;
      _nameError = null;
      _priceError = null;
      _oldPriceError = null;
      _categoryError = null;
    });
    final body = <String, dynamic>{
      'categoryId': _categoryId,
      'name': name,
      'description':
          _description.text.trim().isEmpty ? null : _description.text.trim(),
      'pricePounds': price,
      'imageUrl': (_imageUrl ?? '').isEmpty ? null : _imageUrl,
      // Sent every time so clearing the field really clears the discount.
      'oldPrice': oldPrice,
      'isNew': _isNew,
    };
    try {
      final item = widget.item;
      final saved = item == null
          ? await widget.api.createItem(widget.appId, body)
          : await widget.api.updateItem(widget.appId, item.id, body);
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _nameError = storeErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return Dialog(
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
                widget.item == null ? 'صنف جديد' : 'تعديل الصنف',
                style: t.a(18),
              ),
              const SizedBox(height: 18),
              StoreImageField(
                t: t,
                label: 'صورة الصنف',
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
                label: 'اسم الصنف',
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
                    color: _categoryError == null ? t.line : const Color(0xFF8C1D18),
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _categoryId,
                    isExpanded: true,
                    hint: Text(
                      widget.categories.isEmpty
                          ? 'لا توجد أقسام في المنيو'
                          : 'اختار القسم',
                      style: t.p(12, FontWeight.w400, t.muted),
                    ),
                    items: [
                      for (final c in widget.categories)
                        DropdownMenuItem(
                          value: c.id,
                          child: Text(c.name, style: t.p(12.5, FontWeight.w400, t.ink)),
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
              StoreField(
                t: t,
                label: 'السعر',
                controller: _price,
                error: _priceError,
                required: true,
                keyboard: TextInputType.number,
              ),
              const SizedBox(height: 14),
              StoreField(
                t: t,
                label: 'السعر قبل الخصم (اختياري)',
                controller: _oldPrice,
                error: _oldPriceError,
                keyboard: TextInputType.number,
              ),
              const SizedBox(height: 6),
              Text(
                'لو كتبت رقم أعلى من السعر، الصنف يظهر في «خصومات» على هوم التطبيق.',
                style: t.p(11, FontWeight.w400, t.muted),
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () => setState(() => _isNew = !_isNew),
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: Checkbox(
                        value: _isNew,
                        onChanged: (v) => setState(() => _isNew = v ?? false),
                        materialTapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'جديد — يظهر في «أضيف حديثًا» على هوم التطبيق',
                        style: t.p(11.5, FontWeight.w500, t.ink),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              StoreField(
                t: t,
                label: 'الوصف',
                controller: _description,
                multiline: true,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: PuiButton(
                      label: 'إلغاء',
                      ghost: true,
                      onPressed: _busy
                          ? null
                          : () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PuiButton(
                      label: 'حفظ',
                      loading: _busy,
                      onPressed: _busy ? null : _save,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
