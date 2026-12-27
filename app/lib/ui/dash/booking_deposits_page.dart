import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../owner_admin_api.dart';
import 'owner_pages.dart';
import 'shell.dart';
import 'store_pages.dart';

/// «دفعات العربون»: the bookings whose customer paid part of the price up
/// front, read from the same `booking-admin/{appId}/bookings` endpoint the
/// bookings page uses.
///
/// There is no deposit entity on the server: the deposit is the booking's own
/// `payNowEgp`. So this page is the bookings list with one rule — a booking
/// with `payNowEgp > 0` is a deposit — and no column the server cannot fill:
/// whether the money arrived is a payment state the endpoint does not carry
/// yet, so nothing here claims it.
class DashBookingDepositsPage extends StatefulWidget {
  const DashBookingDepositsPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
    this.api,
    this.pageSize = 50,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  /// A test's fake; a real build reads the app's own connection.
  final OwnerAdminApi? api;
  final int pageSize;

  @override
  State<DashBookingDepositsPage> createState() =>
      _DashBookingDepositsPageState();
}

class _DashBookingDepositsPageState extends State<DashBookingDepositsPage> {
  int _page = 0;
  int _total = 0;
  List<OwnerBooking> _items = const [];
  bool _loading = true;
  String? _error;

  OwnerAdminApi? get _api => widget.api ?? ownerApiOf(widget.store);

  /// The bookings on this page that carry a deposit. The endpoint has no
  /// deposit filter, so the rule is applied here, on what it returned.
  List<OwnerBooking> get _deposits =>
      _items.where((b) => b.payNowEgp > 0).toList(growable: false);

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
      final result = await api.bookings(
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

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    if (_loading) return const Center(child: CircularProgressIndicator());
    final error = _error;
    if (error != null) {
      return StoreMessage(t: t, text: error, action: 'جرّب مجددًا', onAction: () => _load(_page));
    }
    final deposits = _deposits;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('دفعات العربون', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'الحجوزات التي دفع العميل فيها عربونًا عند الحجز. العربون على الحجز نفسه، '
          'وليس دفعة منفصلة.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        const SizedBox(height: 16),
        if (deposits.isEmpty)
          StoreMessage(
            t: t,
            text: _items.isEmpty
                ? 'لا توجد حجوزات على هذا التطبيق بعد.'
                : 'لا يوجد عربون على الحجوزات في هذه الصفحة. '
                      'الحجوزات التي حُجزت دون عربون لا تظهر هنا.',
            action: 'حدّث',
            onAction: () => _load(_page),
          )
        else
          OwnerTable(
            t: t,
            headers: const [
              (3, 'العميل'),
              (3, 'الخدمة'),
              (3, 'الفرع'),
              (3, 'الميعاد'),
              (2, 'الإجمالي'),
              (2, 'العربون'),
              (2, 'الباقي'),
              (2, 'الحالة'),
            ],
            rows: [
              for (final b in deposits)
                OwnerRow(
                  t: t,
                  cells: [
                    ownerCustomerCell(
                      t,
                      name: b.customerName,
                      phone: b.customerPhone,
                      flex: 3,
                    ),
                    ownerCell(t, orDash(b.serviceName), flex: 3),
                    ownerCell(t, orDash(b.venueName), flex: 3),
                    ownerCell(t, b.when, flex: 3),
                    ownerCell(t, '${dashDigits('${b.priceEgp}')} ج', flex: 2),
                    ownerCell(t, '${dashDigits('${b.payNowEgp}')} ج', flex: 2, strong: true),
                    ownerCell(t, '${dashDigits('${b.remainingEgp}')} ج', flex: 2),
                    ownerCell(t, b.state.label, flex: 2),
                  ],
                ),
            ],
          ),
        // The pager counts the rows the endpoint returned, not the deposits
        // on them: with no deposit on this page there is nothing to page
        // through, and «عرض ١ من ١» over an empty table says the opposite.
        if (deposits.isNotEmpty) ...[
          const SizedBox(height: 12),
          StorePager(
            t: t,
            page: _page,
            size: widget.pageSize,
            total: _total,
            onPage: _load,
          ),
        ],
      ],
    );
  }
}
