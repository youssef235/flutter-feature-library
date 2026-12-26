import 'package:material_ui/material_ui.dart';

import 'apps_api.dart';
import 'apps_store.dart';

/// "الإشعارات المُرسلة": what this app's owner has already sent, newest
/// first, read from the app's own store-admin route one page at a time.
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
  List<SentNotification> _items = const [];
  bool _loading = true;
  bool _loadingMore = false;
  int _total = 0;
  int _nextPage = 1;
  String? _error;
  String? _moreError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _moreError = null;
      _items = const [];
      _total = 0;
      _nextPage = 1;
    });
    try {
      final page = await widget.store.sentNotifications(widget.appId);
      if (!mounted) return;
      setState(() {
        _items = page.items;
        _total = page.total;
        _loading = false;
      });
    } on AppsFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  /// The next page from the server, appended under what is already shown.
  Future<void> _loadMore() async {
    if (_loadingMore) return;
    setState(() {
      _loadingMore = true;
      _moreError = null;
    });
    try {
      final page = await widget.store.sentNotifications(
        widget.appId,
        page: _nextPage,
      );
      if (!mounted) return;
      setState(() {
        _items = [..._items, ...page.items];
        _total = page.total;
        _nextPage += 1;
        _loadingMore = false;
      });
    } on AppsFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingMore = false;
        _moreError = e.message;
      });
    }
  }

  static String _when(DateTime d) {
    final local = d.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  Widget _footer() {
    if (_items.length >= _total) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_moreError != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _moreError!,
              key: const Key('sent.more.error'),
              style: const TextStyle(fontSize: 11.5),
            ),
          ),
        Text(
          'عرض ${_items.length} من $_total',
          key: const Key('sent.count'),
          style: const TextStyle(fontSize: 11),
        ),
        TextButton(
          key: const Key('sent.more'),
          onPressed: _loadingMore ? null : _loadMore,
          child: _loadingMore
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('عرض المزيد'),
        ),
      ],
    );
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
                    child: const Text('جرّب مجددًا'),
                  ),
                ],
              )
            : _loading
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
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ConstrainedBox(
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
                              Text(
                                n.body,
                                style: const TextStyle(fontSize: 12.5),
                              ),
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
                  _footer(),
                ],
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
