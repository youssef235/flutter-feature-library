import 'package:material_ui/material_ui.dart';

import 'apps_api.dart';
import 'apps_store.dart';

/// "الإشعارات المُرسلة": what this app's owner has already sent, newest
/// first, read from the app's own store-admin route.
class SentNotificationsDialog extends StatefulWidget {
  const SentNotificationsDialog({
    super.key,
    required this.store,
    required this.appId,
  });

  final AppsStore store;
  final String appId;

  @override
  State<SentNotificationsDialog> createState() =>
      _SentNotificationsDialogState();
}

class _SentNotificationsDialogState extends State<SentNotificationsDialog> {
  List<SentNotification>? _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _items = null;
      _error = null;
    });
    try {
      final items = await widget.store.sentNotifications(widget.appId);
      if (!mounted) return;
      setState(() => _items = items);
    } on AppsFailure catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  static String _when(DateTime d) {
    final local = d.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return AlertDialog(
      title: const Text('الإشعارات المُرسلة'),
      content: SizedBox(
        width: 420,
        child: _error != null
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _error!,
                    key: const Key('sent.error'),
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    key: const Key('sent.retry'),
                    onPressed: _load,
                    child: const Text('جرّب تاني'),
                  ),
                ],
              )
            : items == null
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Center(child: CircularProgressIndicator()),
              )
            : items.isEmpty
            ? const Text(
                'مفيش إشعارات اتبعتت من التطبيق ده لسه.',
                key: Key('sent.empty'),
                style: TextStyle(fontSize: 13),
              )
            : ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: ListView.separated(
                  key: const Key('sent.list'),
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(height: 18),
                  itemBuilder: (_, i) {
                    final n = items[i];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          n.title,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (n.body.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(n.body, style: const TextStyle(fontSize: 12.5)),
                        ],
                        if (n.createdAt != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            _when(n.createdAt!),
                            style: const TextStyle(fontSize: 11),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
      ),
      actions: [
        TextButton(
          key: const Key('sent.close'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('تمام'),
        ),
      ],
    );
  }
}
