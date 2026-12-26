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
}
