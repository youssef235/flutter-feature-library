import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../store_admin_api.dart';
import '../pui.dart';
import 'shell.dart';
import 'store_pages.dart';

/// صفحة البنرات. Two shapes live here: the new multi-banner list (feature
/// `banners`) and the older single home banner a store app still carries. The
/// page shows the list when the app has the feature, the single card when it
/// does not.
class DashStoreBannersPage extends StatefulWidget {
  const DashStoreBannersPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  @override
  State<DashStoreBannersPage> createState() => _DashStoreBannersPageState();
}

class _DashStoreBannersPageState extends State<DashStoreBannersPage> {
  static const _max = 10;

  List<StoreBanner> _items = const [];
  StoreLegacyBanner _legacy = const StoreLegacyBanner.empty();
  bool _loading = true;
  bool _busy = false;
  String? _error;

  bool get _multi => widget.app.components.contains('banners');
  StoreAdminApi? get _api => adminApiOf(widget.store);
  String? get _uid => widget.store.userId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = _api;
    final uid = _uid;
    if (api == null || uid == null) {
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
      if (_multi) {
        final (items, _) = await api.banners(uid, widget.app.id);
        if (!mounted) return;
        setState(() {
          _items = items;
          _loading = false;
        });
      } else {
        final legacy = await api.legacyBanner(widget.app.id);
        if (!mounted) return;
        setState(() {
          _legacy = legacy;
          _loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = storeErrorMessage(e);
      });
    }
  }

  Future<void> _openForm([StoreBanner? banner]) async {
    final api = _api;
    final uid = _uid;
    if (api == null || uid == null) return;
    final saved = await showDialog<StoreBanner>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _BannerForm(
        t: widget.t,
        api: api,
        userId: uid,
        appId: widget.app.id,
        banner: banner,
      ),
    );
    if (saved == null || !mounted) return;
    storeSnack(context, 'تم حفظ البنر', ok: true);
    await _load();
  }

  Future<void> _delete(StoreBanner b) async {
    final api = _api;
    final uid = _uid;
    if (api == null || uid == null) return;
    final yes = await storeConfirm(
      context,
      title: 'حذف البنر؟',
      confirm: 'حذف',
    );
    if (!yes || !mounted) return;
    setState(() => _busy = true);
    try {
      await api.deleteBanner(uid, widget.app.id, b.id);
      if (!mounted) return;
      storeSnack(context, 'تم حذف البنر', ok: true);
      await _load();
    } catch (e) {
      if (!mounted) return;
      storeSnack(context, storeErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reorder(int oldIndex, int newIndex) async {
    final api = _api;
    final uid = _uid;
    if (api == null || uid == null || _busy) return;
    final next = [..._items];
    final moved = next.removeAt(oldIndex);
    next.insert(newIndex, moved);
    setState(() => _items = next);
    setState(() => _busy = true);
    try {
      final saved = await api.reorderBanners(
        uid,
        widget.app.id,
        [for (final b in next) b.id],
      );
      if (!mounted) return;
      setState(() => _items = saved);
      storeSnack(context, 'تم ترتيب البنرات', ok: true);
    } catch (e) {
      if (!mounted) return;
      storeSnack(context, storeErrorMessage(e));
      await _load();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    if (_loading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: t.accent),
          ),
        ),
      );
    }
    if (_error != null) {
      return _ErrorBox(t: t, text: _error!, onRetry: _load);
    }
    return _multi ? _buildList(t) : _buildLegacy(t);
  }

  Widget _buildList(Dash t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              '${dashDigits('${_items.length}')} من ${dashDigits('$_max')}',
              style: t.p(12, FontWeight.w400, t.muted),
            ),
            const Spacer(),
            PuiButton(
              label: 'أضف بنر',
              onPressed: _busy || _items.length >= _max
                  ? null
                  : () => _openForm(),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_items.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Column(
              children: [
                Text('لا توجد بنرات بعد', style: t.a(16)),
                const SizedBox(height: 18),
                PuiButton(label: 'أضف بنر', onPressed: () => _openForm()),
              ],
            ),
          )
        else
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: _items.length,
            onReorderItem: _reorder,
            itemBuilder: (context, i) {
              final b = _items[i];
              return Container(
                key: ValueKey<String>(b.id),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: t.panel,
                  border: Border.all(color: t.line),
                  borderRadius: BorderRadius.circular(2),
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
                      width: 128,
                      height: 72,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: t.shade,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: b.imageUrl.isEmpty
                          ? Icon(Icons.image_outlined, size: 18, color: t.muted)
                          : Image.network(
                              b.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Icon(
                                Icons.broken_image_outlined,
                                size: 16,
                                color: t.muted,
                              ),
                            ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.title.isEmpty ? 'بنر بدون عنوان' : b.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.p(12.5, FontWeight.w600, t.ink),
                          ),
                          if (b.subtitle.isNotEmpty)
                            Text(
                              b.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: t.p(11.5, FontWeight.w400, t.muted),
                            ),
                          const SizedBox(height: 4),
                          Text(
                            'الترتيب ${dashDigits('${b.position}')}'
                            '${b.target.isEmpty ? '' : ' · بيفتح ${
                                _targetWord(b.target)
                              }'}',
                            style: t.p(11, FontWeight.w400, t.muted),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => _openForm(b),
                      child: Text(
                        'تعديل',
                        style: t.p(11.5, FontWeight.w600, t.accent),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _delete(b),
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
      ],
    );
  }

  static String _targetWord(String target) => switch (target) {
    'store_catalog' => 'المنتجات',
    'menu' => 'المنيو',
    'bookables' => 'الحجوزات',
    _ => target,
  };

  Widget _buildLegacy(Dash t) {
    return _LegacyBannerCard(
      t: t,
      api: _api!,
      appId: widget.app.id,
      banner: _legacy,
      onSaved: (saved) {
        if (!mounted) return;
        setState(() => _legacy = saved);
        storeSnack(context, 'تم حفظ البنر', ok: true);
      },
      onDeleted: () {
        if (!mounted) return;
        setState(() => _legacy = const StoreLegacyBanner.empty());
      },
    );
  }
}

/// The single banner a store app carries today: one card, one save button.
class _LegacyBannerCard extends StatefulWidget {
  const _LegacyBannerCard({
    required this.t,
    required this.api,
    required this.appId,
    required this.banner,
    required this.onSaved,
    required this.onDeleted,
  });

  final Dash t;
  final StoreAdminApi api;
  final String appId;
  final StoreLegacyBanner banner;
  final ValueChanged<StoreLegacyBanner> onSaved;
  final VoidCallback onDeleted;

  @override
  State<_LegacyBannerCard> createState() => _LegacyBannerCardState();
}

class _LegacyBannerCardState extends State<_LegacyBannerCard> {
  late final _title = TextEditingController(text: widget.banner.title);
  late final _subtitle = TextEditingController(text: widget.banner.subtitle);
  late final _cta = TextEditingController(text: widget.banner.ctaLabel);
  String? _imageUrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _imageUrl = widget.banner.imageUrl.isEmpty ? null : widget.banner.imageUrl;
  }

  @override
  void dispose() {
    for (final c in [_title, _subtitle, _cta]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final url = (_imageUrl ?? '').trim();
    if (url.isEmpty) {
      // The server hides a banner whose imageUrl is empty, so saving without an
      // image would report success while nothing shows. Say it instead.
      storeSnack(context, 'لازم ترفع صورة للبانر قبل الحفظ');
      return;
    }
    setState(() => _saving = true);
    try {
      final saved = await widget.api.saveLegacyBanner(widget.appId, {
        'imageUrl': url,
        'title': _title.text.trim(),
        'subtitle': _subtitle.text.trim(),
        'ctaLabel': _cta.text.trim(),
      });
      if (!mounted) return;
      setState(() => _saving = false);
      if (saved.isEmpty) {
        storeSnack(context, 'لم يُحفظ البنر: الصورة ناقصة');
        return;
      }
      widget.onSaved(saved);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      storeSnack(context, storeErrorMessage(e));
    }
  }

  /// Clearing the banner is the server's own delete: an empty imageUrl is what
  /// makes it answer null. Say so plainly instead of leaving the page with a
  /// save button and no way out.
  Future<void> _delete() async {
    if (_saving) return;
    final yes = await storeConfirm(
      context,
      title: 'حذف البنر؟',
      confirm: 'حذف',
    );
    if (!yes || !mounted) return;
    setState(() => _saving = true);
    try {
      await widget.api.saveLegacyBanner(widget.appId, {
        'imageUrl': '',
        'title': '',
        'subtitle': '',
        'ctaLabel': '',
      });
      if (!mounted) return;
      setState(() {
        _saving = false;
        _imageUrl = null;
      });
      _title.clear();
      _subtitle.clear();
      _cta.clear();
      storeSnack(context, 'تم حذف البنر', ok: true);
      widget.onDeleted();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      storeSnack(context, storeErrorMessage(e));
    }
  }

  bool get _hasBanner => (_imageUrl ?? '').trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: t.panel,
        border: Border.all(color: t.line),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('بنر الرئيسية', style: t.a(16)),
          const SizedBox(height: 6),
          Text(
            'هذا التطبيق على القالب القديم: بنر واحد فقط في الرئيسية.',
            style: t.p(11.5, FontWeight.w400, t.muted),
          ),
          const SizedBox(height: 16),
          StoreImageField(
            t: t,
            label: 'صورة البنر',
            url: _imageUrl,
            ratio: 16 / 9,
            onChanged: (url) => setState(() => _imageUrl = url),
            upload: (bytes, name, type) => widget.api.uploadImage(
              bytes: bytes,
              filename: name,
              contentType: type,
              appId: widget.appId,
            ),
          ),
          const SizedBox(height: 14),
          StoreField(t: t, label: 'العنوان', controller: _title),
          const SizedBox(height: 14),
          StoreField(t: t, label: 'النص', controller: _subtitle),
          const SizedBox(height: 14),
          StoreField(t: t, label: 'نص الزرار', controller: _cta),
          const SizedBox(height: 20),
          Row(
            children: [
              PuiButton(
                label: 'حفظ',
                onPressed: _saving ? null : _save,
                loading: _saving,
              ),
              if (_hasBanner) ...[
                const SizedBox(width: 12),
                TextButton(
                  onPressed: _saving ? null : _delete,
                  child: Text(
                    'حذف البانر',
                    style: t.a(13, FontWeight.w600),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _BannerForm extends StatefulWidget {
  const _BannerForm({
    required this.t,
    required this.api,
    required this.userId,
    required this.appId,
    this.banner,
  });

  final Dash t;
  final StoreAdminApi api;
  final String userId;
  final String appId;
  final StoreBanner? banner;

  @override
  State<_BannerForm> createState() => _BannerFormState();
}

class _BannerFormState extends State<_BannerForm> {
  late final _title = TextEditingController(text: widget.banner?.title ?? '');
  late final _subtitle = TextEditingController(
    text: widget.banner?.subtitle ?? '',
  );
  String? _imageUrl;
  bool _saving = false;
  String? _imageError;

  @override
  void initState() {
    super.initState();
    _imageUrl = (widget.banner?.imageUrl.isEmpty ?? true)
        ? null
        : widget.banner!.imageUrl;
  }

  @override
  void dispose() {
    for (final c in [_title, _subtitle]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_imageUrl == null) {
      setState(() => _imageError = 'البنر يحتاج صورة.');
      return;
    }
    setState(() {
      _saving = true;
      _imageError = null;
    });
    final body = <String, dynamic>{
      'imageUrl': _imageUrl,
      'title': _title.text.trim(),
      'subtitle': _subtitle.text.trim(),
    };
    try {
      final saved = widget.banner == null
          ? await widget.api.createBanner(
              widget.userId,
              widget.appId,
              body,
            )
          : await widget.api.updateBanner(
              widget.userId,
              widget.appId,
              widget.banner!.id,
              body,
            );
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } catch (e) {
      if (!mounted) return;
      final message = storeErrorMessage(e);
      setState(() {
        _saving = false;
        if (storeErrorCode(e) == 'BANNER_IMAGE_REQUIRED') {
          _imageError = message;
        }
      });
      if (storeErrorCode(e) != 'BANNER_IMAGE_REQUIRED') {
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
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.banner == null ? 'بنر جديد' : 'تعديل البنر',
                  style: t.a(18),
                ),
                const SizedBox(height: 18),
                StoreImageField(
                  t: t,
                  label: 'صورة البنر',
                  url: _imageUrl,
                  ratio: 16 / 9,
                  onChanged: (url) => setState(() {
                    _imageUrl = url;
                    if (url != null) _imageError = null;
                  }),
                  upload: (bytes, name, type) => widget.api.uploadImage(
                    bytes: bytes,
                    filename: name,
                    contentType: type,
                    appId: widget.appId,
                  ),
                ),
                if (_imageError != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _imageError!,
                    style: t.p(11, FontWeight.w400, const Color(0xFF8C1D18)),
                  ),
                ],
                const SizedBox(height: 14),
                StoreField(t: t, label: 'العنوان', controller: _title),
                const SizedBox(height: 14),
                StoreField(t: t, label: 'النص', controller: _subtitle),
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
