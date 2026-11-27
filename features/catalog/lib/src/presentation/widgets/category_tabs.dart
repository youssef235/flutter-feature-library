import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/menu.dart';

/// Horizontal category tabs (design r2: برجر / شاورما / وجبات ...).
/// Pure UI (rule 12).
class CategoryTabs extends StatelessWidget {
  const CategoryTabs({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  final List<MenuCategory> categories;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final tint = MidnightTint.amber;
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final selected = category.id == selectedId;
          return GestureDetector(
            key: Key('catalog.category.${category.id}'),
            onTap: () => onSelected(category.id),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                gradient: selected ? tint.gradient : null,
                color: selected ? null : Midnight.glass2,
                borderRadius: BorderRadius.circular(13),
                border: selected ? null : Border.all(color: Midnight.line),
              ),
              child: Text(
                category.name,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: selected ? tint.ink : Midnight.label,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
