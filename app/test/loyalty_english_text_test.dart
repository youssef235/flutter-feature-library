/// The loyalty wallet in an English app reads English; the shop's name stays.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_loyalty/feature_loyalty.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(AppMoney.reset);

  testWidgets('only the shop name stays Arabic in the English wallet', (
    tester,
  ) async {
    AppMoney.apply(languageCode: 'en');
    final cubit = LoyaltyCubit(
      repository: FakeLoyaltyRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u-1'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const LoyaltyScreen(
            config: LoyaltyConfig(),
            strings: LoyaltyStrings.en,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final arabic = RegExp(r'[\u0600-\u06FF]');
    final drawn = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .where((s) => arabic.hasMatch(s))
        .toList();
    // The restaurant's own name is the owner's content, not the platform's.
    expect(drawn.every((s) => s.contains('مطعم')), isTrue, reason: '$drawn');
    expect(find.text('Gold membership'), findsOneWidget);
    expect(find.text('25 EGP off your order'), findsOneWidget);
  });
}
