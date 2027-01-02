/// A review's size is the catalogue's text: an English app reads its digits
/// as Latin, so the size chip says «Size 42», not «Size ٤٢».
library;

import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the size chip reads its digits in the app language', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(700, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => AppMoney.language = AppLanguage.arabicEgypt);

    final eventBus = EventBus();
    addTearDown(eventBus.dispose);
    final cubit = StoreReviewsCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: eventBus,
    );
    await tester.runAsync(() => cubit.loadFor('sp-air-runner'));

    AppMoney.language = AppLanguage.english;
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreReviewsScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Size 42'), findsWidgets);
    expect(find.text('Size ٤٢'), findsNothing);
  });
}
