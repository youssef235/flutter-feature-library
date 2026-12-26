import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../owner_admin_api.dart';
import 'owner_pages.dart';
import 'shell.dart';
import 'store_pages.dart'
    show
        StoreMessage,
        appHasBookings,
        appHasCustomers,
        appHasOrders,
        appHasReviews;

/// المتابعة: the numbers the owner asks for first, then the newest thing the
/// app took. Which numbers exist is decided by the app's own feature list: an
/// app that takes no bookings has no booking number, and the page never asks
/// the server for a list it cannot use.
class DashOverviewPage extends StatefulWidget {
  const DashOverviewPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
    this.api,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  /// A test's fake; a real build reads the app's own connection.
  final OwnerAdminApi? api;

  @override
  State<DashOverviewPage> createState() => _DashOverviewPageState();
}

class _DashOverviewPageState extends State<DashOverviewPage> {
  OwnerSummary? _summary;
  List<OwnerOrder> _latestOrders = const [];
  List<OwnerBooking> _latestBookings = const [];
  bool _loading = true;
  String? _error;

  OwnerAdminApi? get _api => widget.api ?? ownerApiOf(widget.store);

  /// The four numbers belong to four different features. The app's own list
  /// decides which ones exist, so the page can never show a count for a
  /// surface the app does not have.
  bool get _hasCustomers => appHasCustomers(widget.app);
  bool get _hasOrders => appHasOrders(widget.app);
  bool get _hasBookings => appHasBookings(widget.app);
  bool get _hasReviews => appHasReviews(widget.app);
  bool get _hasNumbers =>
      _hasCustomers || _hasOrders || _hasBookings || _hasReviews;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!_hasNumbers) {
      // Nothing on this page is the app's, so nothing is read.
      setState(() {
        _loading = false;
        _error = null;
      });
      return;
    }
    final api = _api;
    if (api == null) {
      setState(() {
        _loading = false;
        _error = 'لا يوجد اتصال بالسيرفر من هذه الشاشة.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final summary = await api.summary(widget.app.id);
      final orders = _hasOrders
          ? (await api.orders(widget.app.id, size: 5)).items
          : const <OwnerOrder>[];
      final bookings = !_hasOrders && _hasBookings
          ? (await api.bookings(widget.app.id, size: 5)).items
          : const <OwnerBooking>[];
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _latestOrders = orders;
        _latestBookings = bookings;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = friendlyApiMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    if (!_hasNumbers) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('المتابعة', style: t.a(19, FontWeight.w700)),
          const SizedBox(height: 16),
          StoreMessage(
            t: t,
            text: 'لا توجد أرقام للعرض بعد: هذا التطبيق ليس فيه مبيعات ولا حجوزات '
                'ولا حسابات عملاء.',
          ),
        ],
      );
    }
    if (_loading) return const Center(child: CircularProgressIndicator());
    final error = _error;
    if (error != null) {
      return StoreMessage(t: t, text: error, action: 'جرّب مجددًا', onAction: _load);
    }
    final s = _summary!;
    final kpis = <Widget>[
      if (_hasCustomers)
        _Kpi(
          t: t,
          label: 'العملاء',
          value: s.customers,
          icon: Icons.group_outlined,
        ),
      if (_hasOrders)
        _Kpi(
          t: t,
          label: 'الطلبات',
          value: s.orders,
          icon: Icons.receipt_long_outlined,
        ),
      if (_hasBookings)
        _Kpi(
          t: t,
          label: 'الحجوزات',
          value: s.bookings,
          icon: Icons.calendar_month_outlined,
        ),
      if (_hasReviews)
        _Kpi(
          t: t,
          label: 'المراجعات',
          value: s.reviews,
          icon: Icons.star_outline,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('المتابعة', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'أرقام التطبيق كما راجعها السيرفر الآن.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        const SizedBox(height: 16),
        // One row across the whole content width: the number is the card, the
        // label sits under it. Four fixed-width cards left the page half empty.
        Row(
          children: [
            for (var i = 0; i < kpis.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(child: kpis[i]),
            ],
          ],
        ),
        if (_hasOrders) ...[
          const SizedBox(height: 22),
          Text('آخر الطلبات', style: t.p(12.5, FontWeight.w700)),
          const SizedBox(height: 8),
          if (_latestOrders.isEmpty)
            _emptyRow(t, 'لا توجد طلبات على هذا التطبيق بعد.')
          else
            OwnerTable(
              t: t,
              headers: const [
                (2, 'الطلب'),
                (2, 'النوع'),
                (2, 'الإجمالي'),
                (2, 'الحالة'),
                (3, 'تم'),
              ],
              rows: [
                for (final o in _latestOrders)
                  OwnerRow(
                    t: t,
                    cells: [
                      ownerCell(t, orDash(o.number), flex: 2, strong: true),
                      ownerCell(t, o.sourceLabel, flex: 2),
                      ownerCell(t, '${dashDigits('${o.total}')} ج', flex: 2),
                      ownerCell(
                        t,
                        OrderStatus.parse(o.status)?.label ?? orDash(o.status),
                        flex: 2,
                      ),
                      ownerCell(t, dashDayLabel(o.placedAt), flex: 3),
                    ],
                  ),
              ],
            ),
        ] else if (_hasBookings) ...[
          const SizedBox(height: 22),
          Text('آخر الحجوزات', style: t.p(12.5, FontWeight.w700)),
          const SizedBox(height: 8),
          if (_latestBookings.isEmpty)
            _emptyRow(t, 'لا توجد حجوزات على هذا التطبيق بعد.')
          else
            OwnerTable(
              t: t,
              headers: const [
                (3, 'الخدمة'),
                (2, 'الأخصائي'),
                (2, 'الفرع'),
                (3, 'الميعاد'),
                (2, 'الحالة'),
              ],
              rows: [
                for (final b in _latestBookings)
                  OwnerRow(
                    t: t,
                    cells: [
                      ownerCell(t, orDash(b.serviceName), flex: 3, strong: true),
                      ownerCell(t, orDash(b.specialistName), flex: 2),
                      ownerCell(t, orDash(b.venueName), flex: 2),
                      ownerCell(t, b.when, flex: 3),
                      ownerCell(t, b.state.label, flex: 2),
                    ],
                  ),
              ],
            ),
        ],
      ],
    );
  }

  Widget _emptyRow(Dash t, String text) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: t.panel,
      border: Border.all(color: t.line),
      borderRadius: BorderRadius.circular(2),
    ),
    child: Text(text, style: t.p(11.5, FontWeight.w500, t.muted)),
  );
}

class _Kpi extends StatelessWidget {
  const _Kpi({
    required this.t,
    required this.label,
    required this.value,
    required this.icon,
  });

  final Dash t;
  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
    decoration: BoxDecoration(
      color: t.panel,
      border: Border.all(color: t.line),
      borderRadius: BorderRadius.circular(2),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // The number is the star of the card. It uses the numeral style, so
        // it shares the label's family: the display face drew boxes instead
        // of ٠١٢٣ on the live site.
        Text(
          dashDigits('$value'),
          maxLines: 1,
          style: t.n(30),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(icon, size: 13, color: t.muted),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.p(11, FontWeight.w500, t.muted),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

/// الطلبات: every order the app took, a page at a time. The page number, the
/// total and the rows all come from the server; a page it did not send is
/// never drawn as an empty one.
class DashOrdersAdminPage extends StatefulWidget {
  const DashOrdersAdminPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
    this.api,
    this.pageSize = 20,
    this.onlyWithPrescription = false,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  /// A test's fake; a real build reads the app's own connection.
  final OwnerAdminApi? api;
  final int pageSize;

  /// «الروشتات»: the same list, kept to the orders the customer sent a
  /// prescription with. The endpoint has no such filter, so the rule is
  /// applied to the page it returned; the page says so when it hides rows.
  final bool onlyWithPrescription;

  @override
  State<DashOrdersAdminPage> createState() => _DashOrdersAdminPageState();
}

class _DashOrdersAdminPageState extends State<DashOrdersAdminPage> {
  int _page = 0;
  int _total = 0;
  List<OwnerOrder> _items = const [];
  bool _loading = true;
  String? _error;

  /// The order whose status change is in flight; its row shows a spinner and
  /// takes no second press until the server answers.
  String? _busyOrderId;

  OwnerAdminApi? get _api => widget.api ?? ownerApiOf(widget.store);

  @override
  void initState() {
    super.initState();
    _load(0);
  }

  Future<void> _load(int page) async {
    final api = _api;
    if (api == null) {
      setState(() {
        _loading = false;
        _error = 'لا يوجد اتصال بالسيرفر من هذه الشاشة.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await api.orders(
        widget.app.id,
        page: page,
        size: widget.pageSize,
      );
      if (!mounted) return;
      setState(() {
        _page = result.page;
        _total = result.total;
        _items = result.items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = friendlyApiMessage(e);
      });
    }
  }

  /// The prescription the customer sent, read only when the owner asks for
  /// it: the list carries the flag, never the image.
  Future<void> _showPrescription(OwnerOrder order) async {
    final api = _api;
    if (api == null) return;
    Uint8List bytes;
    try {
      bytes = await api.orderPrescription(widget.app.id, order.id);
    } catch (e) {
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('الروشتة'),
          content: Text(friendlyApiMessage(e)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('تمام'),
            ),
          ],
        ),
      );
      return;
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        key: const Key('prescription.dialog'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  Text(
                    'روشتة الطلب ${order.number}',
                    style: widget.t.a(15, FontWeight.w700),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close, size: 18),
                  ),
                ],
              ),
            ),
            Flexible(
              child: InteractiveViewer(
                maxScale: 4,
                child: Image.memory(
                  bytes,
                  key: const Key('prescription.image'),
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('الصورة غير واضحة للعرض.'),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
              child: Row(
                children: [
                  TextButton(
                    key: const Key('prescription.delete'),
                    onPressed: () async {
                      Navigator.of(ctx).pop();
                      await _deletePrescription(order);
                    },
                    child: const Text('حذف الصورة'),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('تمام'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  /// Deletes the photo once the pharmacy is done with it, then reloads the
  /// row so the action disappears with the image. A refusal is shown, not
  /// swallowed: the row still says a photo is there.
  Future<void> _deletePrescription(OwnerOrder order) async {
    final api = _api;
    if (api == null) return;
    try {
      await api.deleteOrderPrescription(widget.app.id, order.id);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = friendlyApiMessage(e));
      return;
    }
    if (!mounted) return;
    await _load(_page);
  }

  /// The row's action: the states the server accepts from where this order
  /// stands. A finished order offers nothing, so no dead button is drawn.
  Widget _statusAction(Dash t, OwnerOrder order) {
    final next = OrderStatus.parse(order.status)?.next ?? const <OrderStatus>[];
    if (next.isEmpty) {
      return Text('—', style: t.p(11, FontWeight.w400, t.muted));
    }
    final busy = _busyOrderId == order.id;
    return PopupMenuButton<OrderStatus>(
      key: Key('orders.status.${order.id}'),
      tooltip: 'تغيير الحالة',
      enabled: !busy,
      icon: busy
          ? const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(Icons.more_horiz, size: 18, color: t.muted),
      onSelected: (status) => _changeStatus(order, status),
      itemBuilder: (_) => [
        for (final status in next)
          PopupMenuItem<OrderStatus>(
            value: status,
            child: Text(
              status == OrderStatus.canceled ? 'إلغاء الطلب' : status.label,
              style: t.p(
                12.5,
                FontWeight.w400,
                status == OrderStatus.canceled
                    ? const Color(0xFF8C1D18)
                    : t.ink,
              ),
            ),
          ),
      ],
    );
  }

  /// One status change, confirmed first: an order is a financial record and
  /// DELIVERED and CANCELED cannot be left again.
  Future<void> _changeStatus(OwnerOrder order, OrderStatus status) async {
    final api = _api;
    if (api == null) return;
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('تغيير حالة الطلب ${order.number}؟'),
        content: Text(
          status == OrderStatus.canceled
              ? 'سيُلغى الطلب نهائيًا ولا رجعة بعد ذلك. والطلب نفسه لا يُحذف.'
              : 'ستكون الحالة «${status.label}»، ولن يمكن التراجع عنها.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(status == OrderStatus.canceled ? 'الغي الطلب' : 'تمام'),
          ),
        ],
      ),
    );
    if (go != true || !mounted) return;
    setState(() => _busyOrderId = order.id);
    try {
      final updated = await api.setOrderStatus(
        widget.app.id,
        order.id,
        status,
      );
      if (!mounted) return;
      setState(() => _busyOrderId = null);
      final now = OrderStatus.parse(updated.status);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'الطلب ${updated.number} بقى «${now?.label ?? updated.status}»',
          ),
        ),
      );
      await _load(_page);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busyOrderId = null);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(friendlyApiMessage(e))));
    }
  }

  int get _pages => _total <= 0 ? 0 : (_total / widget.pageSize).ceil();

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    if (_loading) return const Center(child: CircularProgressIndicator());
    final error = _error;
    if (error != null) {
      return StoreMessage(
        t: t,
        text: error,
        action: 'جرّب مجددًا',
        onAction: () => _load(_page),
      );
    }
    final visible = widget.onlyWithPrescription
        ? _items.where((o) => o.hasPrescription).toList(growable: false)
        : _items;
    final from = _items.isEmpty ? 0 : _page * widget.pageSize + 1;
    final to = _page * widget.pageSize + _items.length;
    final canPrev = _page > 0;
    final canNext = _pages > 0 && _page + 1 < _pages;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.onlyWithPrescription ? 'الروشتات' : 'الطلبات',
          style: t.a(19, FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          widget.onlyWithPrescription
              ? 'الطلبات التي أرسل العميل معها صورة روشتة. تُقرأ الصورة عند '
                    'تفتحها، والحالة بتتغير من نفس الصفحة.'
              : 'كل طلب التطبيق سجّله، من المتجر ومن المطعم، زي ما السيرفر رجّعه.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        const SizedBox(height: 16),
        if (visible.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              widget.onlyWithPrescription
                  ? (_items.isEmpty
                        ? 'لا توجد طلبات على هذا التطبيق بعد.'
                        : 'لا توجد روشتات على الطلبات في هذه الصفحة. '
                              'الطلبات التي بلا روشتة لا تظهر هنا.')
                  : 'لا توجد طلبات على هذا التطبيق.',
              style: t.p(11.5, FontWeight.w500, t.muted),
            ),
          )
        else ...[
          OwnerTable(
            t: t,
            headers: const [
              (2, 'الطلب'),
              (2, 'النوع'),
              (2, 'العميل'),
              (2, 'الإجمالي'),
              (2, 'الحالة'),
              (3, 'تم'),
              (1, 'إجراء'),
            ],
            rows: [
              for (final o in visible)
                OwnerRow(
                  t: t,
                  cells: [
                    ownerCell(t, orDash(o.number), flex: 2, strong: true),
                    ownerCell(t, o.sourceLabel, flex: 2),
                    ownerCustomerCell(
                      t,
                      name: o.customerName,
                      phone: o.customerPhone,
                      flex: 2,
                    ),
                    ownerCell(t, '${dashDigits('${o.total}')} ج', flex: 2),
                    ownerCell(
                      t,
                      OrderStatus.parse(o.status)?.label ?? orDash(o.status),
                      flex: 2,
                    ),
                    ownerCell(t, dashDayLabel(o.placedAt), flex: 3),
                    (
                      1,
                      // A narrow action column: the two controls wrap
                      // instead of pushing the row past its edge.
                      Wrap(
                        spacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (o.hasPrescription)
                            TextButton(
                              key: Key('orders.prescription.${o.id}'),
                              onPressed: () => _showPrescription(o),
                              child: Text(
                                'الروشتة',
                                style: t.p(11.5, FontWeight.w700, t.accent),
                              ),
                            ),
                          _statusAction(t, o),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                _items.isEmpty
                    ? ''
                    : '${dashDigits('$from')}–${dashDigits('$to')} '
                          'من ${dashDigits('$_total')}',
                style: t.p(11, FontWeight.w500, t.muted),
              ),
              const Spacer(),
              TextButton(
                onPressed: canPrev ? () => _load(_page - 1) : null,
                child: Text('السابق', style: t.p(11.5, FontWeight.w600)),
              ),
              const SizedBox(width: 4),
              TextButton(
                onPressed: canNext ? () => _load(_page + 1) : null,
                child: Text('التالي', style: t.p(11.5, FontWeight.w600)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// العملاء: who signed up for the app, a page at a time. A row keeps the
/// account id even when the server sent no name for it.
class DashCustomersAdminPage extends StatefulWidget {
  const DashCustomersAdminPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
    this.api,
    this.pageSize = 20,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  /// A test's fake; a real build reads the app's own connection.
  final OwnerAdminApi? api;
  final int pageSize;

  @override
  State<DashCustomersAdminPage> createState() => _DashCustomersAdminPageState();
}

class _DashCustomersAdminPageState extends State<DashCustomersAdminPage> {
  int _page = 0;
  int _total = 0;
  List<OwnerCustomer> _items = const [];
  bool _loading = true;
  String? _error;

  OwnerAdminApi? get _api => widget.api ?? ownerApiOf(widget.store);

  @override
  void initState() {
    super.initState();
    _load(0);
  }

  Future<void> _load(int page) async {
    final api = _api;
    if (api == null) {
      setState(() {
        _loading = false;
        _error = 'لا يوجد اتصال بالسيرفر من هذه الشاشة.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await api.customers(
        widget.app.id,
        page: page,
        size: widget.pageSize,
      );
      if (!mounted) return;
      setState(() {
        _page = result.page;
        _total = result.total;
        _items = result.items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = friendlyApiMessage(e);
      });
    }
  }

  int get _pages => _total <= 0 ? 0 : (_total / widget.pageSize).ceil();

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    if (_loading) return const Center(child: CircularProgressIndicator());
    final error = _error;
    if (error != null) {
      return StoreMessage(
        t: t,
        text: error,
        action: 'جرّب مجددًا',
        onAction: () => _load(_page),
      );
    }
    final from = _items.isEmpty ? 0 : _page * widget.pageSize + 1;
    final to = _page * widget.pageSize + _items.length;
    final canPrev = _page > 0;
    final canNext = _pages > 0 && _page + 1 < _pages;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('العملاء', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'الحسابات التي سجّلت على التطبيق، كما أعادها السيرفر.',
          style: t.p(11.5, FontWeight.w500, t.muted),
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
              'لا يوجد عملاء على هذا التطبيق.',
              style: t.p(11.5, FontWeight.w500, t.muted),
            ),
          )
        else ...[
          OwnerTable(
            t: t,
            headers: const [
              (3, 'الاسم'),
              (3, 'البريد'),
            ],
            rows: [
              for (final c in _items)
                OwnerRow(
                  t: t,
                  cells: [
                    // The account id stays out of the table: it is not a
                    // name, and the owner was reading it as one.
                    ownerCell(
                      t,
                      c.displayName.trim().isNotEmpty ? c.displayName : 'عميل',
                      flex: 3,
                      strong: true,
                    ),
                    ownerCell(t, orDash(c.email), flex: 3),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '${dashDigits('$from')}–${dashDigits('$to')} '
                'من ${dashDigits('$_total')}',
                style: t.p(11, FontWeight.w500, t.muted),
              ),
              const Spacer(),
              TextButton(
                onPressed: canPrev ? () => _load(_page - 1) : null,
                child: Text('السابق', style: t.p(11.5, FontWeight.w600)),
              ),
              const SizedBox(width: 4),
              TextButton(
                onPressed: canNext ? () => _load(_page + 1) : null,
                child: Text('التالي', style: t.p(11.5, FontWeight.w600)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// التقارير: the four counts the server keeps, laid out as a report rather
/// than as cards. Nothing here is computed on the dashboard.
class DashReportsAdminPage extends StatefulWidget {
  const DashReportsAdminPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
    this.api,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  /// A test's fake; a real build reads the app's own connection.
  final OwnerAdminApi? api;

  @override
  State<DashReportsAdminPage> createState() => _DashReportsAdminPageState();
}

class _DashReportsAdminPageState extends State<DashReportsAdminPage> {
  OwnerSummary? _summary;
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
        _error = 'لا يوجد اتصال بالسيرفر من هذه الشاشة.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final summary = await api.summary(widget.app.id);
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = friendlyApiMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    if (_loading) return const Center(child: CircularProgressIndicator());
    final error = _error;
    if (error != null) {
      return StoreMessage(t: t, text: error, action: 'جرّب مجددًا', onAction: _load);
    }
    final s = _summary!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('التقارير', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'أعداد التطبيق كما راجعها السيرفر الآن. لا يوجد رقم محسوب هنا.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        const SizedBox(height: 16),
        OwnerTable(
          t: t,
          headers: const [
            (4, 'البند'),
            (2, 'العدد'),
          ],
          rows: [
            OwnerRow(
              t: t,
              cells: [
                ownerCell(t, 'العملاء', flex: 4, strong: true),
                ownerCell(t, dashDigits('${s.customers}'), flex: 2),
              ],
            ),
            OwnerRow(
              t: t,
              cells: [
                ownerCell(t, 'الطلبات', flex: 4, strong: true),
                ownerCell(t, dashDigits('${s.orders}'), flex: 2),
              ],
            ),
            OwnerRow(
              t: t,
              cells: [
                ownerCell(t, 'الحجوزات', flex: 4, strong: true),
                ownerCell(t, dashDigits('${s.bookings}'), flex: 2),
              ],
            ),
            OwnerRow(
              t: t,
              cells: [
                ownerCell(t, 'المراجعات', flex: 4, strong: true),
                ownerCell(t, dashDigits('${s.reviews}'), flex: 2),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// المراجعات: what the app's customers said, with the owner's own answer.
/// The server sends stars, the tip, the text, who wrote it, when, and the
/// reply; a booking review is identified by its booking's id, which is the id
/// the reply route takes.
class DashReviewsAdminPage extends StatefulWidget {
  const DashReviewsAdminPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
    this.api,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  /// A test's fake; a real build reads the app's own connection.
  final OwnerAdminApi? api;

  @override
  State<DashReviewsAdminPage> createState() => _DashReviewsAdminPageState();
}

class _DashReviewsAdminPageState extends State<DashReviewsAdminPage> {
  List<OwnerReview> _items = const [];
  Map<String, String> _names = const {};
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
        _error = 'لا يوجد اتصال بالسيرفر من هذه الشاشة.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await api.reviews(widget.app.id, size: 50);
      // The reviewer arrives as an account id. The customers list is where a
      // name comes from; a failed join leaves the id on screen, never a name
      // invented from it.
      var names = const <String, String>{};
      try {
        // The customers list belongs to the accounts feature. Without it the
        // endpoint is not the app's to call, so the reviewer stays an id.
        if (!appHasCustomers(widget.app)) throw StateError('no accounts');
        final customers = await api.customers(widget.app.id, size: 100);
        names = {
          for (final c in customers.items)
            if (c.userId.isNotEmpty) c.userId: c.name,
        };
      } catch (_) {
        names = const {};
      }
      if (!mounted) return;
      setState(() {
        _items = page.items;
        _total = page.total;
        _names = names;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = friendlyApiMessage(e);
      });
    }
  }

  Future<void> _reply(OwnerReview review) async {
    final api = _api;
    if (api == null) return;
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _ReplyDialog(t: widget.t, initial: review.reply),
    );
    if (text == null || !mounted) return;
    try {
      await api.replyToReview(widget.app.id, review.id, text);
      if (!mounted) return;
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = friendlyApiMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    if (_loading) return const Center(child: CircularProgressIndicator());
    final error = _error;
    if (error != null) {
      return StoreMessage(t: t, text: error, action: 'جرّب مجددًا', onAction: _load);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('المراجعات', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'تقييمات العملاء التي أعادها السيرفر للتطبيق، وردّك عليها.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        const SizedBox(height: 16),
        if (_items.isEmpty)
          StoreMessage(
            t: t,
            text: 'لا توجد مراجعات على هذا التطبيق حتى الآن.',
            action: 'تحديث',
            onAction: _load,
          )
        else ...[
          OwnerTable(
            t: t,
            // The tip column belongs to a booking: a store review carries no
            // tip, so an always-on column was an empty «البقشيش» on every
            // store row. It appears when one row really has a tip.
            headers: [
              (3, 'صاحب التقييم'),
              (2, 'النجوم'),
              if (_items.any((r) => r.tipEgp > 0)) (2, 'البقشيش'),
              (4, 'التقييم'),
              (3, 'التاريخ'),
              (4, 'الرد'),
            ],
            rows: [
              for (final r in _items)
                OwnerRow(
                  t: t,
                  cells: [
                    ownerCell(
                      t,
                      // Never the raw account id: an owner reading a review
                      // cannot use «au_9f3d…», and it reads as broken data.
                      // A missing name says «عميل».
                      (_names[r.userId]?.trim().isNotEmpty ?? false)
                          ? _names[r.userId]!
                          : 'عميل',
                      flex: 3,
                      strong: true,
                    ),
                    ownerCell(
                      t,
                      r.stars == 0
                          ? '—'
                          : '${dashDigits('${r.stars}')} من ٥',
                      flex: 2,
                    ),
                    if (_items.any((e) => e.tipEgp > 0))
                      ownerCell(
                        t,
                        r.tipEgp == 0
                            ? '—'
                            : '${dashDigits('${r.tipEgp}')} ج',
                        flex: 2,
                      ),
                    ownerCell(
                      t,
                      orDash(r.comment),
                      flex: 4,
                    ),
                    // A store review has no instant stored: the server sends
                    // «ago» in words, and a booking review keeps its date.
                    ownerCell(
                      t,
                      orDash(r.ago.isNotEmpty ? r.ago : dashDayLabel(r.createdAt)),
                      flex: 3,
                    ),
                    (
                      4,
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: r.reply.isEmpty
                            ? _ReplyButton(
                                t: t,
                                label: 'رد',
                                onTap: () => _reply(r),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.reply,
                                    style: t.p(11.5, FontWeight.w500, t.ink),
                                  ),
                                  const SizedBox(height: 4),
                                  _ReplyButton(
                                    t: t,
                                    label: 'تعديل الرد',
                                    onTap: () => _reply(r),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        Text(
          'إجمالي المراجعات: ${dashDigits('$_total')}',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
      ],
    );
  }
}

/// A small bordered button for one row's own action.
class _ReplyButton extends StatelessWidget {
  const _ReplyButton({
    required this.t,
    required this.label,
    required this.onTap,
  });

  final Dash t;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: t.ink),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(label, style: t.p(11.5, FontWeight.w600, t.ink)),
    ),
  );
}

/// The owner's answer to one review. Empty text is not a reply, so saving is
/// off until something is typed.
class _ReplyDialog extends StatefulWidget {
  const _ReplyDialog({required this.t, required this.initial});

  final Dash t;
  final String initial;

  @override
  State<_ReplyDialog> createState() => _ReplyDialogState();
}

class _ReplyDialogState extends State<_ReplyDialog> {
  late final _controller = TextEditingController(text: widget.initial);
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final canSave = _controller.text.trim().isNotEmpty && !_saving;
    return AlertDialog(
      backgroundColor: t.panel,
      title: Text('الرد على التقييم', style: t.a(16, FontWeight.w700)),
      content: SizedBox(
        width: 420,
        child: TextField(
          controller: _controller,
          maxLines: 4,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'اكتب ردّك للعميل',
            border: OutlineInputBorder(),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: canSave
              ? () {
                  setState(() => _saving = true);
                  Navigator.of(context).pop(_controller.text.trim());
                }
              : null,
          child: const Text('حفظ الرد'),
        ),
      ],
    );
  }
}
