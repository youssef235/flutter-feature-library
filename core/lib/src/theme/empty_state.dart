import 'package:material_ui/material_ui.dart';

import 'midnight.dart';

/// Shown where a list has nothing to show yet: an icon and a short line,
/// instead of a blank area.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.message,
    this.icon = Icons.inbox_outlined,
    super.key,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: Midnight.muted),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: Midnight.muted, fontSize: 14, height: 1.5),
          ),
        ],
      ),
    ),
  );
}
