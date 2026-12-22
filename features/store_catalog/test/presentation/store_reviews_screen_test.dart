import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late StoreReviewsCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StoreReviewsCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: eventBus,
    );
    // The host of this test has a composer listening for the event.
    cubit.canWriteReview = true;
  });

  tearDown(() => eventBus.dispose());

  testWidgets('the reviews screen renders the design', (tester) async {
    tester.view.physicalSize = const Size(700, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('sp-air-runner'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreReviewsScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('التقييمات'), findsOneWidget);
    expect(find.text('٤٫٧'), findsOneWidget);
    expect(find.text('الأحدث'), findsOneWidget);
    expect(find.text('الأعلى تقييم'), findsOneWidget);
    expect(find.text('بالصور'), findsOneWidget);
    expect(find.text('مقاس ٤٢'), findsWidgets);
    expect(find.text('محمد سامي'), findsWidgets);
    expect(find.text('سارة أحمد'), findsWidgets);
    expect(find.textContaining('مفيد'), findsWidgets);
    expect(find.text('رد المتجر'), findsWidgets);
    // The composer button sits below the fold: scroll to build it.
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.text('اكتب تقييمك'), findsOneWidget);
  });

  testWidgets('with no composer behind it the screen shows no dead CTA', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(700, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    cubit.canWriteReview = false;
    await tester.runAsync(() => cubit.loadFor('sp-air-runner'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreReviewsScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pumpAndSettle();
    // Measured live: nothing in the app listens for StoreReviewWriteRequested,
    // so the button did nothing at all.
    expect(find.text('اكتب تقييمك'), findsNothing);
  });
}
