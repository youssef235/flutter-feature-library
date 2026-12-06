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
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (item.badge != null) ...[
                          Text(
                            item.badge!,
                            style: MidnightType.label.copyWith(
                              color: Midnight.accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                        ],
                        Text(
                          item.name,
                          style: MidnightType.bodyStrong.copyWith(
                            fontSize: 13,
                            color: Midnight.ink,
                          ),
                        ),
                        if (description.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            description,
                            style: MidnightType.body.copyWith(
                              fontSize: 10.5,
                              color: Midnight.muted,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    catalogPrice(item.price),
                    style: MidnightType.bodyStrong.copyWith(
                      color: Midnight.ink,
                      fontFeatures: MidnightType.tabular,
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: item.imageUrl == null
                        ? DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(color: Midnight.line),
                            ),
                          )
                        : ColoredBox(
                            color: Midnight.placeholder,
                            child: ContentImage(
                              imageUrl: item.imageUrl,
                              iconKey: item.iconKey,
                              color: Midnight.muted,
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(color: Midnight.line),
                    ),
                    child: Icon(Icons.add, size: 16, color: Midnight.ink),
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
