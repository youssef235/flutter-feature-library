import 'package:app_core/app_core.dart';
import 'package:feature_store_favorites/feature_store_favorites.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late StoreFavoritesCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StoreFavoritesCubit(
      repository: FakeStoreFavoritesRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  testWidgets('the favourites screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the title, the count, the empty state
    // and both names on a card.
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreFavoritesScreen(
            userId: 'u1',
            strings: StoreFavoritesStrings.en,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Favourites'), findsOneWidget);
    expect(find.text('Remove'), findsWidgets);
    for (final arabic in ['المفضلة', 'مسح']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });
}
