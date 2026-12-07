import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/menu.dart';

/// The sticky category rail (Atelier, restaurant type): text only, 12px,
/// the active one underlined in the accent. No chips, no fills.
class CategoryTabs extends StatelessWidget {
  const CategoryTabs({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
    this.inset = 20,
  });

  final List<MenuCategory> categories;
  final String? selectedId;
  final ValueChanged<String> onSelected;
  final double inset;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: inset),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 20),
        itemBuilder: (context, index) {
          final category = categories[index];
          final selected = category.id == selectedId;
          return GestureDetector(
            key: Key('catalog.category.${category.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelected(category.id),
            child: Center(
              child: Container(
                padding: const EdgeInsets.only(bottom: 5),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: selected ? Midnight.action : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                ),
                child: Text(
                  category.name,
                  style: MidnightType.bodyStrong.copyWith(
                    fontSize: 12,
                    color: selected ? Midnight.ink : Midnight.muted,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
