import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../notifications_strings.dart';
import '../cubit/notifications_cubit.dart';

/// Owner side of the inbox: write one notification into the loaded user's
/// list (`POST /api/v1/notifications/{userId}`).
///
/// Returns true when the entry was stored, null when the dialog was
/// dismissed. Pure UI (rule 12): the cubit does the call.
Future<bool?> showSendNotificationDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (_) => BlocProvider.value(
      value: context.read<NotificationsCubit>(),
      child: const SendNotificationDialog(),
    ),
  );
}

class SendNotificationDialog extends StatefulWidget {
  const SendNotificationDialog({super.key});

  @override
  State<SendNotificationDialog> createState() => _SendNotificationDialogState();
}

class _SendNotificationDialogState extends State<SendNotificationDialog> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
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
    final sent = await context.read<NotificationsCubit>().send(
      title: _title.text.trim(),
      body: _body.text.trim(),
    );
    if (!mounted) return;
    if (sent == null) {
      setState(() {
        _sending = false;
        _error = NotificationsStrings.forAppLanguage.sendFailed;
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final t = NotificationsStrings.forAppLanguage;
    return Directionality(
      textDirection: AppMoney.language.isArabic
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: AlertDialog(
        title: Text(t.sendTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('send-notification.title'),
              controller: _title,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: t.sendSubject),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              key: const Key('send-notification.body'),
              controller: _body,
              onChanged: (_) => setState(() {}),
              maxLines: 3,
              decoration: InputDecoration(labelText: t.sendBody),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _error!,
                key: const Key('send-notification.error'),
                style: TextStyle(color: Midnight.danger),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: _sending ? null : () => Navigator.of(context).pop(),
            child: Text(t.cancel),
          ),
          FilledButton(
            key: const Key('send-notification.submit'),
            onPressed: _valid && !_sending ? _send : null,
            child: Text(_sending ? t.sending : t.send),
          ),
        ],
      ),
    );
  }
}
