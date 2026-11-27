import 'package:app_core/app_core.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CatalogCubit', () {
    late CatalogCubit cubit;
    late EventBus eventBus;

    setUp(() {
      eventBus = EventBus();
      cubit = CatalogCubit(
        repository: const FakeCatalogRepository(),
        eventBus: eventBus,
      );
    });

    test('load fills the menu and selects the first category', () async {
      await cubit.load(FakeCatalogRepository.sampleRestaurantId);

      expect(cubit.state.status, CatalogStatus.ready);
      expect(cubit.state.selectedCategoryId, 'cat-burger');
      expect(cubit.state.visibleItems, hasLength(2));
    });

    test('selectCategory filters the visible items', () async {
      await cubit.load(FakeCatalogRepository.sampleRestaurantId);

      cubit.selectCategory('cat-drinks');

      expect(cubit.state.visibleItems.single.name, 'ميلك شيك لوتس');
    });

    test('openItem pre-picks the first size', () async {
      await cubit.load(FakeCatalogRepository.sampleRestaurantId);

      cubit.openItem('item-classic-burger');

      expect(cubit.state.selection!.sizeId, 'size-s');
      expect(cubit.state.selection!.totalPrice, 85);
    });

    test('size, extras and quantity drive the total', () async {
      await cubit.load(FakeCatalogRepository.sampleRestaurantId);
      cubit.openItem('item-classic-burger');

      cubit.selectSize('size-l'); // 110
      cubit.toggleExtra('extra-cheese'); // +12
      cubit.toggleExtra('extra-bacon'); // +18
      cubit.setQuantity(2); // x2

      expect(cubit.state.selection!.unitPrice, 140);
      expect(cubit.state.selection!.totalPrice, 280);
    });

    test('quantity never drops below 1', () async {
      await cubit.load(FakeCatalogRepository.sampleRestaurantId);
      cubit.openItem('item-classic-burger');

      cubit.setQuantity(0);

      expect(cubit.state.selection!.quantity, 1);
    });

    test('addToCart emits DishAddedToCart and closes the detail', () async {
      await cubit.load(FakeCatalogRepository.sampleRestaurantId);
      cubit.openItem('item-classic-burger');
      cubit.toggleExtra('extra-cheese');
      final events = <DishAddedToCart>[];
      final sub = eventBus.on<DishAddedToCart>().listen(events.add);

      cubit.addToCart();
      await Future<void>.delayed(Duration.zero);

      expect(events, hasLength(1));
      expect(events.single.itemName, 'برجر كلاسيك');
      expect(events.single.sizeLabel, 'صغير');
      expect(events.single.extraLabels, ['جبنة شيدر زيادة']);
      expect(events.single.totalPrice, 97);
      expect(cubit.state.selection, isNull);
      await sub.cancel();
    });

    test('load failure surfaces the repository message', () async {
      await cubit.load('ghost');

      expect(cubit.state.status, CatalogStatus.failure);
      expect(cubit.state.errorMessage, 'المطعم ده مش موجود.');
    });
  });
}
