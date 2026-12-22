import 'package:app_core/app_core.dart';
import 'package:banna_app/connectors/store_connector.dart';
import 'package:banna_app/connectors/store_part.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:feature_store_favorites/feature_store_favorites.dart';
import 'package:flutter_test/flutter_test.dart';

const _added = StoreProductAddedToCart(
  productId: 'p1',
  productName: 'Tee',
  sizeLabel: 'M',
  colorLabel: 'Black',
  quantity: 1,
  unitPrice: 100,
);
const _heart = StoreFavoriteToggleRequested(
  productId: 'p1',
  productName: 'Tee',
  price: 100,
  rating: 4,
  favorite: true,
);
const _placed = StoreOrderPlaced(
  orderNumber: 'SO-1',
  itemCount: 1,
  total: 100,
  shippingLabel: 'x',
  addressLabel: 'y',
);


/// Records which parts a screen's load touched.
final class _RecordingPart extends StorePart {
  _RecordingPart(this.featureId, this.calls);

  @override
  final String? featureId;
  final List<String> calls;

  @override
  void loadFor(StoreWiring w, String uid) => calls.add('$featureId:$uid');
}

void main() {
  late EventBus bus;
  late FeatureContext ctx;

  setUp(() {
    bus = EventBus();
    ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
  });

  test('does nothing and does not throw when store_cart is absent', () async {
    final connector = StoreConnector(
      eventBus: bus,
      features: [StoreCatalogFeature()..init(ctx)],
      sessionUserId: () => 'u1',
    )..mount();
    bus.emit(_added);
    bus.emit(_placed);
    connector.loadFor('u1');
    connector.ensureCatalogLoaded();
    await Future<void>.delayed(Duration.zero);
  });

  test('does nothing with no store feature mounted at all', () async {
    final connector = StoreConnector(
      eventBus: bus,
      features: const [],
      sessionUserId: () => null,
    )..mount();
    bus.emit(_added);
    bus.emit(_heart);
    bus.emit(_placed);
    connector.loadFor('u1');
    connector.ensureCatalogLoaded();
    await Future<void>.delayed(Duration.zero);
  });

  test(
    'a catalog add-to-cart lands on the cart when both are mounted',
    () async {
      final cart = StoreCartFeature()..init(ctx);
      final connector = StoreConnector(
        eventBus: bus,
        features: [StoreCatalogFeature()..init(ctx), cart],
        sessionUserId: () => 'u1',
      )..mount();
      connector.loadFor('u1');
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final before = cart.cubit.state.cart!.entries.length;
      bus.emit(
        const StoreProductAddedToCart(
          productId: 'sp-air-runner',
          productName: 'Runner',
          sizeLabel: 'M',
          colorLabel: 'Black',
          quantity: 2,
          unitPrice: 1499,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 150));
      expect(cart.cubit.state.errorMessage, isNull);
      final entries = cart.cubit.state.cart!.entries;
      expect(entries.length, before + 1);
      final added = entries.last;
      expect(added.productId, 'sp-air-runner');
      expect(added.quantity, 2);
      expect(added.sizeLabel, 'M');
      expect(added.colorLabel, 'Black');
    },
  );

  test('a heart tap while signed out does not persist a favorite', () async {
    final favs = StoreFavoritesFeature()..init(ctx);
    StoreConnector(
      eventBus: bus,
      features: [StoreCatalogFeature()..init(ctx), favs],
      sessionUserId: () => null,
    ).mount();
    bus.emit(_heart);
    await Future<void>.delayed(Duration.zero);
    expect(favs.cubit.state.favorites, isEmpty);
  });

  test('declares the store features it wires', () {
    expect(StoreConnector.wires, contains('store_cart'));
    expect(StoreConnector.wires.length, 7);
    final c = StoreConnector(
      eventBus: bus,
      features: const [],
      sessionUserId: () => null,
    );
    expect(c.id, 'store');
    expect(c.requires, {'store_catalog'});
  });

  test('opening the catalog also reads the favourites, so a saved heart comes '
      'back after a reload', () {
    final calls = <String>[];
    final connector = ComposedStoreConnector(
      eventBus: bus,
      features: const [],
      sessionUserId: () => 'u1',
      parts: [
        _RecordingPart('store_catalog', calls),
        _RecordingPart('store_favorites', calls),
      ],
    )..mount();
    calls.clear();

    expect(connector.loadFeature('store_catalog', 'u1'), isTrue);
    expect(calls, containsAll(<String>[
      'store_catalog:u1',
      'store_favorites:u1',
    ]));
  });
}
