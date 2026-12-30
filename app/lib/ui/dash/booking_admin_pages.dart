import 'dart:math' show atan, cos, exp, log, pi, tan;

import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../booking_admin_api.dart';
import '../../owner_admin_api.dart';
import 'shell.dart';
import 'store_pages.dart' show StoreMessage, appHasCustomers;

/// التخصصات: the list the owner keeps for the app, straight from
/// `booking-admin/{appId}/specialties`. Adding, renaming and deleting each go
/// to the server; nothing is shown until the server's answer comes back.
class DashSpecialtiesAdminPage extends StatefulWidget {
  const DashSpecialtiesAdminPage({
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
  final BookingAdminApi? api;

  @override
  State<DashSpecialtiesAdminPage> createState() =>
      _DashSpecialtiesAdminPageState();
}

class _DashSpecialtiesAdminPageState extends State<DashSpecialtiesAdminPage> {
  final _name = TextEditingController();
  List<BookingSpecialty> _items = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;
  String? _notice;

  BookingAdminApi? get _api => widget.api ?? bookingApiOf(widget.store);

  @override
  void initState() {
    super.initState();
    // The add button is live only while the field has a name: the page has to
    // rebuild as the person types, not only when a call finishes.
    _name.addListener(_onNameChanged);
    _load();
  }

  void _onNameChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _name.removeListener(_onNameChanged);
    _name.dispose();
    super.dispose();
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
      final items = await api.specialties(widget.app.id);
      if (!mounted) return;
      setState(() {
        _items = items;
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

  Future<void> _add() async {
    final api = _api;
    final name = _name.text.trim();
    if (api == null || name.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await api.createSpecialty(widget.app.id, name: name);
      _name.clear();
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = friendlyApiMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _rename(BookingSpecialty item) async {
    final api = _api;
    if (api == null) return;
    final name = await _ask('اسم التخصص', item.name);
    if (name == null || name.isEmpty || name == item.name) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await api.renameSpecialty(widget.app.id, item.id, name: name);
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = friendlyApiMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(BookingSpecialty item) async {
    final api = _api;
    if (api == null) return;
    final ok = await _confirm(item.name);
    if (ok != true) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await api.deleteSpecialty(widget.app.id, item.id);
      await _load();
    } catch (e) {
      if (!mounted) return;
      // A 409 comes back with the server's own sentence: it names the reason.
      setState(() => _notice = friendlyApiMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _ask(String label, String initial) => showDialog<String>(
    context: context,
    builder: (ctx) => _NameDialog(t: widget.t, label: label, initial: initial),
  );

  Future<bool?> _confirm(String name) => showDialog<bool>(
    context: context,
    builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: widget.t.panel,
        title: Text('مسح التخصص', style: widget.t.a(16)),
        content: Text(
          'سيُحذف «$name» من التطبيق. وإذا كانت عليه خدمات، سيرفض السيرفر.',
          style: widget.t.p(12.5, FontWeight.w400, widget.t.ink),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'إلغاء',
              style: widget.t.p(12.5, FontWeight.w400, widget.t.muted),
            ),
          ),
          TextButton(
            key: const Key('specialty.delete.confirm'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'امسح',
              style: widget.t.p(12.5, FontWeight.w600, widget.t.accent),
            ),
          ),
        ],
      ),
    ),
  );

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
        onAction: _load,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('التخصصات', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'التخصصات التي يعرضها التطبيق، كما أعادها السيرفر.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('specialty.name.field'),
                controller: _name,
                style: t.p(13),
                decoration: InputDecoration(
                  hintText: 'اسم التخصص',
                  hintStyle: t.p(12.5, FontWeight.w400, t.muted),
                  isDense: true,
                  filled: true,
                  fillColor: t.field,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(2),
                    borderSide: BorderSide(color: t.line),
                  ),
                ),
                onSubmitted: (_) => _add(),
              ),
            ),
            const SizedBox(width: 10),
            TextButton(
              key: const Key('specialty.add'),
              onPressed: _busy || _name.text.trim().isEmpty ? null : _add,
              child: Text('إضافة', style: t.p(12.5, FontWeight.w600)),
            ),
          ],
        ),
        if (_notice != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              _notice!,
              key: const Key('specialty.notice'),
              style: t.p(11.5, FontWeight.w500, t.ink),
            ),
          ),
        ],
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
              'لا توجد تخصصات على هذا التطبيق بعد.',
              style: t.p(11.5, FontWeight.w500, t.muted),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Column(
              children: [
                for (var i = 0; i < _items.length; i++)
                  _row(t, _items[i], last: i == _items.length - 1),
              ],
            ),
          ),
      ],
    );
  }

  Widget _row(Dash t, BookingSpecialty item, {required bool last}) => Container(
    key: Key('specialty.row.${item.id}'),
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
    decoration: BoxDecoration(
      border: last ? null : Border(bottom: BorderSide(color: t.line)),
    ),
    child: Row(
      children: [
        Expanded(child: Text(item.name, style: t.p(12.5, FontWeight.w600))),
        Text(
          dashDigits('${item.position}'),
          style: t.p(11, FontWeight.w500, t.muted),
        ),
        const SizedBox(width: 10),
        TextButton(
          key: Key('specialty.rename.${item.id}'),
          onPressed: _busy ? null : () => _rename(item),
          child: Text('تعديل', style: t.p(11.5, FontWeight.w600)),
        ),
        TextButton(
          key: Key('specialty.delete.${item.id}'),
          onPressed: _busy ? null : () => _delete(item),
          child: Text('امسح', style: t.p(11.5, FontWeight.w600, t.accent)),
        ),
      ],
    ),
  );
}

/// One field in a dialog. The dialog owns its controller, so the text field is
/// never handed a controller that was already disposed while the dialog was
/// still animating out.
class _NameDialog extends StatefulWidget {
  const _NameDialog({
    required this.t,
    required this.label,
    required this.initial,
  });

  final Dash t;
  final String label;
  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: t.panel,
        title: Text(widget.label, style: t.a(16)),
        content: TextField(
          key: const Key('specialty.rename.field'),
          controller: _controller,
          autofocus: true,
          style: t.p(13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('إلغاء', style: t.p(12.5, FontWeight.w400, t.muted)),
          ),
          TextButton(
            key: const Key('specialty.rename.save'),
            onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
            child: Text('حفظ', style: t.p(12.5, FontWeight.w600, t.accent)),
          ),
        ],
      ),
    );
  }
}

/// الفروع: the branches the app serves from, over `booking-admin/{appId}/venues`.
/// The list, the add form, the edit form and the delete all go to the server.
class DashVenuesAdminPage extends StatefulWidget {
  const DashVenuesAdminPage({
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
  final BookingAdminApi? api;

  @override
  State<DashVenuesAdminPage> createState() => _DashVenuesAdminPageState();
}

class _DashVenuesAdminPageState extends State<DashVenuesAdminPage> {
  List<BookingVenue> _items = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;
  String? _notice;

  BookingAdminApi? get _api => widget.api ?? bookingApiOf(widget.store);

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
      final items = await api.venues(widget.app.id);
      if (!mounted) return;
      setState(() {
        _items = items;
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

  Future<void> _add() async {
    final api = _api;
    if (api == null || _busy) return;
    final draft = await showDialog<_VenueDraft>(
      context: context,
      builder: (ctx) => _VenueDialog(t: widget.t),
    );
    if (draft == null) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await api.createVenue(
        widget.app.id,
        name: draft.name,
        tags: draft.tags,
        // A new branch with no address sends none, so the field stays absent
        // rather than stored as an empty string.
        address: draft.address.isEmpty ? null : draft.address,
        lat: draft.lat,
        lon: draft.lon,
        priceFrom: draft.priceFrom,
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = friendlyApiMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(BookingVenue venue) async {
    final api = _api;
    if (api == null || _busy) return;
    final draft = await showDialog<_VenueDraft>(
      context: context,
      builder: (ctx) => _VenueDialog(t: widget.t, from: venue),
    );
    if (draft == null) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await api.updateVenue(
        widget.app.id,
        venue.id,
        name: draft.name,
        tags: draft.tags,
        // The server keeps the saved address when the key is absent and
        // clears it when it arrives empty, so an untouched field stays out of
        // the body entirely.
        address: draft.address == venue.address ? null : draft.address,
        lat: draft.lat,
        lon: draft.lon,
        // The owner dropped the pin: the server keeps the old one unless the
        // key arrives with a null value. The address is a separate field and
        // travels only when it changed.
        clearPin:
            draft.lat == null &&
            draft.lon == null &&
            (venue.lat != null || venue.lon != null),
        priceFrom: draft.priceFrom,
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = friendlyApiMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(BookingVenue venue) async {
    final api = _api;
    if (api == null || _busy) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: widget.t.panel,
          title: Text('مسح الفرع', style: widget.t.a(16)),
          content: Text(
            'سيُحذف «${venue.name}» من التطبيق.',
            style: widget.t.p(12.5, FontWeight.w400, widget.t.ink),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(
                'إلغاء',
                style: widget.t.p(12.5, FontWeight.w400, widget.t.muted),
              ),
            ),
            TextButton(
              key: const Key('venue.delete.confirm'),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(
                'امسح',
                style: widget.t.p(12.5, FontWeight.w600, widget.t.accent),
              ),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await api.deleteVenue(widget.app.id, venue.id);
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = friendlyApiMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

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
        onAction: _load,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text('الفروع', style: t.a(19, FontWeight.w700)),
            const Spacer(),
            TextButton(
              key: const Key('venue.add'),
              onPressed: _busy ? null : _add,
              child: Text('إضافة فرع', style: t.p(12.5, FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'الفروع التي يخدم منها التطبيق، كما أعادها السيرفر.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        if (_notice != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              _notice!,
              key: const Key('venue.notice'),
              style: t.p(11.5, FontWeight.w500, t.ink),
            ),
          ),
        ],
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
              'لا توجد فروع على هذا التطبيق بعد.',
              style: t.p(11.5, FontWeight.w500, t.muted),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Column(
              children: [
                for (var i = 0; i < _items.length; i++)
                  _row(t, _items[i], last: i == _items.length - 1),
              ],
            ),
          ),
      ],
    );
  }

  Widget _row(Dash t, BookingVenue v, {required bool last}) => Container(
    key: Key('venue.row.${v.id}'),
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
    decoration: BoxDecoration(
      border: last ? null : Border(bottom: BorderSide(color: t.line)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                v.name.isEmpty ? '—' : v.name,
                style: t.p(12.5, FontWeight.w600),
              ),
              const SizedBox(height: 3),
              // The address the customer sees and the maps button searches
              // for: the owner must see what he typed without opening the
              // form again.
              Text(
                v.address.isEmpty ? 'لا يوجد عنوان' : v.address,
                key: Key('venue.row.address.${v.id}'),
                style: t.p(
                  11,
                  FontWeight.w500,
                  v.address.isEmpty ? t.muted.withValues(alpha: 0.7) : t.ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                [
                  if (v.tags.isNotEmpty) v.tags,
                  v.lat == null || v.lon == null
                      ? 'من غير موقع على الخريطة'
                      : 'الموقع متسجل',
                  'من ${dashDigits('${v.priceFrom}')} ج',
                ].join(' · '),
                style: t.p(11, FontWeight.w500, t.muted),
              ),
            ],
          ),
        ),
        TextButton(
          key: Key('venue.edit.${v.id}'),
          onPressed: _busy ? null : () => _edit(v),
          child: Text('تعديل', style: t.p(11.5, FontWeight.w600)),
        ),
        TextButton(
          key: Key('venue.delete.${v.id}'),
          onPressed: _busy ? null : () => _delete(v),
          child: Text('امسح', style: t.p(11.5, FontWeight.w600, t.accent)),
        ),
      ],
    ),
  );
}

/// A small OpenStreetMap view: the owner drags to the branch and taps it, and
/// the widget answers with the coordinates to store. Free and keyless, so the
/// tiles are plain images and the projection is the Web Mercator arithmetic
/// every slippy map uses.
class _OsmPinPicker extends StatefulWidget {
  const _OsmPinPicker({
    required this.t,
    required this.onPick,
    this.lat,
    this.lon,
  });

  final Dash t;
  final void Function(double lat, double lon) onPick;
  final double? lat;
  final double? lon;

  @override
  State<_OsmPinPicker> createState() => _OsmPinPickerState();
}

class _OsmPinPickerState extends State<_OsmPinPicker> {
  static const double _tile = 256;
  static const double _w = 300;
  static const double _h = 190;

  late double _centerLat;
  late double _centerLon;
  int _zoom = 12;

  @override
  void initState() {
    super.initState();
    _centerLat = widget.lat ?? 30.0444;
    _centerLon = widget.lon ?? 31.2357;
  }

  double get _world => _tile * (1 << _zoom);

  double _x(double lon) => (lon + 180) / 360 * _world;

  double _y(double lat) {
    final r = lat * pi / 180;
    return (1 - log(tan(r) + 1 / cos(r)) / pi) / 2 * _world;
  }

  double _lonOf(double x) => x / _world * 360 - 180;

  double _latOf(double y) {
    final n = pi - 2 * pi * y / _world;
    return 180 / pi * atan(0.5 * (exp(n) - exp(-n)));
  }

  void _pick(Offset at) {
    final left = _x(_centerLon) - _w / 2 + at.dx;
    final top = _y(_centerLat) - _h / 2 + at.dy;
    widget.onPick(_latOf(top), _lonOf(left));
  }

  void _pan(Offset d) => setState(() {
    _centerLon = _lonOf(_x(_centerLon) - d.dx);
    _centerLat = _latOf(_y(_centerLat) - d.dy);
  });

  void _zoomBy(int step) => setState(() {
    _zoom = (_zoom + step).clamp(5, 17);
  });

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final left = _x(_centerLon) - _w / 2;
    final top = _y(_centerLat) - _h / 2;
    final count = 1 << _zoom;
    final tiles = <Widget>[];
    for (
      var tx = (left / _tile).floor();
      tx <= ((left + _w) / _tile).floor();
      tx++
    ) {
      for (
        var ty = (top / _tile).floor();
        ty <= ((top + _h) / _tile).floor();
        ty++
      ) {
        if (ty < 0 || ty >= count) continue;
        final wrapped = ((tx % count) + count) % count;
        tiles.add(
          Positioned(
            left: tx * _tile - left,
            top: ty * _tile - top,
            width: _tile,
            height: _tile,
            child: Image.network(
              // OpenStreetMap's main tile server answers a browser app with
              // its «403 Access blocked» image: the app was reading tiles
              // directly, which their usage policy forbids. The German
              // OpenStreetMap instance serves the same tiles to a browser
              // without a key, so the venue map draws again (28 Dec 2026).
              'https://tile.openstreetmap.de/$_zoom/$wrapped/$ty.png',
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => Container(color: t.field),
            ),
          ),
        );
      }
    }
    final pinLat = widget.lat;
    final pinLon = widget.lon;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: t.line),
            borderRadius: BorderRadius.circular(2),
          ),
          child: ClipRect(
            child: GestureDetector(
              key: const Key('venue.map'),
              onTapUp: (d) => _pick(d.localPosition),
              onPanUpdate: (d) => _pan(d.delta),
              child: SizedBox(
                width: _w,
                height: _h,
                child: Stack(
                  children: [
                    ...tiles,
                    if (pinLat != null && pinLon != null)
                      Positioned(
                        left: _x(pinLon) - left - 7,
                        top: _y(pinLat) - top - 7,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: t.accent,
                            shape: BoxShape.circle,
                            border: Border.all(color: t.panel, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Row(
          children: [
            TextButton(
              key: const Key('venue.map.zoom-in'),
              onPressed: () => _zoomBy(1),
              child: Text('+', style: t.p(14, FontWeight.w700)),
            ),
            TextButton(
              key: const Key('venue.map.zoom-out'),
              onPressed: () => _zoomBy(-1),
              child: Text('−', style: t.p(14, FontWeight.w700)),
            ),
            Expanded(
              child: Text(
                'اسحب الخريطة ودوس على مكان الفرع',
                style: t.p(10.5, FontWeight.w500, t.muted),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// What the venue dialog hands back.
class _VenueDraft {
  const _VenueDraft({
    required this.name,
    required this.tags,
    this.address = '',
    required this.priceFrom,
    this.lat,
    this.lon,
  });

  final String name;
  final String tags;
  final String address;
  final int priceFrom;
  final double? lat;
  final double? lon;
}

/// Add or edit one venue. The dialog owns its controllers and parses the
/// numbers, so a bad distance is caught here instead of reaching the server.
class _VenueDialog extends StatefulWidget {
  const _VenueDialog({required this.t, this.from});

  final Dash t;
  final BookingVenue? from;

  @override
  State<_VenueDialog> createState() => _VenueDialogState();
}

class _VenueDialogState extends State<_VenueDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.from?.name ?? '',
  );
  late final TextEditingController _tags = TextEditingController(
    text: widget.from?.tags ?? '',
  );
  late final TextEditingController _address = TextEditingController(
    text: widget.from?.address ?? '',
  );
  late double? _lat = widget.from?.lat;
  late double? _lon = widget.from?.lon;
  late final TextEditingController _price = TextEditingController(
    text: widget.from == null ? '' : '${widget.from!.priceFrom}',
  );
  String? _problem;

  @override
  void dispose() {
    _name.dispose();
    _tags.dispose();
    _address.dispose();
    _price.dispose();
    super.dispose();
  }

  static String _latin(String s) {
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    var out = s;
    for (var i = 0; i < arabic.length; i++) {
      out = out.replaceAll(arabic[i], '$i');
    }
    return out.replaceAll('٫', '.');
  }

  void _save() {
    final name = _name.text.trim();
    final price = int.tryParse(_latin(_price.text.trim()));
    if (name.isEmpty) {
      setState(() => _problem = 'الاسم مطلوب.');
      return;
    }
    if (price == null) {
      setState(() => _problem = 'السعر لازم رقم صحيح.');
      return;
    }
    Navigator.of(context).pop(
      _VenueDraft(
        name: name,
        tags: _tags.text.trim(),
        address: _address.text.trim(),
        priceFrom: price,
        lat: _lat,
        lon: _lon,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    Widget field(String label, TextEditingController c, {Key? key}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        key: key,
        controller: c,
        style: t.p(13),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: t.p(11.5, FontWeight.w500, t.muted),
          isDense: true,
          filled: true,
          fillColor: t.field,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(2),
            borderSide: BorderSide(color: t.line),
          ),
        ),
      ),
    );
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: t.panel,
        title: Text(
          widget.from == null ? 'فرع جديد' : 'تعديل الفرع',
          style: t.a(16),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              field('الاسم', _name, key: const Key('venue.field.name')),
              field('الوسوم', _tags, key: const Key('venue.field.tags')),
              // The street the customer sees and the maps button searches
              // for. Without it the branches screen had no address to show.
              field('العنوان', _address, key: const Key('venue.field.address')),
              field(
                'السعر يبدأ من',
                _price,
                key: const Key('venue.field.price'),
              ),
              _OsmPinPicker(
                t: t,
                lat: _lat,
                lon: _lon,
                onPick: (lat, lon) => setState(() {
                  _lat = lat;
                  _lon = lon;
                }),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _lat == null || _lon == null
                          ? 'من غير موقع: دوس على الخريطة'
                          : 'الموقع: ${_lat!.toStringAsFixed(4)}، ${_lon!.toStringAsFixed(4)}',
                      key: const Key('venue.field.pin'),
                      style: t.p(11.5, FontWeight.w500, t.muted),
                    ),
                  ),
                  if (_lat != null)
                    TextButton(
                      key: const Key('venue.clear.pin'),
                      onPressed: () => setState(() {
                        _lat = null;
                        _lon = null;
                      }),
                      child: Text(
                        'امسح الموقع',
                        style: t.p(11.5, FontWeight.w600, t.accent),
                      ),
                    ),
                ],
              ),
              if (_problem != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    _problem!,
                    key: const Key('venue.dialog.problem'),
                    style: t.p(11.5, FontWeight.w500, t.accent),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('إلغاء', style: t.p(12.5, FontWeight.w400, t.muted)),
          ),
          TextButton(
            key: const Key('venue.save'),
            onPressed: _save,
            child: Text('حفظ', style: t.p(12.5, FontWeight.w600, t.accent)),
          ),
        ],
      ),
    );
  }
}

/// الخدمات: what the customer actually books. Each row names its branch and the
/// specialist who does it, because the ids alone tell the owner nothing.
class DashServicesAdminPage extends StatefulWidget {
  const DashServicesAdminPage({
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
  final BookingAdminApi? api;

  @override
  State<DashServicesAdminPage> createState() => _DashServicesAdminPageState();
}

class _DashServicesAdminPageState extends State<DashServicesAdminPage> {
  List<BookingService> _items = const [];
  List<BookingVenue> _venues = const [];
  List<BookingSpecialist> _specialists = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;
  String? _notice;

  BookingAdminApi? get _api => widget.api ?? bookingApiOf(widget.store);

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
      final items = await api.services(widget.app.id);
      final venues = await api.venues(widget.app.id);
      final specialists = await api.specialists(widget.app.id);
      if (!mounted) return;
      setState(() {
        _items = items;
        _venues = venues;
        _specialists = specialists;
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

  String _venueName(String id) {
    for (final v in _venues) {
      if (v.id == id) return v.name;
    }
    return orDash(id);
  }

  String _specialistName(String id) {
    for (final s in _specialists) {
      if (s.id == id) return s.name;
    }
    return orDash(id);
  }

  Future<void> _add() async {
    final api = _api;
    if (api == null || _busy) return;
    if (_venues.isEmpty) {
      setState(() => _notice = 'زوّد فرع الأول، الخدمة لازم تتربط بفرع.');
      return;
    }
    final draft = await showDialog<_ServiceDraft>(
      context: context,
      builder: (ctx) => _ServiceDialog(
        t: widget.t,
        venues: _venues,
        specialists: _specialists,
      ),
    );
    if (draft == null) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await api.createService(
        widget.app.id,
        venueId: draft.venueId,
        title: draft.title,
        priceFrom: draft.priceFrom,
        durationMin: draft.durationMin,
        description: draft.description,
        specialistId: draft.specialistId,
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = friendlyApiMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(BookingService service) async {
    final api = _api;
    if (api == null || _busy) return;
    final draft = await showDialog<_ServiceDraft>(
      context: context,
      builder: (ctx) => _ServiceDialog(
        t: widget.t,
        venues: _venues,
        specialists: _specialists,
        from: service,
      ),
    );
    if (draft == null) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await api.updateService(
        widget.app.id,
        service.id,
        venueId: draft.venueId,
        title: draft.title,
        priceFrom: draft.priceFrom,
        durationMin: draft.durationMin,
        description: draft.description,
        specialistId: draft.specialistId,
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = friendlyApiMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(BookingService service) async {
    final api = _api;
    if (api == null || _busy) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: widget.t.panel,
          title: Text('مسح الخدمة', style: widget.t.a(16)),
          content: Text(
            'سيُحذف «${service.title}» من التطبيق.',
            style: widget.t.p(12.5, FontWeight.w400, widget.t.ink),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(
                'إلغاء',
                style: widget.t.p(12.5, FontWeight.w400, widget.t.muted),
              ),
            ),
            TextButton(
              key: const Key('service.delete.confirm'),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(
                'امسح',
                style: widget.t.p(12.5, FontWeight.w600, widget.t.accent),
              ),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await api.deleteService(widget.app.id, service.id);
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = friendlyApiMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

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
        onAction: _load,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text('الخدمات', style: t.a(19, FontWeight.w700)),
            const Spacer(),
            TextButton(
              key: const Key('service.add'),
              onPressed: _busy ? null : _add,
              child: Text('إضافة خدمة', style: t.p(12.5, FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'الخدمات التي يحجزها العميل، بفرعها وأخصائيها، كما أعادها السيرفر.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        if (_notice != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              _notice!,
              key: const Key('service.notice'),
              style: t.p(11.5, FontWeight.w500, t.ink),
            ),
          ),
        ],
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
              'لا توجد خدمات على هذا التطبيق بعد.',
              style: t.p(11.5, FontWeight.w500, t.muted),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Column(
              children: [
                for (var i = 0; i < _items.length; i++)
                  _row(t, _items[i], last: i == _items.length - 1),
              ],
            ),
          ),
      ],
    );
  }

  Widget _row(Dash t, BookingService s, {required bool last}) => Container(
    key: Key('service.row.${s.id}'),
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
    decoration: BoxDecoration(
      border: last ? null : Border(bottom: BorderSide(color: t.line)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.title.isEmpty ? '—' : s.title,
                style: t.p(12.5, FontWeight.w600),
              ),
              const SizedBox(height: 3),
              Text(
                [
                  _venueName(s.venueId),
                  '${dashDigits('${s.priceFrom}')} ج',
                  '${dashDigits('${s.durationMin}')} دقيقة',
                  _specialistName(s.specialistId),
                ].join(' · '),
                style: t.p(11, FontWeight.w500, t.muted),
              ),
            ],
          ),
        ),
        TextButton(
          key: Key('service.edit.${s.id}'),
          onPressed: _busy ? null : () => _edit(s),
          child: Text('تعديل', style: t.p(11.5, FontWeight.w600)),
        ),
        TextButton(
          key: Key('service.delete.${s.id}'),
          onPressed: _busy ? null : () => _delete(s),
          child: Text('امسح', style: t.p(11.5, FontWeight.w600, t.accent)),
        ),
      ],
    ),
  );
}

/// What the service dialog hands back.
class _ServiceDraft {
  const _ServiceDraft({
    required this.venueId,
    required this.title,
    required this.priceFrom,
    required this.durationMin,
    required this.description,
    required this.specialistId,
  });

  final String venueId;
  final String title;
  final int priceFrom;
  final int durationMin;
  final String description;
  final String specialistId;
}

/// Add or edit one service. The branch and the specialist are picked from what
/// the server returned, never typed as an id.
class _ServiceDialog extends StatefulWidget {
  const _ServiceDialog({
    required this.t,
    required this.venues,
    required this.specialists,
    this.from,
  });

  final Dash t;
  final List<BookingVenue> venues;
  final List<BookingSpecialist> specialists;
  final BookingService? from;

  @override
  State<_ServiceDialog> createState() => _ServiceDialogState();
}

class _ServiceDialogState extends State<_ServiceDialog> {
  late final TextEditingController _title = TextEditingController(
    text: widget.from?.title ?? '',
  );
  late final TextEditingController _price = TextEditingController(
    text: widget.from == null ? '' : '${widget.from!.priceFrom}',
  );
  late final TextEditingController _duration = TextEditingController(
    text: widget.from == null ? '' : '${widget.from!.durationMin}',
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.from?.description ?? '',
  );
  late String _venueId = widget.from?.venueId ?? widget.venues.first.id;
  late String _specialistId = widget.from?.specialistId ?? '';
  String? _problem;

  @override
  void dispose() {
    _title.dispose();
    _price.dispose();
    _duration.dispose();
    _description.dispose();
    super.dispose();
  }

  static String _latin(String s) {
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    var out = s;
    for (var i = 0; i < arabic.length; i++) {
      out = out.replaceAll(arabic[i], '$i');
    }
    return out;
  }

  void _save() {
    final title = _title.text.trim();
    final price = int.tryParse(_latin(_price.text.trim()));
    final duration = int.tryParse(_latin(_duration.text.trim()));
    if (title.isEmpty) {
      setState(() => _problem = 'اسم الخدمة مطلوب.');
      return;
    }
    if (price == null) {
      setState(() => _problem = 'السعر لازم رقم صحيح.');
      return;
    }
    if (duration == null) {
      setState(() => _problem = 'المدة لازم رقم بالدقايق.');
      return;
    }
    Navigator.of(context).pop(
      _ServiceDraft(
        venueId: _venueId,
        title: title,
        priceFrom: price,
        durationMin: duration,
        description: _description.text.trim(),
        specialistId: _specialistId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    Widget field(
      String label,
      TextEditingController c, {
      Key? key,
      int lines = 1,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        key: key,
        controller: c,
        maxLines: lines,
        style: t.p(13),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: t.p(11.5, FontWeight.w500, t.muted),
          isDense: true,
          filled: true,
          fillColor: t.field,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(2),
            borderSide: BorderSide(color: t.line),
          ),
        ),
      ),
    );
    Widget picker(
      String label,
      String value,
      List<(String, String)> options,
      ValueChanged<String?> onChanged,
      Key key,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<String>(
        key: key,
        initialValue: value.isEmpty ? null : value,
        style: t.p(13),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: t.p(11.5, FontWeight.w500, t.muted),
          isDense: true,
          filled: true,
          fillColor: t.field,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(2),
            borderSide: BorderSide(color: t.line),
          ),
        ),
        items: [
          for (final (id, name) in options)
            DropdownMenuItem(
              value: id,
              child: Text(name, style: t.p(13)),
            ),
        ],
        onChanged: onChanged,
      ),
    );
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: t.panel,
        title: Text(
          widget.from == null ? 'خدمة جديدة' : 'تعديل الخدمة',
          style: t.a(16),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              field(
                'اسم الخدمة',
                _title,
                key: const Key('service.field.title'),
              ),
              picker(
                'الفرع',
                _venueId,
                [for (final v in widget.venues) (v.id, v.name)],
                (v) => setState(() => _venueId = v ?? _venueId),
                const Key('service.field.venue'),
              ),
              picker(
                'الأخصائي',
                _specialistId,
                [
                  ('', 'بدون'),
                  for (final s in widget.specialists) (s.id, s.name),
                ],
                (s) => setState(() => _specialistId = s ?? ''),
                const Key('service.field.specialist'),
              ),
              field(
                'السعر يبدأ من',
                _price,
                key: const Key('service.field.price'),
              ),
              field(
                'المدة بالدقايق',
                _duration,
                key: const Key('service.field.minutes'),
              ),
              field(
                'الوصف',
                _description,
                key: const Key('service.field.description'),
                lines: 2,
              ),
              if (_problem != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    _problem!,
                    key: const Key('service.dialog.problem'),
                    style: t.p(11.5, FontWeight.w500, t.accent),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('إلغاء', style: t.p(12.5, FontWeight.w400, t.muted)),
          ),
          TextButton(
            key: const Key('service.save'),
            onPressed: _save,
            child: Text('حفظ', style: t.p(12.5, FontWeight.w600, t.accent)),
          ),
        ],
      ),
    );
  }
}

/// الأخصائيين: the people who take the bookings, over
/// `booking-admin/{appId}/specialists`. `rating` is the server's to decide, so
/// it is shown and never sent.
class DashSpecialistsAdminPage extends StatefulWidget {
  const DashSpecialistsAdminPage({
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
  final BookingAdminApi? api;

  @override
  State<DashSpecialistsAdminPage> createState() =>
      _DashSpecialistsAdminPageState();
}

class _DashSpecialistsAdminPageState extends State<DashSpecialistsAdminPage> {
  List<BookingSpecialist> _items = const [];
  List<BookingVenue> _venues = const [];
  List<BookingSpecialty> _specialties = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;
  String? _notice;

  BookingAdminApi? get _api => widget.api ?? bookingApiOf(widget.store);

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
      final items = await api.specialists(widget.app.id);
      final venues = await api.venues(widget.app.id);
      final specialties = await api.specialties(widget.app.id);
      if (!mounted) return;
      setState(() {
        _items = items;
        _venues = venues;
        _specialties = specialties;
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

  String _venueName(String id) {
    for (final v in _venues) {
      if (v.id == id) return v.name;
    }
    return orDash(id);
  }

  String _specialtyName(String id) {
    for (final s in _specialties) {
      if (s.id == id) return s.name;
    }
    return orDash(id);
  }

  Future<void> _add() async {
    final api = _api;
    if (api == null || _busy) return;
    if (_venues.isEmpty) {
      setState(() => _notice = 'زوّد فرع الأول، الأخصائي لازم يتربط بفرع.');
      return;
    }
    if (_specialties.isEmpty) {
      setState(() => _notice = 'زوّد تخصص الأول، الأخصائي لازم يتربط بتخصص.');
      return;
    }
    final draft = await showDialog<_SpecialistDraft>(
      context: context,
      builder: (ctx) => _SpecialistDialog(
        t: widget.t,
        venues: _venues,
        specialties: _specialties,
      ),
    );
    if (draft == null) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await api.createSpecialist(
        widget.app.id,
        name: draft.name,
        title: draft.title,
        venueId: draft.venueId,
        specialtyId: draft.specialtyId,
        yearsExperience: draft.yearsExperience,
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = friendlyApiMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(BookingSpecialist person) async {
    final api = _api;
    if (api == null || _busy) return;
    final draft = await showDialog<_SpecialistDraft>(
      context: context,
      builder: (ctx) => _SpecialistDialog(
        t: widget.t,
        venues: _venues,
        specialties: _specialties,
        from: person,
      ),
    );
    if (draft == null) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await api.updateSpecialist(
        widget.app.id,
        person.id,
        name: draft.name,
        title: draft.title,
        venueId: draft.venueId,
        specialtyId: draft.specialtyId,
        yearsExperience: draft.yearsExperience,
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = friendlyApiMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(BookingSpecialist person) async {
    final api = _api;
    if (api == null || _busy) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: widget.t.panel,
          title: Text('مسح الأخصائي', style: widget.t.a(16)),
          content: Text(
            'سيُحذف «${person.name}» من التطبيق.',
            style: widget.t.p(12.5, FontWeight.w400, widget.t.ink),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(
                'إلغاء',
                style: widget.t.p(12.5, FontWeight.w400, widget.t.muted),
              ),
            ),
            TextButton(
              key: const Key('specialist.delete.confirm'),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(
                'امسح',
                style: widget.t.p(12.5, FontWeight.w600, widget.t.accent),
              ),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await api.deleteSpecialist(widget.app.id, person.id);
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = friendlyApiMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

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
        onAction: _load,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text('الأخصائيين', style: t.a(19, FontWeight.w700)),
            const Spacer(),
            TextButton(
              key: const Key('specialist.add'),
              onPressed: _busy ? null : _add,
              child: Text('إضافة أخصائي', style: t.p(12.5, FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'الأخصائيون الذين يستقبلون الحجوزات، بفرعهم وتخصصهم، كما أعادهم السيرفر.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        if (_notice != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              _notice!,
              key: const Key('specialist.notice'),
              style: t.p(11.5, FontWeight.w500, t.ink),
            ),
          ),
        ],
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
              'لا يوجد أخصائيون على هذا التطبيق بعد.',
              style: t.p(11.5, FontWeight.w500, t.muted),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Column(
              children: [
                for (var i = 0; i < _items.length; i++)
                  _row(t, _items[i], last: i == _items.length - 1),
              ],
            ),
          ),
      ],
    );
  }

  Widget _row(Dash t, BookingSpecialist p, {required bool last}) {
    final facts = <String>[
      if (p.title.isNotEmpty) p.title,
      _venueName(p.venueId),
      _specialtyName(p.specialtyId),
      p.rating > 0
          ? '★ ${dashDigits(p.rating.toStringAsFixed(1))}'
          : 'بدون تقييم',
      '${dashDigits('${p.yearsExperience}')} سنة خبرة',
    ];
    return Container(
      key: Key('specialist.row.${p.id}'),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: t.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name.isEmpty ? '—' : p.name,
                  style: t.p(12.5, FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  facts.join(' · '),
                  style: t.p(11, FontWeight.w500, t.muted),
                ),
              ],
            ),
          ),
          TextButton(
            key: Key('specialist.edit.${p.id}'),
            onPressed: _busy ? null : () => _edit(p),
            child: Text('تعديل', style: t.p(11.5, FontWeight.w600)),
          ),
          TextButton(
            key: Key('specialist.delete.${p.id}'),
            onPressed: _busy ? null : () => _delete(p),
            child: Text('امسح', style: t.p(11.5, FontWeight.w600, t.accent)),
          ),
        ],
      ),
    );
  }
}

/// What the specialist dialog hands back.
class _SpecialistDraft {
  const _SpecialistDraft({
    required this.name,
    required this.title,
    required this.venueId,
    required this.specialtyId,
    required this.yearsExperience,
  });

  final String name;
  final String title;
  final String venueId;
  final String specialtyId;
  final int yearsExperience;
}

/// Add or edit one specialist. The branch and the specialty are picked from
/// what the server returned, never typed as an id.
class _SpecialistDialog extends StatefulWidget {
  const _SpecialistDialog({
    required this.t,
    required this.venues,
    required this.specialties,
    this.from,
  });

  final Dash t;
  final List<BookingVenue> venues;
  final List<BookingSpecialty> specialties;
  final BookingSpecialist? from;

  @override
  State<_SpecialistDialog> createState() => _SpecialistDialogState();
}

class _SpecialistDialogState extends State<_SpecialistDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.from?.name ?? '',
  );
  late final TextEditingController _title = TextEditingController(
    text: widget.from?.title ?? '',
  );
  late final TextEditingController _years = TextEditingController(
    text: widget.from == null ? '' : '${widget.from!.yearsExperience}',
  );
  late String _venueId = widget.from?.venueId ?? widget.venues.first.id;
  late String _specialtyId =
      widget.from?.specialtyId ?? widget.specialties.first.id;
  String? _problem;

  @override
  void dispose() {
    _name.dispose();
    _title.dispose();
    _years.dispose();
    super.dispose();
  }

  static String _latin(String s) {
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    var out = s;
    for (var i = 0; i < arabic.length; i++) {
      out = out.replaceAll(arabic[i], '$i');
    }
    return out;
  }

  void _save() {
    final name = _name.text.trim();
    final years = int.tryParse(_latin(_years.text.trim()));
    if (name.isEmpty) {
      setState(() => _problem = 'اسم الأخصائي مطلوب.');
      return;
    }
    if (years == null) {
      setState(() => _problem = 'سنين الخبرة لازم رقم صحيح.');
      return;
    }
    Navigator.of(context).pop(
      _SpecialistDraft(
        name: name,
        title: _title.text.trim(),
        venueId: _venueId,
        specialtyId: _specialtyId,
        yearsExperience: years,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    Widget field(String label, TextEditingController c, {Key? key}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        key: key,
        controller: c,
        style: t.p(13),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: t.p(11.5, FontWeight.w500, t.muted),
          isDense: true,
          filled: true,
          fillColor: t.field,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(2),
            borderSide: BorderSide(color: t.line),
          ),
        ),
      ),
    );
    Widget picker(
      String label,
      String value,
      List<(String, String)> options,
      ValueChanged<String?> onChanged,
      Key key,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<String>(
        key: key,
        initialValue: value.isEmpty ? null : value,
        style: t.p(13),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: t.p(11.5, FontWeight.w500, t.muted),
          isDense: true,
          filled: true,
          fillColor: t.field,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(2),
            borderSide: BorderSide(color: t.line),
          ),
        ),
        items: [
          for (final (id, name) in options)
            DropdownMenuItem(
              value: id,
              child: Text(name, style: t.p(13)),
            ),
        ],
        onChanged: onChanged,
      ),
    );
    final from = widget.from;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: t.panel,
        title: Text(
          from == null ? 'أخصائي جديد' : 'تعديل الأخصائي',
          style: t.a(16),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              field(
                'اسم الأخصائي',
                _name,
                key: const Key('specialist.field.name'),
              ),
              field('المسمى', _title, key: const Key('specialist.field.title')),
              picker(
                'الفرع',
                _venueId,
                [for (final v in widget.venues) (v.id, v.name)],
                (v) => setState(() => _venueId = v ?? _venueId),
                const Key('specialist.field.venue'),
              ),
              picker(
                'التخصص',
                _specialtyId,
                [for (final s in widget.specialties) (s.id, s.name)],
                (s) => setState(() => _specialtyId = s ?? _specialtyId),
                const Key('specialist.field.specialty'),
              ),
              field(
                'سنين الخبرة',
                _years,
                key: const Key('specialist.field.years'),
              ),
              if (from != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    from.rating > 0
                        ? 'التقييم ${dashDigits(from.rating.toStringAsFixed(1))} من السيرفر، ولا يُعدَّل من هنا.'
                        : 'لا يوجد تقييم بعد، والسيرفر هو من يحسبه.',
                    key: const Key('specialist.dialog.rating'),
                    style: t.p(11, FontWeight.w500, t.muted),
                  ),
                ),
              if (_problem != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    _problem!,
                    key: const Key('specialist.dialog.problem'),
                    style: t.p(11.5, FontWeight.w500, t.accent),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('إلغاء', style: t.p(12.5, FontWeight.w400, t.muted)),
          ),
          TextButton(
            key: const Key('specialist.save'),
            onPressed: _save,
            child: Text('حفظ', style: t.p(12.5, FontWeight.w600, t.accent)),
          ),
        ],
      ),
    );
  }
}

/// إعدادات الحجز: the owner's payment settings for the booking app, straight
/// from `booking-admin/{appId}/settings`. Nothing is shown as saved until the
/// server's answer comes back.
class DashBookingSettingsPage extends StatefulWidget {
  const DashBookingSettingsPage({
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
  final BookingAdminApi? api;

  @override
  State<DashBookingSettingsPage> createState() =>
      _DashBookingSettingsPageState();
}

class _DashBookingSettingsPageState extends State<DashBookingSettingsPage> {
  final _percent = TextEditingController();
  bool _loading = true;
  bool _busy = false;
  bool _depositEnabled = true;
  String? _error;
  String? _notice;

  BookingAdminApi? get _api => widget.api ?? bookingApiOf(widget.store);

  @override
  void initState() {
    super.initState();
    _percent.addListener(_onPercentChanged);
    _load();
  }

  void _onPercentChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _percent.removeListener(_onPercentChanged);
    _percent.dispose();
    super.dispose();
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
      final view = await api.settings(widget.app.id);
      if (!mounted) return;
      setState(() {
        _depositEnabled = view.depositEnabled;
        _percent.text = '${view.depositPercent}';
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

  int? get _percentValue {
    final value = int.tryParse(_percent.text.trim());
    if (value == null || value < 0 || value > 100) return null;
    return value;
  }

  Future<void> _save() async {
    final api = _api;
    final pct = _percentValue;
    if (api == null || _busy) return;
    if (pct == null) {
      setState(() => _notice = 'النسبة لازم تكون رقم من ٠ لـ ١٠٠.');
      return;
    }
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      final view = await api.saveSettings(
        widget.app.id,
        depositEnabled: _depositEnabled,
        depositPercent: pct,
      );
      if (!mounted) return;
      setState(() {
        _depositEnabled = view.depositEnabled;
        _percent.text = '${view.depositPercent}';
        _notice = 'تم الحفظ';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = friendlyApiMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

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
        onAction: _load,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('إعدادات الحجز', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'العربون الذي يطلبه التطبيق من العميل عند تأكيد الحجز.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
            color: t.panel,
            border: Border.all(color: t.line),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'اطلب عربون',
                            style: t.p(12.5, FontWeight.w600, t.ink),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'لما تقفله، الحجز بيتأكد من غير أي دفع والعميل بيدفع في المكان.',
                            style: t.p(11.5, FontWeight.w400, t.muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Switch(
                      key: const Key('booking.settings.deposit'),
                      value: _depositEnabled,
                      onChanged: _busy
                          ? null
                          : (v) => setState(() => _depositEnabled = v),
                    ),
                  ],
                ),
              ),
              Container(height: 1, color: t.line),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'نسبة العربون من سعر الخدمة',
                        style: t.p(12.5, FontWeight.w600, t.ink),
                      ),
                    ),
                    SizedBox(
                      width: 90,
                      child: TextField(
                        key: const Key('booking.settings.percent'),
                        controller: _percent,
                        enabled: _depositEnabled && !_busy,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: t.p(13),
                        decoration: InputDecoration(
                          hintText: '٢٥',
                          hintStyle: t.p(12.5, FontWeight.w400, t.muted),
                          suffixText: '٪',
                          suffixStyle: t.p(11.5, FontWeight.w500, t.muted),
                          isDense: true,
                          filled: true,
                          fillColor: t.field,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(2),
                            borderSide: BorderSide(color: t.line),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            TextButton(
              key: const Key('booking.settings.save'),
              onPressed: _busy ? null : _save,
              child: Text('حفظ', style: t.p(12.5, FontWeight.w600)),
            ),
          ],
        ),
        if (_notice != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              _notice!,
              key: const Key('booking.settings.notice'),
              style: t.p(11.5, FontWeight.w500, t.ink),
            ),
          ),
        ],
      ],
    );
  }
}

/// A customer as the owner's screens name him: the name the app knows, and
/// the number he signed up with. No number reads a dash, so the owner sees the
/// app has none rather than a gap; a person the server names nowhere is
/// «عميل» with nothing after it.
class _CustomerLabel {
  const _CustomerLabel(this.name, this.phone);

  final String name;
  final String phone;

  String get label => phone.isEmpty ? '$name · —' : '$name · $phone';
}

/// استفسارات الحجز: every customer's chat with the venue, straight from
/// `booking-admin/{appId}/chats`. The owner reads a thread and answers it; the
/// reply is only shown once the server's answer comes back.
class DashBookingChatsPage extends StatefulWidget {
  const DashBookingChatsPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
    this.api,
    this.ownerApi,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  /// A test's fake; a real build reads the app's own connection.
  final BookingAdminApi? api;

  /// Where the customer's name comes from. A test's fake, or the app's own
  /// connection; without it the account id stays on screen.
  final OwnerAdminApi? ownerApi;

  @override
  State<DashBookingChatsPage> createState() => _DashBookingChatsPageState();
}

class _DashBookingChatsPageState extends State<DashBookingChatsPage> {
  final _reply = TextEditingController();
  List<BookingChatSummary> _chats = const [];
  List<BookingChatMessage> _thread = const [];
  Map<String, _CustomerLabel> _names = const {};
  String? _openUserId;
  bool _loading = true;
  bool _busy = false;
  String? _error;
  String? _notice;

  BookingAdminApi? get _api => widget.api ?? bookingApiOf(widget.store);

  @override
  void initState() {
    super.initState();
    _reply.addListener(_onReplyChanged);
    _load();
  }

  void _onReplyChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _reply.removeListener(_onReplyChanged);
    _reply.dispose();
    super.dispose();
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
      final chats = await api.chats(widget.app.id);
      final names = await _customerNames();
      if (!mounted) return;
      setState(() {
        _chats = chats;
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

  /// The account id arrives with the chat; the customers list is where a name
  /// and a number come from, and the bookings are the second place: whoever
  /// wrote to the app booked with it, and the booking carries their name and
  /// phone even when the accounts list has no row for them. A person the
  /// server names nowhere reads «عميل», never the raw `au_…` id on the owner's
  /// screen; a customer with no number reads a dash after the name, never a
  /// gap.
  Future<Map<String, _CustomerLabel>> _customerNames() async {
    final api = widget.ownerApi ?? ownerApiOf(widget.store);
    if (api == null) return const {};
    final names = <String, _CustomerLabel>{};
    // The customers list belongs to the accounts feature; an app without it
    // has no endpoint to ask, so only the bookings can answer.
    if (appHasCustomers(widget.app)) {
      try {
        final page = await api.customers(widget.app.id, size: 100);
        for (final c in page.items) {
          if (c.userId.isNotEmpty) {
            names[c.userId] = _CustomerLabel(c.name, c.phone);
          }
        }
      } catch (_) {
        // Fall through to the bookings.
      }
    }
    try {
      final page = await api.bookings(widget.app.id, page: 0, size: 100);
      for (final b in page.items) {
        final name = b.customerName.trim();
        if (b.customerId.isNotEmpty && name.isNotEmpty) {
          names.putIfAbsent(
            b.customerId,
            () => _CustomerLabel(name, b.customerPhone.trim()),
          );
        }
      }
    } catch (_) {
      // The customers list, when it answered, is enough.
    }
    return names;
  }

  /// The customer's name, else a plain word: the account id is the server's
  /// business, not the owner's.
  String _nameOf(String userId) => _names[userId]?.name ?? 'عميل';

  /// What a row shows: the name and the number, with a dash when the app has
  /// no number for him. A person the server names nowhere stays «عميل».
  String _labelOf(String userId) => _names[userId]?.label ?? 'عميل';

  Future<void> _open(BookingChatSummary chat) async {
    final api = _api;
    if (api == null) return;
    setState(() {
      _openUserId = chat.userId;
      _thread = const [];
      _notice = null;
    });
    try {
      final thread = await api.chatThread(widget.app.id, chat.userId);
      if (!mounted) return;
      setState(() => _thread = thread);
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = friendlyApiMessage(e));
    }
  }

  Future<void> _send() async {
    final api = _api;
    final userId = _openUserId;
    final text = _reply.text.trim();
    if (api == null || userId == null || text.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      final sent = await api.sendChatMessage(widget.app.id, userId, text: text);
      if (!mounted) return;
      _reply.clear();
      setState(() => _thread = [..._thread, sent]);
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = friendlyApiMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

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
        onAction: _load,
      );
    }
    final open = _openUserId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('استفسارات الحجز', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'كل محادثة بين عميل وصاحب النشاط. تفتح المحادثة وترد من هنا.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        const SizedBox(height: 14),
        if (_chats.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              'لا توجد استفسارات على هذا التطبيق بعد.',
              style: t.p(11.5, FontWeight.w500, t.muted),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Column(
              children: [
                for (var i = 0; i < _chats.length; i++)
                  _chatRow(t, _chats[i], last: i == _chats.length - 1),
              ],
            ),
          ),
        if (open != null) ...[
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  child: Text(
                    'المحادثة مع ${_nameOf(open)}',
                    style: t.p(12.5, FontWeight.w600, t.ink),
                  ),
                ),
                Container(height: 1, color: t.line),
                if (_thread.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      'لا توجد رسائل في هذه المحادثة.',
                      style: t.p(11.5, FontWeight.w500, t.muted),
                    ),
                  )
                else
                  for (final m in _thread)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.fromUser ? 'العميل' : 'النشاط',
                                  style: t.p(11, FontWeight.w600, t.muted),
                                ),
                                const SizedBox(height: 2),
                                Text(m.text, style: t.p(12.5, FontWeight.w500)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            m.timeLabel,
                            style: t.p(11, FontWeight.w500, t.muted),
                          ),
                        ],
                      ),
                    ),
                Container(height: 1, color: t.line),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const Key('booking.chat.reply'),
                          controller: _reply,
                          style: t.p(13),
                          decoration: InputDecoration(
                            hintText: 'اكتب ردك للعميل',
                            hintStyle: t.p(12.5, FontWeight.w400, t.muted),
                            isDense: true,
                            filled: true,
                            fillColor: t.field,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(2),
                              borderSide: BorderSide(color: t.line),
                            ),
                          ),
                          onSubmitted: (_) => _send(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      TextButton(
                        key: const Key('booking.chat.send'),
                        onPressed: _busy || _reply.text.trim().isEmpty
                            ? null
                            : _send,
                        child: Text('ابعت', style: t.p(12.5, FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        if (_notice != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              _notice!,
              key: const Key('booking.chat.notice'),
              style: t.p(11.5, FontWeight.w500, t.ink),
            ),
          ),
        ],
      ],
    );
  }

  Widget _chatRow(Dash t, BookingChatSummary chat, {required bool last}) =>
      Container(
        key: Key('booking.chat.row.${chat.userId}'),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        decoration: BoxDecoration(
          border: last ? null : Border(bottom: BorderSide(color: t.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_labelOf(chat.userId), style: t.p(12.5, FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                    chat.lastText.isEmpty ? 'لا توجد رسائل' : chat.lastText,
                    style: t.p(11.5, FontWeight.w400, t.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(chat.lastTime, style: t.p(11, FontWeight.w500, t.muted)),
            const SizedBox(width: 6),
            TextButton(
              key: Key('booking.chat.open.${chat.userId}'),
              onPressed: () => _open(chat),
              child: Text('افتح', style: t.p(11.5, FontWeight.w600)),
            ),
          ],
        ),
      );
}

/// تذكيرات الحجز: each customer's reminder switches, straight from
/// `booking-admin/{appId}/reminders`. Every toggle is written on its own.
class DashBookingRemindersPage extends StatefulWidget {
  const DashBookingRemindersPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
    this.api,
    this.ownerApi,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  /// A test's fake; a real build reads the app's own connection.
  final BookingAdminApi? api;

  /// Where the customer's name comes from. A test's fake, or the app's own
  /// connection; without it the account id stays on screen.
  final OwnerAdminApi? ownerApi;

  @override
  State<DashBookingRemindersPage> createState() =>
      _DashBookingRemindersPageState();
}

class _DashBookingRemindersPageState extends State<DashBookingRemindersPage> {
  List<BookingReminderPrefs> _items = const [];
  Map<String, _CustomerLabel> _names = const {};
  bool _loading = true;
  bool _busy = false;
  String? _error;
  String? _notice;

  BookingAdminApi? get _api => widget.api ?? bookingApiOf(widget.store);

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
      final items = await api.reminders(widget.app.id);
      final names = await _customerNames();
      if (!mounted) return;
      setState(() {
        _items = items;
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

  /// The account id arrives with the prefs; the customers list is where a name
  /// and a number come from, and the bookings are the second place, so a
  /// customer the accounts list does not carry still reads as a person.
  /// Unnamed stays «عميل», never the raw `au_…` id; a customer with no number
  /// reads a dash after the name, never a gap.
  Future<Map<String, _CustomerLabel>> _customerNames() async {
    final api = widget.ownerApi ?? ownerApiOf(widget.store);
    if (api == null) return const {};
    final names = <String, _CustomerLabel>{};
    if (appHasCustomers(widget.app)) {
      try {
        final page = await api.customers(widget.app.id, size: 100);
        for (final c in page.items) {
          if (c.userId.isNotEmpty) {
            names[c.userId] = _CustomerLabel(c.name, c.phone);
          }
        }
      } catch (_) {
        // Fall through to the bookings.
      }
    }
    try {
      final page = await api.bookings(widget.app.id, page: 0, size: 100);
      for (final b in page.items) {
        final name = b.customerName.trim();
        if (b.customerId.isNotEmpty && name.isNotEmpty) {
          names.putIfAbsent(
            b.customerId,
            () => _CustomerLabel(name, b.customerPhone.trim()),
          );
        }
      }
    } catch (_) {
      // The customers list, when it answered, is enough.
    }
    return names;
  }

  /// What a row shows: the name and the number, with a dash when the app has
  /// no number for him. A person the server names nowhere stays «عميل».
  String _labelOf(String userId) => _names[userId]?.label ?? 'عميل';

  Future<void> _save(
    BookingReminderPrefs item, {
    bool? dayBefore,
    bool? twoHours,
    bool? travelAlert,
  }) async {
    final api = _api;
    if (api == null || _busy) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      final saved = await api.saveReminder(
        widget.app.id,
        item.userId,
        dayBefore: dayBefore,
        twoHours: twoHours,
        travelAlert: travelAlert,
      );
      if (!mounted) return;
      setState(() {
        _items = [
          for (final it in _items) it.userId == saved.userId ? saved : it,
        ];
        _notice = 'تم الحفظ';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = friendlyApiMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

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
        onAction: _load,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('تذكيرات الحجز', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'التذكيرات التي فعّلها كل عميل لحجوزاته.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        const SizedBox(height: 14),
        if (_items.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              'لا توجد تذكيرات على هذا التطبيق بعد.',
              style: t.p(11.5, FontWeight.w500, t.muted),
            ),
          )
        else
          for (final item in _items)
            Container(
              key: Key('booking.reminders.row.${item.userId}'),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: t.panel,
                border: Border.all(color: t.line),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                    child: Text(
                      _labelOf(item.userId),
                      style: t.p(12.5, FontWeight.w600),
                    ),
                  ),
                  Container(height: 1, color: t.line),
                  _switchRow(
                    t,
                    item,
                    'قبل الموعد بيوم',
                    item.dayBefore,
                    (v) => _save(item, dayBefore: v),
                  ),
                  Container(height: 1, color: t.line),
                  _switchRow(
                    t,
                    item,
                    'قبل الموعد بساعتين',
                    item.twoHours,
                    (v) => _save(item, twoHours: v),
                  ),
                  Container(height: 1, color: t.line),
                  _switchRow(
                    t,
                    item,
                    'تنبيه وقت التحرك',
                    item.travelAlert,
                    (v) => _save(item, travelAlert: v),
                  ),
                ],
              ),
            ),
        if (_notice != null) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              _notice!,
              key: const Key('booking.reminders.notice'),
              style: t.p(11.5, FontWeight.w500, t.ink),
            ),
          ),
        ],
      ],
    );
  }

  Widget _switchRow(
    Dash t,
    BookingReminderPrefs item,
    String label,
    bool value,
    void Function(bool) onChanged,
  ) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
    child: Row(
      children: [
        Expanded(child: Text(label, style: t.p(12, FontWeight.w500, t.ink))),
        Switch(value: value, onChanged: _busy ? null : onChanged),
      ],
    ),
  );
}
