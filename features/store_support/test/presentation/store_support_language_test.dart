import 'package:app_core/app_core.dart';
import 'package:feature_store_support/feature_store_support.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late StoreSupportCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StoreSupportCubit(
      repository: FakeStoreSupportRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  testWidgets('the support chat speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this chat used to answer in
    // Arabic whatever that choice said: the bar, the agent's card, the day
    // chip, the quick replies, the composer and the empty-send warning.
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreSupportScreen(config: StoreSupportConfig()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Support'), findsOneWidget);
    expect(find.text('Reham — the support team'), findsOneWidget);
    expect(find.text('Online now — replies in minutes'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Write your message...'), findsOneWidget);
    // The send square is an icon button: its name is on the semantics node.
    expect(find.bySemanticsLabel('Send'), findsOneWidget);
    // The chips scroll sideways, so only the first two are built here.
    expect(find.text('Track my order'), findsOneWidget);
    expect(find.text('Return a product'), findsOneWidget);
    for (final arabic in [
      'الدعم الفني',
      'ريهام — فريق الدعم',
      'متاحة الآن — بترد في دقايق',
      'النهاردة',
      'اكتب رسالتك...',
      'إرسال',
      'تتبع طلبي',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }

    // A send with nothing written says so, in the app's language.
    await tester.tap(find.bySemanticsLabel('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Write your message first'), findsOneWidget);
    expect(find.text('اكتب رسالتك الأول'), findsNothing);
  });

  test('the clock follows the app language', () {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    final at = DateTime(2026, 12, 25, 19, 2);
    expect(StoreSupportStrings.forAppLanguage.clock(at), '7:02 PM');
    AppMoney.apply(languageCode: 'ar');
    expect(StoreSupportStrings.forAppLanguage.clock(at), '٧:٠٢ م');
  });
}
