import 'package:app_core/app_core.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

/// A menu whose price the owner changes between two reads.
final class _OwnerRepository implements CatalogRepository {
  double price = 95;
  int reads = 0;

  @override
  Future<RestaurantMenu> menuOf(String restaurantId) async {
    reads++;
    return RestaurantMenu(
      restaurant: const Restaurant(
        id: 'r',
        name: 'غالي',
        cuisines: '',
        rating: 0,
        ratingCount: 0,
        deliveryTime: '',
        deliveryFee: 0,
      ),
      categories: const [MenuCategory(id: 'c1', name: 'قسم تجربة')],
      items: [
        MenuItem(
          id: 'i1',
          categoryId: 'c1',
          name: 'صنف تجربة',
          description: '',
          price: price,
        ),
      ],
    );
  }
}

void main() {
  group('CatalogCubit.refresh', () {
    test('re-reads the menu without blanking the screen', () async {
      final repository = _OwnerRepository();
      final cubit = CatalogCubit(repository: repository, eventBus: EventBus());
      final statuses = <CatalogStatus>[];
      cubit.stream.listen((s) => statuses.add(s.status));

      await cubit.load('r');
      expect(cubit.state.menu!.items.single.price, 95);

      repository.price = 120;
      await cubit.refresh();
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.menu!.items.single.price, 120);
      // The customer never sees a spinner for a refresh he did not ask for.
      expect(statuses.where((s) => s == CatalogStatus.loading).length, 1);
      expect(cubit.state.status, CatalogStatus.ready);
    });

    test('a failed refresh keeps the menu that is on screen', () async {
      final repository = _OwnerRepository();
      final cubit = CatalogCubit(repository: repository, eventBus: EventBus());
      await cubit.load('r');

      final broken = CatalogCubit(
        repository: _BrokenRepository(),
        eventBus: EventBus(),
      );
      await broken.refresh();
      expect(broken.state.status, CatalogStatus.initial);

      await cubit.refresh();
      expect(cubit.state.menu!.items.single.price, 95);
    });
  });
}

final class _BrokenRepository implements CatalogRepository {
  @override
  Future<RestaurantMenu> menuOf(String restaurantId) async =>
      throw const CatalogException('server', 'تعذّر التحميل');
}
