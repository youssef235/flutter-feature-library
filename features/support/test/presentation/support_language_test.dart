import 'package:app_core/app_core.dart';
import 'package:feature_support/feature_support.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late SupportCubit cubit;

  setUp(() async {
    eventBus = EventBus();
    cubit = SupportCubit(
      repository: FakeSupportRepository(),
      eventBus: eventBus,
    );
    await cubit.loadFor('u1');
  });

  tearDown(() => eventBus.dispose());

  testWidgets('the support chat speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this chat used to answer in
    // Arabic whatever that choice said: the header, the day chip, the quick
    // replies, the composer and the empty-send warning.
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: SupportScreen(
            config: const SupportConfig(),
            nameOf: () => 'Sharq',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sharq support'), findsOneWidget);
    expect(find.text('Online now — replies in a minute'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Write your message...'), findsOneWidget);
    expect(find.bySemanticsLabel('Send'), findsOneWidget);
    // The chips scroll sideways, so only the first is built here.
    expect(find.text('Where is my order?'), findsOneWidget);
    for (final arabic in [
      'دعم مطعم الشرق',
      'متصل الآن — بيرد خلال دقيقة',
      'اليوم',
      'اكتب رسالتك...',
      'وين طلبي؟',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }

    await tester.tap(find.bySemanticsLabel('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Write your message first'), findsOneWidget);
    expect(find.text('اكتب رسالتك الأول'), findsNothing);
  });

  test('the header, the clock and the chips follow the app language', () {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    final en = SupportStrings.forAppLanguage;
    expect(en.supportName('Sharq'), 'Sharq support');
    expect(en.supportName('  '), 'Support');
    expect(en.clock(DateTime(2026, 12, 25, 19, 2)), '7:02 PM');
    expect(en.quickReply('وين طلبي؟'), 'Where is my order?');
    // A word the catalog does not know is left as the owner wrote it.
    expect(en.quickReply('سؤال تاني'), 'سؤال تاني');

    AppMoney.apply(languageCode: 'ar');
    final ar = SupportStrings.forAppLanguage;
    expect(ar.supportName('مطعم الشرق'), 'دعم مطعم الشرق');
    expect(ar.supportName(''), 'الدعم');
    expect(ar.clock(DateTime(2026, 12, 25, 19, 2)), '٧:٠٢ م');
  });
}
