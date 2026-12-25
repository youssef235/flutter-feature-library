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

  Future<void> pumpIt(
    WidgetTester tester, {
    StoreSupportConfig config = const StoreSupportConfig(),
  }) => tester.pumpWidget(
    MaterialApp(
      home: BlocProvider.value(
        value: cubit,
        child: StoreSupportScreen(config: config),
      ),
    ),
  );

  testWidgets('the chat renders the design header and transcript', (
    tester,
  ) async {
    await tester.runAsync(() => cubit.loadFor('u1'));
    await pumpIt(tester);
    await tester.pump();

    expect(find.text('الدعم الفني'), findsOneWidget);
    expect(find.text('ريهام — فريق الدعم'), findsOneWidget);
    expect(find.text('متاحة الآن — بترد في دقايق'), findsOneWidget);
    expect(find.text('النهاردة'), findsOneWidget);
    expect(find.textContaining('ريهام من دعم ستايل هب'), findsOneWidget);
    // A number follows the app's language: the Arabic screen reads the
    // order's digits in Arabic, the same as «حجوزاتي» already did.
    expect(find.textContaining('SO-٢٨٤١'), findsOneWidget);
    expect(find.textContaining('مركز توزيع القاهرة'), findsOneWidget);
    for (final chip in storeQuickReplies) {
      expect(find.text(chip), findsOneWidget);
    }
    expect(find.text('اكتب رسالتك...'), findsOneWidget);
  });

  testWidgets('a quick reply sends a message and shows the reply', (
    tester,
  ) async {
    await tester.runAsync(() => cubit.loadFor('u1'));
    await pumpIt(tester);
    await tester.pump();

    await tester.runAsync(() async {
      await tester.tap(find.text('إرجاع منتج'));
      await Future<void>.delayed(const Duration(milliseconds: 80));
    });
    await pumpIt(tester);
    await tester.pump();

    // The fresh bubbles land below the fold: scroll to build them.
    await tester.drag(find.byType(ListView).first, const Offset(0, -800));
    await tester.pumpAndSettle();

    expect(
      find.text('إرجاع منتج'),
      findsNWidgets(2),
    ); // the chip plus the sent bubble
    expect(find.textContaining('تقدر تطلب الإرجاع'), findsOneWidget);
  });

  testWidgets('the send square is named for a screen reader', (tester) async {
    // Measured on the live store app's «الدعم» screen: the tree held a bare
    // «button» between the quick replies and the field, so a reader could not
    // tell the send square from the input beside it.
    final handle = tester.ensureSemantics();
    await tester.runAsync(() => cubit.loadFor('u1'));
    await pumpIt(tester);
    await tester.pump();
    expect(find.bySemanticsLabel('إرسال'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('quick_replies_enabled: no hides the chips row', (tester) async {
    await tester.runAsync(() => cubit.loadFor('u1'));
    await pumpIt(
      tester,
      config: const StoreSupportConfig(quickRepliesEnabled: false),
    );
    await tester.pump();

    expect(find.text('تتبع طلبي'), findsNothing);
    expect(find.text('اكتب رسالتك...'), findsOneWidget);
  });
}
