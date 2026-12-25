/// Stored server text keeps its words and takes the app's digits.
///
/// The enquiry thread is the server's words, and so is each message's
/// time. In an English app their digits are English too.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_booking_chat/feature_booking_chat.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _arabicIndic = [
  '\u0660',
  '\u0661',
  '\u0662',
  '\u0663',
  '\u0664',
  '\u0665',
  '\u0666',
  '\u0667',
  '\u0668',
  '\u0669',
];

/// Every word on screen, checked for a digit the app's language would not use.
void expectNoArabicDigits(WidgetTester tester) {
  final texts = tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data ?? '')
      .where((d) => d.isNotEmpty)
      .toList();
  expect(texts, isNotEmpty);
  for (final text in texts) {
    for (final digit in _arabicIndic) {
      expect(
        text.contains(digit),
        isFalse,
        reason: '\u00ab$text\u00bb still shows the Arabic-Indic digit $digit',
      );
    }
  }
}

void main() {
  testWidgets('the enquiry chat shows the app\'s digits', (tester) async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = BookingChatCubit(
      repository: FakeBookingChatRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u1'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingChatScreen(
            config: BookingChatConfig(),
            userId: 'u1',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expectNoArabicDigits(tester);
  });
}
