import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../store_admin_api.dart';
import '../pui.dart';
import 'shell.dart';
import 'store_pages.dart';

/// صفحة الدعم: every customer conversation on the right of the list, and the
/// owner's answer written into it. A customer message is never left without an
/// answer in front of the owner: the list is the whole inbox of the app.
class DashSupportInboxPage extends StatefulWidget {
  const DashSupportInboxPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  @override
  State<DashSupportInboxPage> createState() => _DashSupportInboxPageState();
}

class _DashSupportInboxPageState extends State<DashSupportInboxPage> {
  final _reply = TextEditingController();

  List<SupportThreadView> _threads = const [];
  SupportThreadView? _open;
  bool _loading = true;
  bool _sending = false;
  String? _error;
  String? _formError;

  StoreAdminApi? get _api => adminApiOf(widget.store);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _reply.dispose();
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
      final threads = await api.supportThreads(widget.app.id);
      if (!mounted) return;
      setState(() {
        _threads = threads;
        _loading = false;
        final open = _open;
        if (open != null) {
          for (final t in threads) {
            if (t.userId == open.userId) {
              _open = t;
              break;
            }
          }
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = storeErrorMessage(e);
      });
    }
  }

  void _select(SupportThreadView thread) {
    setState(() {
      _open = thread;
      _formError = null;
      _reply.clear();
    });
  }

  Future<void> _send() async {
    final api = _api;
    final open = _open;
    if (api == null || open == null || _sending) return;
    final body = _reply.text.trim();
    if (body.isEmpty) {
      setState(() => _formError = 'اكتب الرد الأول.');
      return;
    }
    setState(() {
      _sending = true;
      _formError = null;
    });
    try {
      final thread = await api.supportReply(widget.app.id, open.userId, body);
      if (!mounted) return;
      _reply.clear();
      setState(() {
        _sending = false;
        _open = thread;
      });
      await _load();
      if (!mounted) return;
      storeSnack(context, 'الرد وصل لـ ${open.name}', ok: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      storeSnack(context, storeErrorMessage(e));
    }
  }

  /// Deletes the open conversation. The server's answer decides what the page
  /// says: the inbox is reloaded first, and a thread that is still there is
  /// reported as not deleted, never as done.
  Future<void> _delete() async {
    final api = _api;
    final open = _open;
    if (api == null || open == null || _sending) return;
    final yes = await storeConfirm(
      context,
      title: 'حذف محادثة ${open.name}؟',
      confirm: 'حذف',
    );
    if (!yes || !mounted) return;
    setState(() {
      _sending = true;
      _formError = null;
    });
    try {
      await api.supportDeleteThread(widget.app.id, open.userId);
      if (!mounted) return;
      setState(() {
        _sending = false;
        _open = null;
      });
      await _load();
      if (!mounted) return;
      final still = _threads.any((x) => x.userId == open.userId);
      storeSnack(
        context,
        still ? 'المحادثة لسه موجودة، متحذفتش' : 'تم حذف المحادثة',
        ok: !still,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      storeSnack(context, storeErrorMessage(e));
    }
  }

  static String _when(DateTime? d) {
    if (d == null) return '—';
    final l = d.toLocal();
    String two(int v) => v < 10 ? '0$v' : '$v';
    return dashDigits(
      '${l.year}/${two(l.month)}/${two(l.day)} ${two(l.hour)}:${two(l.minute)}',
    );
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
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: t.panel,
          border: Border.all(color: const Color(0xFF8C1D18)),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Column(
          children: [
            Text(
              _error!,
              key: const Key('support.error'),
              style: t.p(12.5, FontWeight.w400, const Color(0xFF8C1D18)),
            ),
            const SizedBox(height: 12),
            PuiButton(label: 'جرّب تاني', onPressed: _load, ghost: true),
          ],
        ),
      );
    }
    if (_threads.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: t.panel,
          border: Border.all(color: t.line),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('مفيش رسايل دعم لسه', key: const Key('support.empty'), style: t.a(15)),
            const SizedBox(height: 8),
            Text(
              'أول ما عميل يبعت رسالة من شاشة الدعم في التطبيق، هتلاقيها هنا '
              'وترد عليها من نفس الصفحة.',
              style: t.p(12, FontWeight.w400, t.muted),
            ),
          ],
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 300, child: _list(t)),
        const SizedBox(width: 16),
        Expanded(child: _conversation(t)),
      ],
    );
  }

  Widget _list(Dash t) => Container(
    key: const Key('support.list'),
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
          alignment: AlignmentDirectional.centerStart,
          decoration: BoxDecoration(
            color: t.field,
            border: Border(bottom: BorderSide(color: t.line)),
          ),
          child: Text(
            '${dashDigits('${_threads.length}')} محادثة',
            style: t.p(11.5, FontWeight.w600, t.muted),
          ),
        ),
        for (final thread in _threads)
          InkWell(
            key: Key('support.thread.${thread.userId}'),
            onTap: () => _select(thread),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: _open?.userId == thread.userId ? t.shade : null,
                border: Border(bottom: BorderSide(color: t.line)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          thread.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.p(12.5, FontWeight.w600, t.ink),
                        ),
                      ),
                      Text(
                        _when(thread.lastAt),
                        style: t.p(10, FontWeight.w400, t.muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    thread.lastBody,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.p(11, FontWeight.w400, t.muted),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );

  Widget _conversation(Dash t) {
    final open = _open;
    if (open == null) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: t.panel,
          border: Border.all(color: t.line),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Text(
          'اختار محادثة من القائمة عشان تشوف الرسايل وترد.',
          key: const Key('support.pick'),
          style: t.p(12, FontWeight.w400, t.muted),
        ),
      );
    }
    return Container(
      key: const Key('support.conversation'),
      decoration: BoxDecoration(
        color: t.panel,
        border: Border.all(color: t.line),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: t.line)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(open.name, style: t.a(15)),
                ),
                Text(
                  '${dashDigits('${open.count}')} رسالة',
                  style: t.p(11, FontWeight.w400, t.muted),
                ),
                const SizedBox(width: 10),
                TextButton(
                  onPressed: _sending ? null : _delete,
                  key: const Key('support.delete'),
                  child: Text('حذف المحادثة', style: t.p(12, FontWeight.w600)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final bubble in open.messages)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Align(
                      alignment: bubble.fromAgent
                          ? AlignmentDirectional.centerStart
                          : AlignmentDirectional.centerEnd,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 420),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: bubble.fromAgent ? t.shade : t.field,
                          border: Border.all(color: t.line),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bubble.fromAgent ? 'إنت' : 'العميل',
                              style: t.p(10, FontWeight.w600, t.muted),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              bubble.body,
                              style: t.p(12.5, FontWeight.w400, t.ink),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _when(bubble.at),
                              style: t.p(9.5, FontWeight.w400, t.muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                StoreField(
                  t: t,
                  label: 'ردك',
                  controller: _reply,
                  multiline: true,
                  error: _formError,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    PuiButton(
                      label: 'إرسال الرد',
                      onPressed: _sending ? null : _send,
                      loading: _sending,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'بيوصل للعميل في شاشة الدعم جوّه التطبيق.',
                        style: t.p(11, FontWeight.w400, t.muted),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
