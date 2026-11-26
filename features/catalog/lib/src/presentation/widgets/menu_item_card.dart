import 'package:material_ui/material_ui.dart';

import '../../domain/entities/menu.dart';

/// One dish row in the menu list (design r2): name, optional badge,
/// description, price. Pure UI (rule 12).
class MenuItemCard extends StatelessWidget {
  const MenuItemCard({super.key, required this.item, required this.onTap});

  final MenuItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        key: Key('catalog.item.${item.id}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(item.name, style: theme.textTheme.titleMedium)),
                  if (item.badge != null)
                    Text(item.badge!, style: theme.textTheme.labelSmall),
                ],
              ),
              const SizedBox(height: 4),
              Text(item.description,
                  style: theme.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 8),
              Text('${item.price.toStringAsFixed(0)} ج',
                  style: theme.textTheme.titleSmall),
            ],
          ),
        ),
      ),
    );
  }
}
