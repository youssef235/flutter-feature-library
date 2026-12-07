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
                  ClipRRect(
                    borderRadius: BorderRadius.circular(MidnightRadius.image),
                    child: ContentImage(
                      imageUrl: item.imageUrl,
                      iconKey: item.iconKey ?? 'ui_grid',
                      color: Midnight.imgBg,
                      width: 76,
                      height: 76,
                      iconSize: 22,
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
                        color: Midnight.tint,
                        shape: BoxShape.circle,
                        border: Border.all(color: Midnight.line),
                      ),
                      child: BannaIcon(
                        'ui_plus',
                        size: 15,
                        color: Midnight.brandText,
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
