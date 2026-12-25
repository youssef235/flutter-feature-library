import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _product = StoreProduct(
  id: 'sp-1',
  categoryId: 'scat-shoes',
  name: 'سنيكرز إير رانر',
  brand: 'ستايل',
  description: 'حذاء خفيف',
  price: 1499,
  rating: 4.6,
  ratingCount: 120,
  soldCount: 40,
);

/// A store with one new product, so the home draws its heading, its sort chips
/// and a card with a rating and an add button.
/// A store whose banner carries a number, so the digits can be checked.
final class _NumberedBanner extends _OneProduct {
  @override
  Future<StoreHome> home() async => StoreHome(
    storeName: 'متجر يوسف',
    banner: const StoreBanner(
      imageUrl: '',
      title: 'خصم ٣٠٪ على أول طلب',
      subtitle: 'لفترة محدودة',
    ),
    categories: const [],
    flashProducts: const [],
    flashEndsAt: DateTime(2027),
    newProducts: const [_product],
    featuredProducts: const [],
  );
}

final class _OneProduct implements StoreCatalogRepository {
  @override
  Future<StoreHome> home() async => StoreHome(
    storeName: 'متجر يوسف',
    // The sort chips and the "all" chip only draw when the store has
    // departments, so the fixture has one.
    categories: const [
      StoreCategory(
        id: 'scat-shoes',
        name: 'أحذية',
        subtitle: 'سنيكرز',
        productCount: 1,
      ),
    ],
    flashProducts: const [],
    flashEndsAt: DateTime(2027),
    newProducts: const [_product],
    featuredProducts: const [],
  );

  @override
  Future<StoreProduct> product(String productId) async => _product;

  @override
  Future<StoreReviewSummary> reviewSummary(String productId) async =>
      StoreReviewSummary(
        productId: productId,
        average: 4.6,
        count: 120,
        distribution: const {5: 0.8, 4: 0.2, 3: 0, 2: 0, 1: 0},
      );

  @override
  Future<List<StoreReview>> reviews(
    String productId, {
    String filter = 'newest',
    String? sizeLabel,
  }) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late EventBus bus;

  setUp(() => bus = EventBus());
  tearDown(() => bus.dispose());

  Future<void> pumpHome(
    WidgetTester tester, {
    StoreCatalogStrings? strings,
  }) async {
    final cubit = StoreCatalogCubit(
      repository: _OneProduct(),
      eventBus: bus,
      cartRoute: '/store-cart',
    );
    addTearDown(cubit.close);
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.load());
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: StoreHomeScreen(
            config: const StoreCatalogConfig(),
            strings: strings,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('the home screen answers in Arabic by default', (tester) async {
    addTearDown(AppMoney.reset);
    await pumpHome(tester);

    expect(find.text('وصل حديثًا'), findsWidgets);
    expect(find.text('الأكثر طلباً'), findsOneWidget);
    expect(find.text('عرض الكل'), findsWidgets);
    expect(find.text('الكل'), findsOneWidget);
  });

  testWidgets('the home screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app, and the home used to answer in
    // Arabic whatever that choice said: heading, sort chips, the "all" chip,
    // "see all", the rating's decimal point and every button on a card.
    addTearDown(AppMoney.reset);
    AppMoney.apply(languageCode: 'en');
    await pumpHome(tester, strings: StoreCatalogStrings.en);

    expect(find.text('New in'), findsWidgets);
    expect(find.text('Most popular'), findsOneWidget);
    expect(find.text('See all'), findsWidgets);
    expect(find.text('All'), findsOneWidget);
    // The rating reads 4.6, not 4٫6: digits follow the language, and now the
    // point does too.
    expect(find.text('4.6'), findsOneWidget);

    for (final arabic in ['وصل حديثًا', 'الأكثر طلباً', 'عرض الكل', 'الكل']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  testWidgets('a banner keeps its words and takes the app digits', (
    tester,
  ) async {
    // The banner is the shop owner's own text; its number is a number, so an
    // English screen reads «خصم 30٪ على أول طلب».
    addTearDown(AppMoney.reset);
    final bus = EventBus();
    addTearDown(bus.dispose);
    final cubit = StoreCatalogCubit(
      repository: _NumberedBanner(),
      eventBus: bus,
      cartRoute: '/store-cart',
    );
    addTearDown(cubit.close);
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.load());

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreHomeScreen(config: StoreCatalogConfig()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.textContaining('30'), findsWidgets);
    expect(find.textContaining('٣٠'), findsNothing);
  });
}
