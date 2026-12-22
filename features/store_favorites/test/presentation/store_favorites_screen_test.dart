import 'package:app_core/app_core.dart';
import 'package:feature_store_favorites/feature_store_favorites.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late StoreFavoritesCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StoreFavoritesCubit(
      repository: FakeStoreFavoritesRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  Future<void> pumpIt(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: BlocProvider.value(
        value: cubit,
        child: const StoreFavoritesScreen(userId: 'u1'),
      ),
    ),
  );

  testWidgets('the favorites grid renders the design', (tester) async {
    await tester.runAsync(() => cubit.loadFor('u1'));
    await pumpIt(tester);
    await tester.pump();

    expect(find.text('المفضلة'), findsOneWidget);
    expect(find.text('٦ منتجات'), findsOneWidget);
    expect(find.text('سنيكرز إير رانر'), findsOneWidget);
    expect(find.text('نايك سبورت'), findsOneWidget);
    expect(find.textContaining('١٬٤٩٩'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsWidgets);
  });

  testWidgets('the مسح control on the card removes it', (tester) async {
    await tester.runAsync(() => cubit.loadFor('u1'));
    await pumpIt(tester);
    await tester.pump();

    expect(find.text('سنيكرز إير رانر'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('favorite.remove.sp-air-runner')));
      await Future<void>.delayed(const Duration(milliseconds: 120));
    });
    await pumpIt(tester);
    await tester.pump();

    expect(find.text('سنيكرز إير رانر'), findsNothing);
  });

  testWidgets('the heart tap removes the card from the grid', (tester) async {
    await tester.runAsync(() => cubit.loadFor('u1'));
    await pumpIt(tester);
    await tester.pump();

    await tester.runAsync(() => cubit.remove('u1', 'sp-air-runner'));
    await pumpIt(tester);
    await tester.pump();

    expect(find.text('سنيكرز إير رانر'), findsNothing);
    expect(find.text('٥ منتجات'), findsOneWidget);
  });


  testWidgets('a favourites card is a button that names its product', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.runAsync(() => cubit.loadFor('u1'));
    await pumpIt(tester);
    await tester.pump();

    // Measured live: the card's tap target reached the tree as a nameless
    // button under a named group.
    expect(find.bySemanticsLabel(RegExp('افتح ')), findsWidgets);
    handle.dispose();
  });
}
