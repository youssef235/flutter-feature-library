import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../owner_admin_api.dart';
import 'owner_pages.dart';
import 'shell.dart';
import 'store_pages.dart' show StoreMessage;

/// المتابعة: the four numbers the owner asks for first, then the newest orders.
/// Everything here is read from the app's own routes; nothing is estimated.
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
  List<OwnerOrder> _latest = const [];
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
        _error = 'مفيش اتصال بالسيرفر من الشاشة دي.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final summary = await api.summary(widget.app.id);
      final orders = await api.orders(widget.app.id, size: 5);
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _latest = orders.items;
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
      return StoreMessage(t: t, text: error, action: 'جرّب تاني', onAction: _load);
    }
    final s = _summary!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('المتابعة', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'أرقام التطبيق زي ما السيرفر راجعها دلوقتي.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        const SizedBox(height: 16),
        // One row across the whole content width: the number is the card, the
        // label sits under it. Four fixed-width cards left the page half empty.
        Row(
          children: [
            Expanded(
              child: _Kpi(
                t: t,
                label: 'العملاء',
                value: s.customers,
                icon: Icons.group_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Kpi(
                t: t,
                label: 'الطلبات',
                value: s.orders,
                icon: Icons.receipt_long_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Kpi(
                t: t,
                label: 'الحجوزات',
                value: s.bookings,
                icon: Icons.calendar_month_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Kpi(
                t: t,
                label: 'المراجعات',
                value: s.reviews,
                icon: Icons.star_outline,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text('آخر الطلبات', style: t.p(12.5, FontWeight.w700)),
        const SizedBox(height: 8),
        if (_latest.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              'مفيش طلبات لسه على التطبيق ده.',
              style: t.p(11.5, FontWeight.w500, t.muted),
            ),
          )
        else
          OwnerTable(
            t: t,
            headers: const [
              (2, 'الطلب'),
              (2, 'النوع'),
              (2, 'الإجمالي'),
              (2, 'الحالة'),
              (3, 'اتعمل'),
            ],
            rows: [
              for (final o in _latest)
                OwnerRow(
                  t: t,
                  cells: [
                    ownerCell(t, _orDash(o.number), flex: 2, strong: true),
                    ownerCell(t, o.sourceLabel, flex: 2),
                    ownerCell(t, '${dashDigits('${o.total}')} ج', flex: 2),
                    ownerCell(
                      t,
                      OrderStatus.parse(o.status)?.label ?? _orDash(o.status),
                      flex: 2,
                    ),
                    ownerCell(t, _day(o.placedAt), flex: 3),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

String _orDash(String v) => v.isEmpty ? '—' : v;

/// `2026-12-01T20:15:00Z` → `١ ديسمبر`. The server's instant is shown as a
/// day, never invented into a time the dashboard did not read.
String _day(String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return _orDash(iso);
  const months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];
  return '${dashDigits('${d.day}')} ${months[d.month - 1]}';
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
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  /// A test's fake; a real build reads the app's own connection.
  final OwnerAdminApi? api;
  final int pageSize;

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
        _error = 'مفيش اتصال بالسيرفر من الشاشة دي.';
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
              ? 'الطلب هيتلغي نهائي ومفيش رجوع بعد كده. الطلب نفسه مش بيتمسح.'
              : 'الحالة هتبقى «${status.label}»، ومش هينفع ترجع عنها.',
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
        action: 'جرّب تاني',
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
        Text('الطلبات', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'كل طلب التطبيق سجّله، من المتجر ومن المطعم، زي ما السيرفر رجّعه.',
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
              'مفيش طلبات على التطبيق ده.',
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
              (3, 'اتعمل'),
              (1, 'إجراء'),
            ],
            rows: [
              for (final o in _items)
                OwnerRow(
                  t: t,
                  cells: [
                    ownerCell(t, _orDash(o.number), flex: 2, strong: true),
                    ownerCell(t, o.sourceLabel, flex: 2),
                    ownerCell(t, _orDash(o.customerId), flex: 2),
                    ownerCell(t, '${dashDigits('${o.total}')} ج', flex: 2),
                    ownerCell(
                      t,
                      OrderStatus.parse(o.status)?.label ?? _orDash(o.status),
                      flex: 2,
                    ),
                    ownerCell(t, _day(o.placedAt), flex: 3),
                    (1, _statusAction(t, o)),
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
                child: Text('اللي قبله', style: t.p(11.5, FontWeight.w600)),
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
        _error = 'مفيش اتصال بالسيرفر من الشاشة دي.';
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
        action: 'جرّب تاني',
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
          'الحسابات اللي سجّلت على التطبيق، زي ما السيرفر رجّعها.',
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
              'مفيش عملاء على التطبيق ده.',
              style: t.p(11.5, FontWeight.w500, t.muted),
            ),
          )
        else ...[
          OwnerTable(
            t: t,
            headers: const [
              (3, 'الاسم'),
              (3, 'البريد'),
              (3, 'الحساب'),
            ],
            rows: [
              for (final c in _items)
                OwnerRow(
                  t: t,
                  cells: [
                    ownerCell(t, _orDash(c.displayName), flex: 3, strong: true),
                    ownerCell(t, _orDash(c.email), flex: 3),
                    ownerCell(t, _orDash(c.userId), flex: 3),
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
                child: Text('اللي قبله', style: t.p(11.5, FontWeight.w600)),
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
        _error = 'مفيش اتصال بالسيرفر من الشاشة دي.';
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
      return StoreMessage(t: t, text: error, action: 'جرّب تاني', onAction: _load);
    }
    final s = _summary!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('التقارير', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'أعداد التطبيق زي ما السيرفر راجعها دلوقتي. مفيش رقم محسوب هنا.',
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
        _error = 'مفيش اتصال بالسيرفر من الشاشة دي.';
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
      return StoreMessage(t: t, text: error, action: 'جرّب تاني', onAction: _load);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('المراجعات', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'تقييمات العملاء اللي السيرفر رجّعها للتطبيق، وردّك عليها.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        const SizedBox(height: 16),
        if (_items.isEmpty)
          StoreMessage(
            t: t,
            text: 'مفيش مراجعات على التطبيق ده لحد دلوقتي.',
            action: 'تحديث',
            onAction: _load,
          )
        else ...[
          OwnerTable(
            t: t,
            headers: const [
              (3, 'صاحب التقييم'),
              (2, 'النجوم'),
              (2, 'البقشيش'),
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
                      _orDash(_names[r.userId] ?? r.userId),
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
                    ownerCell(
                      t,
                      r.tipEgp == 0
                          ? '—'
                          : '${dashDigits('${r.tipEgp}')} ج',
                      flex: 2,
                    ),
                    ownerCell(
                      t,
                      _orDash(r.comment),
                      flex: 4,
                    ),
                    ownerCell(t, _day(r.createdAt), flex: 3),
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

/// الفريق: who works on this app and with which role. The role arrives as an
/// id, so the page reads the roles list once and shows the label; an id the
/// server gave no label for is shown as it came.
class DashTeamAdminPage extends StatefulWidget {
  const DashTeamAdminPage({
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
  State<DashTeamAdminPage> createState() => _DashTeamAdminPageState();
}

class _DashTeamAdminPageState extends State<DashTeamAdminPage> {
  List<OwnerTeamMember> _team = const [];
  Map<String, String> _roleLabels = const {};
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
        _error = 'مفيش اتصال بالسيرفر من الشاشة دي.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final team = await api.team(widget.app.id);
      // A missing roles list only costs the label, never the row.
      Map<String, String> labels = const {};
      try {
        final roles = await api.roles(widget.app.id);
        labels = {
          for (final r in roles)
            if (r.label.isNotEmpty) r.id: r.label,
        };
      } catch (_) {
        labels = const {};
      }
      if (!mounted) return;
      setState(() {
        _team = team;
        _roleLabels = labels;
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
      return StoreMessage(t: t, text: error, action: 'جرّب تاني', onAction: _load);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('الفريق', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'مين بيشتغل على التطبيق ده وبأي دور، زي ما السيرفر رجّعهم.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        const SizedBox(height: 16),
        if (_team.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              'مفيش حد على التطبيق ده غيرك.',
              style: t.p(11.5, FontWeight.w500, t.muted),
            ),
          )
        else
          OwnerTable(
            t: t,
            headers: const [
              (3, 'الاسم'),
              (3, 'البريد'),
              (2, 'الدور'),
              (2, 'اتضاف'),
            ],
            rows: [
              for (final m in _team)
                OwnerRow(
                  t: t,
                  cells: [
                    ownerCell(t, m.name, flex: 3, strong: true),
                    ownerCell(t, _orDash(m.email), flex: 3),
                    ownerCell(
                      t,
                      _orDash(_roleLabels[m.role] ?? m.role),
                      flex: 2,
                    ),
                    ownerCell(t, _day(m.createdAt), flex: 2),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

/// الأدوار: the roles this app can hand out, and which of them the server
/// allows to be given. The page reads the list and nothing else.
class DashRolesAdminPage extends StatefulWidget {
  const DashRolesAdminPage({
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
  State<DashRolesAdminPage> createState() => _DashRolesAdminPageState();
}

class _DashRolesAdminPageState extends State<DashRolesAdminPage> {
  List<OwnerRole> _roles = const [];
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
        _error = 'مفيش اتصال بالسيرفر من الشاشة دي.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final roles = await api.roles(widget.app.id);
      if (!mounted) return;
      setState(() {
        _roles = roles;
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
      return StoreMessage(t: t, text: error, action: 'جرّب تاني', onAction: _load);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('الأدوار', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'الأدوار المتاحة على التطبيق ده، والسيرفر هو اللي بيقول أيها ينفع يتسلّم.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        const SizedBox(height: 16),
        if (_roles.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              'السيرفر مرجّعش أدوار للتطبيق ده.',
              style: t.p(11.5, FontWeight.w500, t.muted),
            ),
          )
        else
          OwnerTable(
            t: t,
            headers: const [
              (3, 'الدور'),
              (2, 'ينفع يتسلّم'),
              (4, 'ملاحظة'),
            ],
            rows: [
              for (final r in _roles)
                OwnerRow(
                  t: t,
                  cells: [
                    ownerCell(t, _orDash(r.label), flex: 3, strong: true),
                    ownerCell(t, r.assignable ? 'أيوه' : 'لأ', flex: 2),
                    ownerCell(t, _orDash(r.note), flex: 4),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}
