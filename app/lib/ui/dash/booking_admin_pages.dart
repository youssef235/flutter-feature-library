import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../booking_admin_api.dart';
import 'shell.dart';
import 'store_pages.dart' show StoreMessage;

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
        _error = 'مفيش اتصال بالسيرفر من الشاشة دي.';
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
          'هيتشال «$name» من التطبيق. لو عليه خدمات، السيرفر هيرفض.',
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
      return StoreMessage(t: t, text: error, action: 'جرّب تاني', onAction: _load);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('التخصصات', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'التخصصات اللي التطبيق بيعرضها، زي ما السيرفر رجّعها.',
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
              'مفيش تخصصات على التطبيق ده لسه.',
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
        Text(dashDigits('${item.position}'), style: t.p(11, FontWeight.w500, t.muted)),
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
