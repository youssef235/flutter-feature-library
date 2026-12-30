/// An English app in the support chat: the platform's own words read English,
/// the word the message carries stays the one the server understands.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_support/feature_support.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(AppMoney.reset);

  test('every stored chip has its English word', () {
    const en = SupportStrings.en;
    expect(en.quickReply('وين طلبي؟'), 'Where is my order?');
    expect(en.quickReply('مشكلة في الدفع'), 'A payment problem');
    expect(en.quickReply('تعديل الطلب'), 'Change the order');
    expect(en.quickReply('إلغاء'), 'Cancel it');
    // A word the dictionary does not know is the customer's own and passes
    // through exactly as typed.
    expect(en.quickReply('عايز أغير العنوان'), 'عايز أغير العنوان');
  });

  testWidgets('the chips read English and send the word the server knows', (
    tester,
  ) async {
    AppMoney.apply(languageCode: 'en');
    final eventBus = EventBus();
    addTearDown(eventBus.dispose);
    final cubit = SupportCubit(
      repository: FakeSupportRepository(),
      eventBus: eventBus,
    );
    await tester.runAsync(() => cubit.loadFor('u1'));

    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const SupportScreen(
            config: SupportConfig(),
            strings: SupportStrings.en,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The chip on screen is the app's language.
    expect(find.text('Where is my order?'), findsOneWidget);
    expect(find.text('وين طلبي؟'), findsNothing);

    // Tapping it sends the stored Arabic word, which is what the server
    // matches on, and the bubble still reads English.
    await tester.tap(find.text('Where is my order?'));
    await tester.pumpAndSettle();
    final sent = cubit.state.messages
        .where((m) => m.isFromUser)
        .map((m) => m.body)
        .toList();
    expect(sent, contains('وين طلبي؟'),
        reason: 'the wire word changed, so the server no longer matches it');
    expect(find.text('Where is my order?'), findsWidgets);
    expect(find.text('وين طلبي؟'), findsNothing);
  });
}
