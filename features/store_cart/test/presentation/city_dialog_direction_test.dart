/// The delivery-city dialog follows the app's language direction.
///
/// The app pins its own locale to Arabic (main.dart), so a dialog that shows
/// English text says its own direction. The shipping-address dialog beside it
/// already does; this one did not, and in an English app its title and city
/// rows sat on the right of a left-to-right screen (31 Dec 2026).
library;

import 'package:app_core/app_core.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(AppMoney.reset);

  testWidgets('the delivery-city dialog is left to right in an English app', (
    tester,
  ) async {
    AppMoney.apply(languageCode: 'en');
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final cubit = StoreCartCubit(
      repository: FakeStoreCartRepository(),
      eventBus: EventBus(),
    );
    addTearDown(cubit.close);
    await tester.runAsync(() => cubit.loadFor('u1'));

    await tester.pumpWidget(
      MaterialApp(
        // The app's own frame is Arabic-first, exactly as main.dart sets it.
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: BlocProvider.value(
            value: cubit,
            child: const StoreCheckoutScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.byKey(const Key('checkout.change-city')));
    await tester.pumpAndSettle();

    final title = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text(StoreCartStrings.en.deliveryCity),
    );
    expect(title, findsOneWidget, reason: 'the city dialog did not open');
    expect(
      Directionality.of(tester.element(title)),
      TextDirection.ltr,
      reason: 'an English dialog laid out for Arabic',
    );
  });
}
