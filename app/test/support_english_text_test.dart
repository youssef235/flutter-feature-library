/// A support chat in an English app: the agent reads English, the customer's
/// own messages stay exactly as they were typed.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_store_support/feature_store_support.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(AppMoney.reset);

  testWidgets('the agent answers in English, the customer keeps their words', (
    tester,
  ) async {
    AppMoney.apply(languageCode: 'en');
    final cubit = StoreSupportCubit(
      repository: FakeStoreSupportRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u1'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreSupportScreen(
            config: StoreSupportConfig(),
            strings: StoreSupportStrings.en,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final drawn = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .toList();
    // The customer's own message is theirs: it keeps its Arabic.
    expect(
      drawn.any((s) => s.contains('عايز أعرف شحنة طلب رقم SO-2841')),
      isTrue,
      reason: 'the customer\'s own words were changed',
    );
    // The agent's greeting is the platform's words, so it reads English; the
    // agent's name and the shop's brand keep their own runs inside it.
    final greeting = drawn.firstWhere(
      (s) => s.contains('this is'),
      orElse: () => '',
    );
    expect(greeting, contains('support. What can I help you'));
    expect(greeting, contains('\u2068ريهام\u2069'));
    // No Arabic sentence of the platform's own survives untranslated.
    expect(
      drawn.any((s) => s.contains('أقدر أساعدك في إيه النهاردة')),
      isFalse,
    );
  });

  testWidgets('a chip reads English and sends the word the server knows', (
    tester,
  ) async {
    // The chip on screen is the platform's words, so it reads English. What
    // the message carries is the stored word: the auto-reply matches on that,
    // and sending the English one left an English app with the wrong reply.
    AppMoney.apply(languageCode: 'en');
    final cubit = StoreSupportCubit(
      repository: FakeStoreSupportRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u1'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreSupportScreen(
            config: StoreSupportConfig(),
            strings: StoreSupportStrings.en,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Return a product'), findsOneWidget);
    expect(find.text('إرجاع منتج'), findsNothing);

    await tester.runAsync(() async {
      await tester.tap(find.text('Return a product'));
      await Future<void>.delayed(const Duration(milliseconds: 80));
    });
    await tester.pumpAndSettle();

    final sent = cubit.state.messages
        .where((m) => m.isFromUser)
        .map((m) => m.body)
        .toList();
    expect(sent, contains('إرجاع منتج'),
        reason: 'the wire word changed, so the auto-reply no longer matches it');
    expect(find.text('Return a product'), findsWidgets);
  });
}
