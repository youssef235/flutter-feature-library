import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/menu.dart';
import 'catalog_format.dart';

/// One dish row (Atelier, restaurant type): name, description, price, a
/// 64px photo only when the dish has one, and a 30px outline square with
/// "+". Rows are separated by a hairline, never boxed in a card.
class MenuItemCard extends StatelessWidget {
  const MenuItemCard({super.key, required this.item, required this.onTap});

  final MenuItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final description = item.description.trim();
    return GestureDetector(
      key: Key('catalog.item.${item.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  DishMedia(item: item, width: 76, height: 76),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: MidnightType.cardName.copyWith(
                            color: Midnight.ink,
                          ),
                        ),
                        if (description.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            description,
                            style: MidnightType.meta.copyWith(
                              color: Midnight.muted,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: 5),
                        Text(
                          catalogPrice(item.price),
                          style: MidnightType.price.copyWith(
                            color: Midnight.action,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    key: Key('catalog.rowadd.${item.id}'),
                    onTap: onTap,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Midnight.action.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Midnight.action.withValues(alpha: 0.35),
                        ),
                      ),
                      child: AppIcon(
                        'ui_plus',
                        size: 15,
                        color: Midnight.action,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(height: 1, color: Midnight.line),
          ],
        ),
      ),
    );
  }
}
