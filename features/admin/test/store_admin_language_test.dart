import 'package:app_core/app_core.dart';
import 'package:feature_admin/feature_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Every field of the store dashboard's words, by reading the const instances.
List<String> _all(StoreAdminStrings s) => [
  s.cancel,
  s.delete,
  s.save,
  s.saving,
  s.newCategory,
  s.editCategory,
  s.newProduct,
  s.editProduct,
  s.name,
  s.shortDescription,
  s.category,
  s.brand,
  s.description,
  s.price,
  s.oldPriceOptional,
  s.sizes,
  s.colors,
  s.isNew,
  s.manageStore,
  s.am,
  s.pm,
  s.lastUpdatedTemplate,
  s.refreshNumbers,
  s.products,
  s.inCatalog,
  s.sections,
  s.sectionUnit,
  s.orders,
  s.orderUnit,
  s.totalSales,
  s.revenueHint,
  s.averageOrder,
  s.biggestOrder,
  s.canceledOrders,
  s.search,
  s.noResults,
  s.nextPage,
  s.previousPage,
  s.pageOfTemplate,
  s.preparingDashboard,
  s.retry,
  s.tabSections,
  s.tabProducts,
  s.tabOrders,
  s.siteTab,
  s.back,
  s.myStore,
  s.genericError,
  s.noCategories,
  s.noCategoriesHint,
  s.productCountHeader,
  s.searchCategories,
  s.deleteCategory,
  s.confirmDeleteCategoryTemplate,
  s.addSectionFirst,
  s.noProducts,
  s.noProductsNoSectionHint,
  s.noProductsHint,
  s.productHeader,
  s.priceHeaderTemplate,
  s.soldHeader,
  s.searchProducts,
  s.deleteProduct,
  s.confirmDeleteProductTemplate,
  s.noOrders,
  s.noOrdersHint,
  s.orderHeader,
  s.totalHeaderTemplate,
  s.statusHeader,
  s.searchOrders,
  s.itemsCountTemplate,
  s.couponTemplate,
  s.orderNumberTemplate,
  s.changeOrderStatus,
  s.fileEmpty,
  s.imageTypeUnsupported,
  s.imageTooBig,
  s.couldNotOpenImages,
  s.uploadFailed,
  s.imageHint,
  s.uploading,
  s.changeImage,
  s.uploadImage,
  s.clearImage,
  s.imageUrlLabel,
  s.statusPreparing,
  s.statusOnTheWay,
  s.statusDelivered,
  s.statusCanceled,
  s.validateSectionName,
  s.validateProductName,
  s.validateSection,
  s.validatePrice,
  s.validateOldPrice,
  s.validateOldPriceBelow,
  s.validateUrl,
  s.imageEmpty,
  s.sectionNotFound,
  s.sectionNotEmpty,
  s.productNotFound,
  s.orderNotFound,
  s.invalidTransition,
  s.uploadUnavailable,
  s.uploadNoUrl,
  s.unauthorized,
  s.forbidden,
  s.itemNotFound,
];

void main() {
  test('the dashboard words follow the app language', () {
    // The owner picks the app's language; the dashboard used to print Arabic
    // whatever that choice said.
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    final en = StoreAdminStrings.forAppLanguage;
    expect(en.manageStore, 'Store management');
    expect(en.totalSales, 'Total sales');
    for (final word in _all(en)) {
      expect(
        RegExp(r'[\u0600-\u06FF]').hasMatch(word),
        isFalse,
        reason: 'still Arabic in English: $word',
      );
    }

    AppMoney.apply(languageCode: 'ar');
    final ar = StoreAdminStrings.forAppLanguage;
    expect(ar.manageStore, 'إدارة المتجر');
    expect(ar.saving, 'بيتحفظ…');
    for (final word in _all(ar)) {
      expect(
        RegExp(r'[\u0600-\u06FF]').hasMatch(word),
        isTrue,
        reason: 'not Arabic in Arabic: $word',
      );
    }
  });

  test('the templates keep their slots in both languages', () {
    for (final s in [StoreAdminStrings.ar, StoreAdminStrings.en]) {
      expect(s.lastUpdated('12:34'), contains('12:34'));
      expect(s.pageOf(1, 10, 25), contains('1'));
      expect(s.pageOf(1, 10, 25), contains('10'));
      expect(s.pageOf(1, 10, 25), contains('25'));
    }
  });

  testWidgets('the dashboard reads English on screen', (t) async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    await t.pumpWidget(
      MaterialApp(
        home: StoreAdminScreen.create(
          repository: FakeStoreAdminRepository(
            categories: const [StoreAdminCategory(id: 'c1', name: 'Shoes')],
            products: const [
              StoreAdminProduct(
                id: 'p1',
                categoryId: 'c1',
                name: 'A shoe',
                price: 100,
              ),
            ],
            orders: const [
              StoreAdminOrder(
                orderId: 'u1:1',
                number: '1',
                status: StoreOrderStatus.preparing,
                total: 100,
                itemCount: 1,
              ),
            ],
          ),
          appId: 'app1',
        ),
      ),
    );
    await t.pumpAndSettle();

    expect(find.text('Store management'), findsOneWidget);
    expect(find.textContaining('Updated '), findsOneWidget);
    expect(find.text('Products'), findsWidgets);
    expect(find.text('In the catalogue'), findsOneWidget);
    expect(find.text('Sections'), findsWidgets);
    expect(find.text('Total sales'), findsOneWidget);

    expect(find.text('Orders'), findsWidgets);

    // The sales summary sits on the orders tab.
    await t.tap(
      find.descendant(of: find.byType(TabBar), matching: find.text('Orders')),
    );
    await t.pumpAndSettle();
    expect(find.text('Average order'), findsOneWidget);
    expect(find.text('Biggest order'), findsOneWidget);
    expect(find.text('Canceled orders'), findsOneWidget);

    // Nothing of this batch still reads Arabic in English.
    for (final arabic in [
      'إدارة المتجر',
      'إجمالي المبيعات',
      'متوسط الطلب',
      'أكبر طلب',
      'طلبات ملغية',
      'في الكتالوج',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  test('the forms and the repositories answer in the app language', () async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);

    expect(StoreOrderStatus.onTheWay.label, 'On the way');
    expect(
      validateProduct(
        const StoreAdminProductInput(categoryId: '', name: '', price: 0),
      ),
      'Write the product name.',
    );
    expect(
      validateProduct(
        const StoreAdminProductInput(categoryId: 'c1', name: 'x', price: 0),
      ),
      'The price has to be more than zero.',
    );
    expect(
      validateProduct(
        const StoreAdminProductInput(
          categoryId: 'c1',
          name: 'x',
          price: 100,
          oldPrice: 50,
        ),
      ),
      'The price before the discount has to be more than the price.',
    );
    expect(
      validateCategory(
        const StoreAdminCategoryInput(name: 'x', imageUrl: 'ftp://a'),
      ),
      'The image link has to start with http or https.',
    );

    final repo = FakeStoreAdminRepository();
    await expectLater(
      repo.deleteCategory('app1', 'nope'),
      throwsA(
        isA<StoreAdminException>().having(
          (e) => e.message,
          'message',
          'That section is not there.',
        ),
      ),
    );
    await expectLater(
      repo.deleteProduct('app1', 'nope'),
      throwsA(
        isA<StoreAdminException>().having(
          (e) => e.message,
          'message',
          'That product is not there.',
        ),
      ),
    );
    await expectLater(
      repo.setOrderStatus('app1', 'nope', StoreOrderStatus.delivered),
      throwsA(
        isA<StoreAdminException>().having(
          (e) => e.message,
          'message',
          'That order is not there.',
        ),
      ),
    );

    // Arabic is still the app's default.
    AppMoney.apply(languageCode: 'ar');
    expect(StoreOrderStatus.onTheWay.label, 'في الطريق');
    expect(
      validateCategory(const StoreAdminCategoryInput(name: '')),
      'اكتب اسم القسم.',
    );
  });
}
