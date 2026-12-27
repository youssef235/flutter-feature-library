import 'package:app_core/app_core.dart';
import 'package:feature_support/feature_support.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(
  SupportCubit cubit, {
  SupportConfig config = const SupportConfig(),
  String Function()? nameOf,
}) => MaterialApp(
  home: BlocProvider.value(
    value: cubit,
    child: SupportScreen(config: config, nameOf: nameOf),
  ),
);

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

  testWidgets('renders the design: header, day chip, seeded bubbles, '
      'quick replies, composer', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(cubit, nameOf: () => 'مطعم الشرق'));
    await tester.pumpAndSettle();

    expect(find.text('دعم مطعم الشرق'), findsOneWidget);
    expect(find.text('متصل الآن — بيرد خلال دقيقة'), findsOneWidget);
    expect(find.text('اليوم'), findsOneWidget);
    expect(find.textContaining('سارة من الدعم'), findsOneWidget);
    expect(find.textContaining('الطلب #١٠٤٣'), findsOneWidget);
    expect(find.text('وين طلبي؟'), findsOneWidget);
    expect(find.text('مشكلة في الدفع'), findsOneWidget);
    expect(find.text('اكتب رسالتك...'), findsOneWidget);
  });

  testWidgets('the send square is named for a screen reader', (tester) async {
    // Measured on the live restaurant template's support chat: the only way
    // to send was an unnamed «button» beside the field.
    final handle = tester.ensureSemantics();
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(cubit));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('إرسال'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('tapping a quick reply sends it and shows the reply bubble', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(cubit));
    await tester.pumpAndSettle();

    await tester.tap(find.text('وين طلبي؟'));
    await tester.pumpAndSettle();

    expect(find.text('وين طلبي؟'), findsWidgets); // chip + bubble
    await tester.scrollUntilVisible(
      find.textContaining('جاري مراجعته مع المطعم'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('جاري مراجعته مع المطعم'), findsOneWidget);
  });

  testWidgets('typing in the composer sends on submit', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(cubit));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'شكرًا ليكم');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.textContaining('فريق الدعم خلال دقيقة'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('شكرًا ليكم'), findsOneWidget);
    expect(find.textContaining('فريق الدعم خلال دقيقة'), findsOneWidget);
  });

  testWidgets('quick_replies_enabled: no hides the chips', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(cubit, config: const SupportConfig(quickRepliesEnabled: false)),
    );
    await tester.pumpAndSettle();

    expect(find.text('وين طلبي؟'), findsNothing);
    expect(find.text('اكتب رسالتك...'), findsOneWidget);
  });
}
