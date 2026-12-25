import 'package:material_ui/material_ui.dart';

import 'store_admin_strings.dart';

/// "12:34 م" — Latin digits, like the dashboard numbers, so the time reads at
/// a glance next to them.
String clockLabel(DateTime t, StoreAdminStrings s) {
  final h24 = t.hour;
  final h = h24 % 12 == 0 ? 12 : h24 % 12;
  final m = t.minute.toString().padLeft(2, '0');
  final suffix = h24 < 12 ? s.am : s.pm;
  return '$h:$m $suffix';
}

/// The dashboard's app bar title: which store this is, and how fresh the
/// numbers below it are.
class StoreAdminHeader extends StatelessWidget {
  const StoreAdminHeader({
    super.key,
    required this.storeName,
    this.loadedAt,
    this.onRefresh,
  });

  /// The app's own name, so an owner with several stores knows which one.
  final String storeName;

  /// When the lists were last read; hidden until the first load lands.
  final DateTime? loadedAt;

  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = StoreAdminStrings.forAppLanguage;
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.storefront_outlined,
            size: 20,
            color: scheme.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                storeName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0E1220),
                ),
              ),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      s.manageStore,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5A647C),
                      ),
                    ),
                  ),
                  if (loadedAt != null) ...[
                    const Text(
                      ' · ',
                      style: TextStyle(fontSize: 11, color: Color(0xFF8A93A8)),
                    ),
                    Flexible(
                      child: Text(
                        s.lastUpdated(clockLabel(loadedAt!, s)),
                        key: const Key('admin.last-updated'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF8A93A8),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (onRefresh != null)
          IconButton(
            key: const Key('admin.refresh'),
            tooltip: s.refreshNumbers,
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded, size: 20),
          ),
      ],
    );
  }
}
