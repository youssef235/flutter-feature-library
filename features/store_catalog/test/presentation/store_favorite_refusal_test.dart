import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EventBus bus;
  late StoreCatalogCubit cubit;

  setUp(() {
    bus = EventBus();
    cubit = StoreCatalogCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: bus,
    );
  });

  tearDown(() {
    cubit.close();
    bus.dispose();
  });

  test('a server that says feature_disabled takes the heart off the screen', () {
    // Measured on the pharmacy template: the app has no favourites feature,
    // the server answered FEATURE_NOT_ENABLED, and the heart stayed on every
    // card, swallowing the refusal. The host now hides it for the session.
    cubit.canFavorite = true;
    cubit.setFavoriteIds({'sp-1'});
    expect(cubit.canFavorite, isTrue);

    cubit.hideFavorite();

    expect(cubit.canFavorite, isFalse);
    // The screens only redraw on a state move, so the refusal has to emit one:
    // the empty set in the state is that move.
    expect(cubit.state.favoriteIds, isEmpty);
  });
}
