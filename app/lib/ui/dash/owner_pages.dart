import 'package:app_core/app_core.dart';

import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../owner_admin_api.dart';
import '../../store_admin_api.dart' show Paged;
import '../pui.dart';
import 'shell.dart';
import 'store_pages.dart';

/// The app's own data, read-only: the bookings it took, the coupons it offers
/// and the loyalty members it has. The three endpoints behind these pages are
/// scoped to the app's owner; a route that is not the owner's answers 403 and
/// the page shows the server's own words instead of an empty table.
///
/// Nothing here writes: changing a booking's status, editing a coupon or
/// adjusting points is not in the endpoints yet, so no button offers it.

/// `حجوزات التطبيق`: one row per booking, filtered by the three states the
/// endpoint accepts.
class DashOwnerBookingsPage extends StatefulWidget {
  const DashOwnerBookingsPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
    this.api,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  /// Injected by tests; the page otherwise reads the dashboard's own client.
  final OwnerAdminApi? api;

  @override
  State<DashOwnerBookingsPage> createState() => _DashOwnerBookingsPageState();
}

class _DashOwnerBookingsPageState extends State<DashOwnerBookingsPage> {
  static const _size = 20;

  BookingState? _filter;
  List<OwnerBooking> _items = const [];
  int _page = 0;
  int _total = 0;
  bool _loading = true;
  String? _error;

  /// The booking whose status is being saved right now, so its row's buttons
  /// wait instead of sending the same change twice.
  String? _busyId;

  /// Why the last status change was refused: the server's own words, kept
  /// above the table so the rows stay on screen.
  String? _actionError;

  OwnerAdminApi? get _api => widget.api ?? ownerApiOf(widget.store);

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
        _error = 'مش قادر أوصل للسيرفر. سجّل دخولك تاني.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final paged = await api.bookings(
        widget.app.id,
        state: _filter,
        page: _page,
        size: _size,
      );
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

  void _pick(BookingState? state) {
    if (_filter == state) return;
    setState(() {
      _filter = state;
      _page = 0;
    });
    _load();
  }

  /// Saves one status change and reloads the list, so the row shows what the
  /// server now holds. A final booking is never offered an action, and a
  /// refusal (409 INVALID_TRANSITION) is shown in the server's own words.
  Future<void> _setStatus(OwnerBooking booking, BookingState status) async {
    final api = _api;
    if (api == null || _busyId != null) return;
    setState(() {
      _busyId = booking.id;
      _actionError = null;
    });
    try {
      await api.setBookingStatus(widget.app.id, booking.id, status);
      if (!mounted) return;
      setState(() => _busyId = null);
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busyId = null;
        _actionError = friendlyApiMessage(e);
      });
    }
  }

  Future<void> _open(OwnerBooking booking) async {
    final api = _api;
    if (api == null) return;
    await showDialog<void>(
      context: context,
      builder: (_) => _BookingDialog(t: widget.t, api: api, appId: widget.app.id, booking: booking),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _FilterChip(
              t: t,
              label: 'الكل',
              on: _filter == null,
              onTap: () => _pick(null),
            ),
            for (final s in [
              BookingState.confirmed,
              BookingState.canceled,
              BookingState.completed,
              BookingState.noShow,
            ])
              _FilterChip(
                t: t,
                label: s.label,
                on: _filter == s,
                onTap: () => _pick(s),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (_actionError != null) ...[
          _Notice(t: t, text: _actionError!, onRetry: _load),
          const SizedBox(height: 12),
        ],
        if (_loading)
          _Loading(t: t)
        else if (_error != null)
          _Notice(t: t, text: _error!, onRetry: _load)
        else if (_items.isEmpty)
          _Empty(
            t: t,
            text: _filter == null
                ? 'مفيش حجوزات على التطبيق ده لحد دلوقتي.'
                : 'مفيش حجوزات بحالة «${_filter!.label}».',
          )
        else ...[
          OwnerTable(
            t: t,
            headers: const [
              (2, 'رقم الحجز'),
              (3, 'العميل'),
              (3, 'الخدمة'),
              (4, 'الموعد'),
              (2, 'المتبقي'),
              (2, 'الحالة'),
              (4, 'تغيير الحالة'),
            ],
            rows: [
              for (final b in _items)
                OwnerRow(
                  t: t,
                  cells: [
                    ownerCell(t, _orDash(b.id), flex: 2, strong: true),
                    ownerCustomerCell(
                      t,
                      name: b.customerName,
                      phone: b.customerPhone,
                      flex: 3,
                    ),
                    ownerCell(t, _orDash(b.serviceName), flex: 3),
                    ownerCell(t, b.when, flex: 4),
                    ownerCell(t, '${dashDigits('${b.remainingEgp}')} ج', flex: 2),
                    (2, _StateChip(t: t, state: b.state)),
                    (
                      4,
                      _BookingStatusActions(
                        t: t,
                        state: b.state,
                        busy: _busyId == b.id,
                        onPick: (s) => _setStatus(b, s),
                      ),
                    ),
                  ],
                  onTap: () => _open(b),
                ),
            ],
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

/// `الكوبونات`: every coupon the app offers, how many times it was used, and
/// the owner's own create / edit / delete. The code is the coupon's identity,
/// so it is written once and never changed; everything else can be edited.
class DashOwnerCouponsPage extends StatefulWidget {
  const DashOwnerCouponsPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
    this.api,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;
  final OwnerAdminApi? api;

  @override
  State<DashOwnerCouponsPage> createState() => _DashOwnerCouponsPageState();
}

class _DashOwnerCouponsPageState extends State<DashOwnerCouponsPage> {
  final _code = TextEditingController();
  final _title = TextEditingController();
  final _terms = TextEditingController();
  final _until = TextEditingController();
  final _percent = TextEditingController();
  final _cap = TextEditingController();

  List<OwnerCoupon> _items = const [];
  bool _loading = true;
  bool _saving = false;
  String? _error;

  /// The coupon whose row is mid-delete; its row takes no second press.
  String? _removing;

  OwnerAdminApi? get _api => widget.api ?? ownerApiOf(widget.store);

  /// Which app reads the coupon. The server answers `food` when the field is
  /// left out, and a store app then never shows the coupon at all, so the
  /// owner's template decides it here.
  String get _kind =>
      widget.app.components.contains('store_catalog') ? 'store' : 'food';

  @override
  void initState() {
    super.initState();
    for (final c in [_code, _title, _terms, _until, _percent, _cap]) {
      c.addListener(() => setState(() {}));
    }
    _load();
  }

  @override
  void dispose() {
    for (final c in [_code, _title, _terms, _until, _percent, _cap]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final api = _api;
    if (api == null) {
      setState(() {
        _loading = false;
        _error = 'مش قادر أوصل للسيرفر. سجّل دخولك تاني.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await api.coupons(widget.app.id);
      if (!mounted) return;
      setState(() {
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

  /// A code the server will take: 2 to 24 letters, digits, `-` or `_`.
  bool get _codeLooksRight =>
      RegExp(r'^[A-Za-z0-9_-]{2,24}$').hasMatch(_code.text.trim());

  num? _number(TextEditingController c) {
    final raw = c.text.trim();
    if (raw.isEmpty) return null;
    final value = num.tryParse(raw);
    if (value == null || value < 0) return null;
    return value;
  }

  /// `YYYY-MM-DD`, the shape the server stores, or null when the box is empty.
  String? get _untilValue {
    final raw = _until.text.trim();
    if (raw.isEmpty) return null;
    final ok = RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(raw) &&
        DateTime.tryParse(raw) != null;
    return ok ? raw : null;
  }

  bool get _untilBroken =>
      _until.text.trim().isNotEmpty && _untilValue == null;

  bool get _percentBroken =>
      _percent.text.trim().isNotEmpty && _number(_percent) == null;

  bool get _capBroken => _cap.text.trim().isNotEmpty && _number(_cap) == null;

  bool get _canAdd =>
      !_saving &&
      _codeLooksRight &&
      _title.text.trim().isNotEmpty &&
      !_untilBroken &&
      !_percentBroken &&
      !_capBroken;

  Future<void> _add() async {
    final api = _api;
    if (api == null || !_canAdd) return;
    final code = _code.text.trim();
    setState(() => _saving = true);
    try {
      await api.createCoupon(
        widget.app.id,
        code: code,
        title: _title.text.trim(),
        kind: _kind,
        terms: _terms.text.trim().isEmpty ? null : _terms.text.trim(),
        validUntil: _untilValue,
        percentOff: _number(_percent),
        maxDiscount: _number(_cap),
      );
      if (!mounted) return;
      for (final c in [_code, _title, _terms, _until, _percent, _cap]) {
        c.clear();
      }
      setState(() => _saving = false);
      storeSnack(context, 'الكوبون «$code» اتضاف.', ok: true);
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      storeSnack(context, storeErrorMessage(e));
    }
  }

  Future<void> _edit(OwnerCoupon coupon) async {
    final api = _api;
    if (api == null || _saving) return;
    final answer = await showDialog<_CouponDraft>(
      context: context,
      builder: (_) => _CouponEditDialog(t: widget.t, coupon: coupon),
    );
    if (answer == null || !mounted) return;
    setState(() => _saving = true);
    try {
      await api.updateCoupon(
        widget.app.id,
        coupon.code,
        title: answer.title == coupon.title ? null : answer.title,
        kind: _kind,
        terms: answer.terms == coupon.terms ? null : answer.terms,
        validUntil:
            answer.validUntil == coupon.validUntil ? null : answer.validUntil,
        percentOff: answer.percentOff == coupon.percentOff
            ? null
            : answer.percentOff,
        maxDiscount: answer.maxDiscount == coupon.maxDiscount
            ? null
            : answer.maxDiscount,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      storeSnack(context, 'الكوبون «${coupon.code}» اتعدّل.', ok: true);
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      storeSnack(context, storeErrorMessage(e));
    }
  }

  Future<void> _remove(OwnerCoupon coupon) async {
    final api = _api;
    if (api == null || _removing != null) return;
    final go = await storeConfirm(
      context,
      title: 'حذف كوبون «${coupon.code}»؟ العميل اللي معاه الكود مش هيقدر '
          'يستخدمه بعد كده، والاستخدامات اللي فاتت بتفضل في السجل.',
      confirm: 'احذف الكوبون',
    );
    if (go != true || !mounted) return;
    setState(() => _removing = coupon.code);
    try {
      await api.deleteCoupon(widget.app.id, coupon.code);
      if (!mounted) return;
      setState(() => _removing = null);
      // The server is the only thing that knows: a 204 that left the coupon
      // behind must not read as «اتشال».
      final left = await api.coupons(widget.app.id);
      if (!mounted) return;
      final still = left.any((c) => c.code == coupon.code);
      storeSnack(
        context,
        still
            ? 'الكوبون «${coupon.code}» لسه موجود، متحذفش.'
            : 'الكوبون «${coupon.code}» اتشال.',
        ok: !still,
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _removing = null);
      storeSnack(context, storeErrorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    if (_loading) return _Loading(t: t);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          _Notice(t: t, text: _error!, onRetry: _load),
          const SizedBox(height: 16),
        ],
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: t.panel,
            border: Border.all(color: t.line),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('كوبون جديد', style: t.a(15)),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    flex: 2,
                    child: _CouponField(
                      t: t,
                      label: 'الكود',
                      controller: _code,
                      hint: 'SAVE20',
                      keyName: 'coupon.code',
                      enabled: !_saving,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: _CouponField(
                      t: t,
                      label: 'العنوان',
                      controller: _title,
                      hint: 'خصم ٢٠٪ على الأوردر',
                      keyName: 'coupon.title',
                      enabled: !_saving,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _CouponField(
                t: t,
                label: 'الشروط (اختياري)',
                controller: _terms,
                hint: 'حد أدنى ٢٠٠ ${AppMoney.currency.symbol}',
                keyName: 'coupon.terms',
                enabled: !_saving,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    flex: 2,
                    child: _CouponField(
                      t: t,
                      label: 'نسبة الخصم ٪ (اختياري)',
                      controller: _percent,
                      hint: '20',
                      keyName: 'coupon.percent',
                      numeric: true,
                      enabled: !_saving,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: _CouponField(
                      t: t,
                      label: 'أقصى خصم ${AppMoney.currency.symbol} (اختياري)',
                      controller: _cap,
                      hint: '100',
                      keyName: 'coupon.maxDiscount',
                      numeric: true,
                      enabled: !_saving,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: _CouponField(
                      t: t,
                      label: 'صالح حتى (اختياري)',
                      controller: _until,
                      hint: '2027-01-31',
                      keyName: 'coupon.validUntil',
                      enabled: !_saving,
                    ),
                  ),
                ],
              ),
              if (_code.text.trim().isNotEmpty && !_codeLooksRight) ...[
                const SizedBox(height: 8),
                Text(
                  'الكود من ٢ لـ٢٤ حرف أو رقم أو - أو _.',
                  style: t.p(11, FontWeight.w400, const Color(0xFF8C1D18)),
                ),
              ],
              if (_untilBroken || _percentBroken || _capBroken) ...[
                const SizedBox(height: 8),
                Text(
                  'التاريخ لازم يكون بالشكل 2027-01-31، والأرقام لازم تكون '
                  'صفر أو أكبر.',
                  style: t.p(11, FontWeight.w400, const Color(0xFF8C1D18)),
                ),
              ],
              const SizedBox(height: 14),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: PuiButton(
                  key: const Key('coupon.create'),
                  label: 'أضف الكوبون',
                  onPressed: _canAdd ? _add : null,
                  loading: _saving,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_items.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              'مفيش كوبونات على التطبيق ده لحد دلوقتي.',
              style: t.p(12.5, FontWeight.w600, t.ink),
            ),
          )
        else
          OwnerTable(
            t: t,
            headers: const [
              (2, 'الكود'),
              (3, 'العرض'),
              (3, 'الصلاحية'),
              (2, 'الاستخدامات'),
              (2, 'إجراء'),
            ],
            rows: [
              for (final c in _items)
                OwnerRow(
                  t: t,
                  cells: [
                    ownerCell(t, c.code, flex: 2, strong: true, ltr: true),
                    ownerCell(t, _orDash(c.title), flex: 3),
                    ownerCell(t, _orDash(c.validityLabel), flex: 3),
                    ownerCell(t, dashDigits('${c.uses}'), flex: 2),
                    (
                      3,
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _CouponAction(
                            keyName: 'coupon.edit.${c.code}',
                            tooltip: 'تعديل',
                            icon: Icons.edit_outlined,
                            color: t.ink,
                            onPressed: _saving ? null : () => _edit(c),
                          ),
                          if (_removing == c.code)
                            const Padding(
                              padding: EdgeInsets.all(8),
                              child: SizedBox(
                                width: 14,
                                height: 14,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          else
                            _CouponAction(
                              keyName: 'coupon.delete.${c.code}',
                              tooltip: 'حذف',
                              icon: Icons.delete_outline_rounded,
                              color: const Color(0xFF8C1D18),
                              onPressed: _removing == null
                                  ? () => _remove(c)
                                  : null,
                            ),
                          _CouponAction(
                            keyName: 'coupon.uses.${c.code}',
                            tooltip: 'الاستخدامات',
                            icon: Icons.receipt_long_rounded,
                            color: t.muted,
                            onPressed: () => showDialog<void>(
                              context: context,
                              builder: (_) => _CouponUsesDialog(
                                t: t,
                                api: _api!,
                                appId: widget.app.id,
                                coupon: c,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

/// One compact row action: an icon a narrow table cell can still hold.
class _CouponAction extends StatelessWidget {
  const _CouponAction({
    required this.keyName,
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String keyName;
  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: Key(keyName),
      tooltip: tooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.all(6),
      constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
      icon: Icon(icon, size: 18, color: color),
    );
  }
}

/// What the edit dialog hands back: the fields the owner left there.
class _CouponDraft {
  const _CouponDraft({
    required this.title,
    required this.terms,
    required this.validUntil,
    required this.percentOff,
    required this.maxDiscount,
  });

  final String title;
  final String terms;
  final String validUntil;
  final num? percentOff;
  final num? maxDiscount;
}

/// تعديل كوبون: everything but the code, which is the coupon's identity.
class _CouponEditDialog extends StatefulWidget {
  const _CouponEditDialog({required this.t, required this.coupon});

  final Dash t;
  final OwnerCoupon coupon;

  @override
  State<_CouponEditDialog> createState() => _CouponEditDialogState();
}

class _CouponEditDialogState extends State<_CouponEditDialog> {
  late final _title = TextEditingController(text: widget.coupon.title);
  late final _terms = TextEditingController(text: widget.coupon.terms);
  late final _until = TextEditingController(text: widget.coupon.validUntil);
  late final _percent = TextEditingController(
    text: widget.coupon.percentOff == 0 ? '' : '${widget.coupon.percentOff}',
  );
  late final _cap = TextEditingController(
    text: widget.coupon.maxDiscount == 0 ? '' : '${widget.coupon.maxDiscount}',
  );

  @override
  void initState() {
    super.initState();
    for (final c in [_title, _terms, _until, _percent, _cap]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_title, _terms, _until, _percent, _cap]) {
      c.dispose();
    }
    super.dispose();
  }

  num? _number(TextEditingController c) {
    final raw = c.text.trim();
    if (raw.isEmpty) return null;
    final value = num.tryParse(raw);
    if (value == null || value < 0) return null;
    return value;
  }

  bool get _untilBroken {
    final raw = _until.text.trim();
    if (raw.isEmpty) return false;
    return !(RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(raw) &&
        DateTime.tryParse(raw) != null);
  }

  bool get _numbersBroken =>
      (_percent.text.trim().isNotEmpty && _number(_percent) == null) ||
      (_cap.text.trim().isNotEmpty && _number(_cap) == null);

  bool get _canSave =>
      _title.text.trim().isNotEmpty && !_untilBroken && !_numbersBroken;

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return AlertDialog(
      backgroundColor: t.panel,
      title: Text('تعديل كوبون ${widget.coupon.code}', style: t.a(14)),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CouponField(
              t: t,
              label: 'العنوان',
              controller: _title,
              hint: 'خصم ٢٠٪ على الأوردر',
              keyName: 'coupon.edit.title',
            ),
            const SizedBox(height: 10),
            _CouponField(
              t: t,
              label: 'الشروط',
              controller: _terms,
              hint: 'حد أدنى ٢٠٠ ${AppMoney.currency.symbol}',
              keyName: 'coupon.edit.terms',
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _CouponField(
                    t: t,
                    label: 'نسبة الخصم ٪',
                    controller: _percent,
                    hint: '20',
                    keyName: 'coupon.edit.percent',
                    numeric: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _CouponField(
                    t: t,
                    label: 'أقصى خصم ${AppMoney.currency.symbol}',
                    controller: _cap,
                    hint: '100',
                    keyName: 'coupon.edit.maxDiscount',
                    numeric: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _CouponField(
              t: t,
              label: 'صالح حتى',
              controller: _until,
              hint: '2027-01-31',
              keyName: 'coupon.edit.validUntil',
            ),
            if (_untilBroken || _numbersBroken) ...[
              const SizedBox(height: 8),
              Text(
                'التاريخ لازم يكون بالشكل 2027-01-31، والأرقام لازم تكون '
                'صفر أو أكبر.',
                style: t.p(11, FontWeight.w400, const Color(0xFF8C1D18)),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('إلغاء', style: t.p(12)),
        ),
        TextButton(
          key: const Key('coupon.edit.save'),
          onPressed: _canSave
              ? () => Navigator.of(context).pop(
                    _CouponDraft(
                      title: _title.text.trim(),
                      terms: _terms.text.trim(),
                      validUntil: _until.text.trim(),
                      percentOff: _number(_percent) ?? 0,
                      maxDiscount: _number(_cap) ?? 0,
                    ),
                  )
              : null,
          child: Text('احفظ', style: t.p(12, FontWeight.w700)),
        ),
      ],
    );
  }
}

/// One labelled box, in the dashboard's own field language.
class _CouponField extends StatelessWidget {
  const _CouponField({
    required this.t,
    required this.label,
    required this.controller,
    required this.keyName,
    this.hint,
    this.numeric = false,
    this.enabled = true,
  });

  final Dash t;
  final String label;
  final TextEditingController controller;
  final String keyName;
  final String? hint;
  final bool numeric;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: t.p(11.5, FontWeight.w600, t.muted)),
        const SizedBox(height: 6),
        TextField(
          key: Key(keyName),
          controller: controller,
          enabled: enabled,
          keyboardType: numeric ? TextInputType.number : TextInputType.text,
          style: t.p(13, FontWeight.w600, t.ink),
          decoration: InputDecoration(
            hintText: hint,
            isDense: true,
            filled: true,
            fillColor: t.bg,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(2),
              borderSide: BorderSide(color: t.line),
            ),
          ),
        ),
      ],
    );
  }
}

/// `الولاء`: the members of the app's loyalty programme, highest balance first.
class DashOwnerLoyaltyPage extends StatefulWidget {
  const DashOwnerLoyaltyPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
    this.api,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;
  final OwnerAdminApi? api;

  @override
  State<DashOwnerLoyaltyPage> createState() => _DashOwnerLoyaltyPageState();
}

class _DashOwnerLoyaltyPageState extends State<DashOwnerLoyaltyPage> {
  static const _size = 20;

  List<LoyaltyMember> _items = const [];
  int _page = 0;
  int _total = 0;
  bool _loading = true;
  String? _error;

  OwnerAdminApi? get _api => widget.api ?? ownerApiOf(widget.store);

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
        _error = 'مش قادر أوصل للسيرفر. سجّل دخولك تاني.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final Paged<LoyaltyMember> paged = await api.members(
        widget.app.id,
        page: _page,
        size: _size,
      );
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

  Future<void> _open(LoyaltyMember m) async {
    final api = _api;
    if (api == null) return;
    await showDialog<void>(
      context: context,
      builder: (_) => _MemberDialog(
        t: widget.t,
        api: api,
        appId: widget.app.id,
        member: m,
      ),
    );
    // The sheet may have moved points; the list shows the balance as it is now.
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    if (_loading) return _Loading(t: t);
    if (_error != null) return _Notice(t: t, text: _error!, onRetry: _load);
    if (_items.isEmpty) {
      return _Empty(t: t, text: 'مفيش أعضاء في برنامج الولاء لحد دلوقتي.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OwnerTable(
          t: t,
          headers: const [
            (4, 'العميل'),
            (2, 'الرصيد'),
            (2, 'الإجمالي'),
          ],
          rows: [
            for (final m in _items)
              OwnerRow(
                t: t,
                cells: [
                  ownerCell(t, _orDash(m.name), flex: 4, strong: true),
                  ownerCell(t, dashDigits('${m.points}'), flex: 2),
                  ownerCell(t, dashDigits('${m.lifetimePoints}'), flex: 2),
                ],
                onTap: () => _open(m),
              ),
          ],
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
    );
  }
}

// ------------------------------------------------------------------ widgets

/// One table cell: the column's flex and the text in it.
(int, Widget) ownerCell(
  Dash t,
  String text, {
  int flex = 1,
  bool strong = false,
  bool ltr = false,
}) {
  final style = strong
      ? t.p(12.5, FontWeight.w600, t.ink)
      : t.p(12, FontWeight.w400, t.muted);
  final label = Text(
    text,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    style: style,
  );
  // A code is a value, not Arabic prose: an isolate keeps its letters and
  // digits in order inside a right-to-left row.
  return (
    flex,
    ltr ? Directionality(textDirection: TextDirection.ltr, child: label) : label,
  );
}

/// The customer's name over their phone. A name or phone the server did not
/// send reads as a dash, never as the account id.
(int, Widget) ownerCustomerCell(
  Dash t, {
  required String name,
  required String phone,
  int flex = 1,
}) {
  final n = name.trim();
  final p = phone.trim();
  if (n.isEmpty && p.isEmpty) return ownerCell(t, '—', flex: flex);
  return (
    flex,
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          n.isEmpty ? '—' : n,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: t.p(12.5, FontWeight.w600, t.ink),
        ),
        const SizedBox(height: 2),
        Text(
          p.isEmpty ? '—' : p,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          // A phone is a value, not Arabic prose: keep its digits in order.
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.right,
          style: t.p(11, FontWeight.w400, t.muted),
        ),
      ],
    ),
  );
}

String _orDash(String s) => s.isEmpty ? '—' : s;

/// The day part of an ISO instant, or the label the server sent as it is.
String _day(String raw) {
  final s = raw.trim();
  if (s.length >= 10 &&
      RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(s)) {
    return s.substring(0, 10);
  }
  return _orDash(s);
}

/// One header row and its rows, inside the panel every admin table sits in.
class OwnerTable extends StatelessWidget {
  const OwnerTable({
    super.key,
    required this.t,
    required this.headers,
    required this.rows,
  });

  final Dash t;

  /// `(flex, label)` per column, in reading order (right to left).
  final List<(int, String)> headers;
  final List<OwnerRow> rows;

  @override
  Widget build(BuildContext context) => Container(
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
              for (final (flex, label) in headers)
                Expanded(
                  flex: flex,
                  child: Text(
                    label,
                    style: t.p(11.5, FontWeight.w600, t.muted),
                  ),
                ),
            ],
          ),
        ),
        for (final r in rows) r,
      ],
    ),
  );
}

class OwnerRow extends StatelessWidget {
  const OwnerRow({
    super.key,
    required this.t,
    required this.cells,
    this.onTap,
  });

  final Dash t;

  /// `(flex, cell)` per column, in the same order and flex as the header.
  final List<(int, Widget)> cells;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.line)),
      ),
      child: Row(
        children: [
          for (final (flex, cell) in cells) Expanded(flex: flex, child: cell),
        ],
      ),
    ),
  );
}

/// The state word, in a tone that matches it.
class _StateChip extends StatelessWidget {
  const _StateChip({required this.t, required this.state});

  final Dash t;
  final BookingState state;

  @override
  Widget build(BuildContext context) {
    final tone = switch (state) {
      BookingState.confirmed => t.accent,
      BookingState.completed => const Color(0xFF1F6F4A),
      BookingState.canceled => const Color(0xFF8C1D18),
      BookingState.noShow => const Color(0xFF8A5A00),
      BookingState.unknown => t.muted,
    };
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: tone.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Text(state.label, style: t.p(11, FontWeight.w600, tone)),
      ),
    );
  }
}

/// The status buttons of one booking row. A final booking has no action, so
/// its cell says so instead of offering a button the server would refuse.
class _BookingStatusActions extends StatelessWidget {
  const _BookingStatusActions({
    required this.t,
    required this.state,
    required this.busy,
    required this.onPick,
  });

  final Dash t;
  final BookingState state;
  final bool busy;
  final ValueChanged<BookingState> onPick;

  @override
  Widget build(BuildContext context) {
    final actions = state.actions;
    if (actions.isEmpty) {
      return Text('حالة نهائية', style: t.p(11.5, FontWeight.w500, t.muted));
    }
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final a in actions)
          InkWell(
            onTap: busy ? null : () => onPick(a),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                border: Border.all(color: busy ? t.line : t.ink),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Text(
                a.actionLabel,
                style: t.p(
                  11.5,
                  FontWeight.w600,
                  busy ? t.muted : t.ink,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.t,
    required this.label,
    required this.on,
    required this.onTap,
  });

  final Dash t;
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: on ? t.field : null,
        border: Border.all(color: on ? t.ink : t.line),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        label,
        style: t.p(
          12,
          on ? FontWeight.w600 : FontWeight.w400,
          on ? t.ink : t.muted,
        ),
      ),
    ),
  );
}

class _Loading extends StatelessWidget {
  const _Loading({required this.t});

  final Dash t;

  @override
  Widget build(BuildContext context) => Padding(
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

/// A failure with the server's own words and one way to try again.
class _Notice extends StatelessWidget {
  const _Notice({required this.t, required this.text, required this.onRetry});

  final Dash t;
  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: t.panel,
      border: Border.all(color: t.line),
      borderRadius: BorderRadius.circular(2),
    ),
    child: Row(
      children: [
        Expanded(child: Text(text, style: t.p(12.5, FontWeight.w400, t.ink))),
        const SizedBox(width: 12),
        PuiButton(label: 'حاول تاني', onPressed: onRetry, ghost: true),
      ],
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.t, required this.text});

  final Dash t;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: t.panel,
      border: Border.all(color: t.line),
      borderRadius: BorderRadius.circular(2),
    ),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: t.p(12.5, FontWeight.w400, t.muted),
    ),
  );
}

/// One booking in full: the row's facts plus what the customer paid and what
/// is left, read again from the booking's own route.
class _BookingDialog extends StatefulWidget {
  const _BookingDialog({
    required this.t,
    required this.api,
    required this.appId,
    required this.booking,
  });

  final Dash t;
  final OwnerAdminApi api;
  final String appId;
  final OwnerBooking booking;

  @override
  State<_BookingDialog> createState() => _BookingDialogState();
}

class _BookingDialogState extends State<_BookingDialog> {
  OwnerBooking? _full;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.booking.id.isEmpty) {
      setState(() => _loading = false);
      return;
    }
    try {
      final full = await widget.api.booking(widget.appId, widget.booking.id);
      if (!mounted) return;
      setState(() {
        _full = full;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = storeErrorMessage(e);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final b = _full ?? widget.booking;
    return _Sheet(
      t: t,
      title: 'حجز ${_orDash(b.id)}',
      loading: _loading,
      error: _error,
      rows: [
        ('الحالة', b.state.label),
        ('العميل', _orDash(b.customerName)),
        if (b.customerPhone.isNotEmpty) ('التليفون', b.customerPhone),
        ('الخدمة', _orDash(b.serviceName)),
        ('الأخصائي', _orDash(b.specialistName)),
        ('الفرع', _orDash(b.venueName)),
        ('الموعد', b.when),
        ('المدة', b.durationMin == 0 ? '—' : '${dashDigits('${b.durationMin}')} دقيقة'),
        ('السعر', '${dashDigits('${b.priceEgp}')} ج'),
        ('اتدفع', '${dashDigits('${b.payNowEgp}')} ج'),
        ('المتبقي', '${dashDigits('${b.remainingEgp}')} ج'),
        ('اتعمل', _day(b.createdAt)),
      ],
    );
  }
}

/// One member in full: the balance, the lifetime total and the tier.
class _MemberDialog extends StatefulWidget {
  const _MemberDialog({
    required this.t,
    required this.api,
    required this.appId,
    required this.member,
  });

  final Dash t;
  final OwnerAdminApi api;
  final String appId;
  final LoyaltyMember member;

  @override
  State<_MemberDialog> createState() => _MemberDialogState();
}

class _MemberDialogState extends State<_MemberDialog> {
  LoyaltyMember? _full;
  String? _error;
  String? _notice;
  bool _busy = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.member.customerId.isEmpty) {
      setState(() => _loading = false);
      return;
    }
    try {
      final full = await widget.api.member(widget.appId, widget.member.customerId);
      if (!mounted) return;
      setState(() {
        _full = full;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = storeErrorMessage(e);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = _full ?? widget.member;
    return _Sheet(
      t: widget.t,
      title: 'عضو ${_orDash(m.name)}',
      loading: _loading,
      error: _error,
      rows: [
        ('العميل', _orDash(m.name)),
        if (m.email.isNotEmpty && m.email != m.name) ('الإيميل', m.email),
        ('المعرّف', _orDash(m.customerId)),
        ('الرصيد', dashDigits('${m.points}')),
        ('الإجمالي', dashDigits('${m.lifetimePoints}')),
      ],
      footer: _PointsEditor(
        t: widget.t,
        member: m,
        onSave: _movePoints,
        notice: _notice,
        busy: _busy,
      ),
    );
  }

  /// Adds ([sign] positive) or deducts points, then shows the balance the
  /// server answered with — never one worked out here.
  Future<void> _movePoints(int delta, String note) async {
    if (_busy || delta == 0) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      final saved = await widget.api.addMemberPoints(
        widget.appId,
        widget.member.customerId,
        delta: delta,
        note: note,
      );
      if (!mounted) return;
      setState(() {
        _full = saved;
        _notice = delta > 0
            ? 'تمت الإضافة. الرصيد بقى ${dashDigits('${saved.points}')}.'
            : 'تم الخصم. الرصيد بقى ${dashDigits('${saved.points}')}.';
        _busy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _notice = storeErrorMessage(e);
        _busy = false;
      });
    }
  }
}

/// The uses behind one coupon code.
class _CouponUsesDialog extends StatefulWidget {
  const _CouponUsesDialog({
    required this.t,
    required this.api,
    required this.appId,
    required this.coupon,
  });

  final Dash t;
  final OwnerAdminApi api;
  final String appId;
  final OwnerCoupon coupon;

  @override
  State<_CouponUsesDialog> createState() => _CouponUsesDialogState();
}

class _CouponUsesDialogState extends State<_CouponUsesDialog> {
  List<CouponUse> _uses = const [];
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final uses = await widget.api.couponUses(
        widget.appId,
        widget.coupon.code,
      );
      if (!mounted) return;
      setState(() {
        _uses = uses;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = storeErrorMessage(e);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: t.panel,
        title: Row(
          children: [
            Expanded(
              child: Text(widget.coupon.code, style: t.a(16)),
            ),
            IconButton(
              key: const Key('owner.dialog.close'),
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(Icons.close, size: 18, color: t.muted),
            ),
          ],
        ),
        content: SizedBox(
          width: 420,
          child: _loading
              ? _Loading(t: t)
              : _error != null
              ? Text(_error!, style: t.p(12.5, FontWeight.w400, t.ink))
              : _uses.isEmpty
              ? Text(
                  'الكود ده ما اتستعملش لسه.',
                  style: t.p(12.5, FontWeight.w400, t.muted),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final u in _uses)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _orDash(u.customerId),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.p(12.5, FontWeight.w400, t.ink),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _day(u.usedAt),
                              style: t.p(11.5, FontWeight.w400, t.muted),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// A titled sheet of label/value rows, the shape every detail opens in.
class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.t,
    required this.title,
    required this.rows,
    required this.loading,
    this.error,
    this.footer,
  });

  final Dash t;
  final String title;
  final List<(String, String)> rows;
  final bool loading;
  final String? error;

  /// What the sheet can do about the member, under the facts.
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: AlertDialog(
      backgroundColor: t.panel,
      title: Row(
        children: [
          Expanded(child: Text(title, style: t.a(16))),
          if (loading)
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: t.accent),
            ),
          IconButton(
            key: const Key('owner.dialog.close'),
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.close, size: 18, color: t.muted),
          ),
        ],
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    error!,
                    style: t.p(12, FontWeight.w400, const Color(0xFF8C1D18)),
                  ),
                ),
              for (final (label, value) in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 110,
                        child: Text(
                          label,
                          style: t.p(11.5, FontWeight.w400, t.muted),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          value,
                          style: t.p(12.5, FontWeight.w400, t.ink),
                        ),
                      ),
                    ],
                  ),
                ),
              if (footer != null) ...[
                const SizedBox(height: 12),
                footer!,
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// إضافة أو خصم نقاط لعضو: the owner's half of the loyalty programme. The
/// amount and the note go to the server, and the sheet shows what came back.
class _PointsEditor extends StatefulWidget {
  const _PointsEditor({
    required this.t,
    required this.member,
    required this.onSave,
    required this.busy,
    this.notice,
  });

  final Dash t;
  final LoyaltyMember member;
  final void Function(int delta, String note) onSave;
  final bool busy;
  final String? notice;

  @override
  State<_PointsEditor> createState() => _PointsEditorState();
}

class _PointsEditorState extends State<_PointsEditor> {
  final _amount = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _submit(int sign) {
    final value = int.tryParse(_amount.text.trim());
    if (value == null || value == 0) return;
    widget.onSave(sign * value.abs(), _note.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    Widget button(String label, int sign, Key key) => TextButton(
      key: key,
      onPressed: widget.busy ? null : () => _submit(sign),
      child: Text(label, style: t.p(12, FontWeight.w700)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(height: 1, color: t.line),
        const SizedBox(height: 10),
        Text('تعديل النقاط', style: t.p(12.5, FontWeight.w700, t.ink)),
        const SizedBox(height: 8),
        TextField(
          key: const Key('owner.loyalty.amount'),
          controller: _amount,
          keyboardType: TextInputType.number,
          style: t.p(13),
          decoration: InputDecoration(
            labelText: 'عدد النقاط',
            labelStyle: t.p(11.5, FontWeight.w400, t.muted),
            isDense: true,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('owner.loyalty.note'),
          controller: _note,
          style: t.p(13),
          maxLength: 80,
          // Flutter's own counter reads "80 characters remaining" in English;
          // the rest of the sheet is Arabic, so the count is ours.
          buildCounter:
              (
                context, {
                required int currentLength,
                required bool isFocused,
                required int? maxLength,
              }) => Text(
                'باقي ${dashDigits('${(maxLength ?? 80) - currentLength}')} حرف',
                style: t.p(11, FontWeight.w400, t.muted),
              ),
          decoration: InputDecoration(
            labelText: 'ملاحظة (اختياري)',
            labelStyle: t.p(11.5, FontWeight.w400, t.muted),
            isDense: true,
          ),
        ),
        Row(
          children: [
            button('إضافة', 1, const Key('owner.loyalty.add')),
            const SizedBox(width: 8),
            button('خصم', -1, const Key('owner.loyalty.deduct')),
          ],
        ),
        if (widget.notice != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              widget.notice!,
              key: const Key('owner.loyalty.notice'),
              style: t.p(11.5, FontWeight.w500, t.ink),
            ),
          ),
      ],
    );
  }
}
