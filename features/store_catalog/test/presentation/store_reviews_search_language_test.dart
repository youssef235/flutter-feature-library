import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late StoreCatalogCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StoreCatalogCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  testWidgets('the search screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; the search screen used to
    // answer in Arabic whatever that choice said: the title, the field hint,
    // the trending heading and the empty state.
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.load());

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreSearchScreen(strings: StoreCatalogStrings.en),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Search'), findsWidgets);
    expect(find.text('Search for a product…'), findsOneWidget);
    for (final arabic in ['البحث', 'دوّر على منتج…', 'الأكثر رواجًا الآن']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });
}
