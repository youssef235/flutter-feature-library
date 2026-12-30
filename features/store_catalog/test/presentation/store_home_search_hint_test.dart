/// The search bar's word is the platform's, not the owner's.
///
/// A pharmacy template ships «دور على دوا أو منتج» and the host hands it to the
/// store as `searchHint`. Measured 30 Dec 2026 in an English preview: the bar
/// still said it in Arabic. The dictionary translates the platform's copy and
/// leaves anything it does not know exactly as it came.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(StoreCatalogCubit cubit, {String? hint}) => MaterialApp(
  home: BlocProvider.value(
    value: cubit,
    child: StoreHomeScreen(config: StoreCatalogConfig(), searchHint: hint),
  ),
);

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
    bus.dispose();
    AppMoney.apply(languageCode: 'ar');
  });

  Future<void> pump(WidgetTester tester, {String? hint}) async {
    await tester.runAsync(() => cubit.load());
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(cubit, hint: hint));
    await tester.pumpAndSettle();
  }

  testWidgets('the pharmacy hint reads English in an English app',
      (tester) async {
    AppMoney.apply(languageCode: 'en');
    await pump(tester, hint: 'دور على دوا أو منتج');
    expect(find.text('Search for a medicine or a product'), findsOneWidget);
    expect(find.text('دور على دوا أو منتج'), findsNothing,
        reason: 'the platform hint stayed Arabic in an English app');
  });

  testWidgets('the store template hint reads English too', (tester) async {
    AppMoney.apply(languageCode: 'en');
    await pump(tester, hint: 'دور على قطعة أو ماركة');
    expect(find.text('Search for a piece or a brand'), findsOneWidget);
  });

  testWidgets('an Arabic app keeps the hint exactly as it came', (tester) async {
    AppMoney.apply(languageCode: 'ar');
    await pump(tester, hint: 'دور على دوا أو منتج');
    expect(find.text('دور على دوا أو منتج'), findsOneWidget);
  });

  testWidgets('a hint the dictionary does not know passes through',
      (tester) async {
    AppMoney.apply(languageCode: 'en');
    await pump(tester, hint: 'اسأل عن أي حاجة');
    expect(find.text('اسأل عن أي حاجة'), findsOneWidget);
  });
}
