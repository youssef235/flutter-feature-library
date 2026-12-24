import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/menu.dart';
import '../../catalog_strings.dart';

/// The sticky category rail (Atelier, restaurant type): text only, 12px,
/// the active one underlined in the accent. No chips, no fills.
///
/// The first entry is "الكل" and stands for the whole menu (a null id): the
/// home opens there, and it is how the customer gets back to everything after
/// narrowing to one section.
class CategoryTabs extends StatelessWidget {
  const CategoryTabs({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
    required this.onAll,
    this.allLabel,
    this.inset = 20,
  });

  final List<MenuCategory> categories;
  final String? selectedId;

  /// A section was picked.
  final ValueChanged<String> onSelected;

  /// The "الكل" entry was picked.
  final VoidCallback onAll;

  /// Null reads the app's own language.
  final String? allLabel;
  final double inset;

  @override
  Widget build(BuildContext context) {
    final entries = <({String? id, String name})>[
      (id: null, name: allLabel ?? CatalogStrings.forAppLanguage.all),
      for (final category in categories) (id: category.id, name: category.name),
    ];
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: inset),
        itemCount: entries.length,
        separatorBuilder: (_, __) => const SizedBox(width: 20),
        itemBuilder: (context, index) {
          final entry = entries[index];
          final selected = entry.id == selectedId;
          return GestureDetector(
            key: Key('catalog.category.${entry.id ?? 'all'}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => entry.id == null ? onAll() : onSelected(entry.id!),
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
                  entry.name,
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
