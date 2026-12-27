import 'package:material_ui/material_ui.dart';

import 'apps_store.dart';
import 'soft_field.dart';

/// "إرسال إشعار" for an app's customers: a title and a text, to everyone, or
/// to one customer when the owner types that customer's id. Shows how many
/// customers got it, from the server's answer.
class BroadcastDialog extends StatefulWidget {
  const BroadcastDialog({super.key, required this.store, required this.appId});

  final AppsStore store;
  final String appId;

  @override
  State<BroadcastDialog> createState() => _BroadcastDialogState();
}

class _BroadcastDialogState extends State<BroadcastDialog> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _customer = TextEditingController();
  bool _sending = false;
  String? _error;
  int? _count;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _customer.dispose();
    super.dispose();
  }

  bool get _valid =>
      _title.text.trim().isNotEmpty && _body.text.trim().isNotEmpty;

  Future<void> _send() async {
    if (!_valid || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final n = await widget.store.sendNotification(
        widget.appId,
        title: _title.text.trim(),
        body: _body.text.trim(),
        customerId: _customer.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _sending = false;
        _count = n;
      });
    } on AppsFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = e.message;
      });
    }
  }

  InputDecoration _dec(String label, {String? hint}) => InputDecoration(
    labelText: label,
    hintText: hint,
    isDense: true,
    border: softFieldBorder,
    enabledBorder: softFieldBorder,
  );

  @override
  Widget build(BuildContext context) {
    final done = _count != null;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Text('إرسال إشعار'),
        content: done
            ? Text(
                _count == 0
                    ? 'لم يُرسل إلى أحد: لا يوجد عملاء مسجّلون بعد.'
                    : 'اتبعت لـ $_count عميل.',
                key: const Key('broadcast.result'),
              )
            : SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      key: const Key('broadcast.title'),
                      controller: _title,
                      onChanged: (_) => setState(() {}),
                      decoration: _dec('العنوان'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      key: const Key('broadcast.body'),
                      controller: _body,
                      onChanged: (_) => setState(() {}),
                      maxLines: 3,
                      decoration: _dec('النص'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      key: const Key('broadcast.customer'),
                      controller: _customer,
                      decoration: _dec(
                        'رقم عميل معين (اختياري)',
                        hint: 'اتركه فارغًا ليصل إلى كل العملاء',
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _error!,
                        key: const Key('broadcast.error'),
                        style: const TextStyle(color: Color(0xFFB3261E)),
                      ),
                    ],
                  ],
                ),
              ),
        actions: [
          TextButton(
            key: const Key('broadcast.close'),
            onPressed: _sending ? null : () => Navigator.of(context).pop(),
            child: Text(done ? 'تمام' : 'إلغاء'),
          ),
          if (!done)
            FilledButton(
              key: const Key('broadcast.submit'),
              onPressed: _valid && !_sending ? _send : null,
              child: Text(_sending ? 'بيتبعت…' : 'ابعت'),
            ),
        ],
      ),
    );
  }
}
