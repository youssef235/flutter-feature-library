import 'package:app_core/app_core.dart';

/// The words the store dashboard draws, in the app's own language.
///
/// Same pattern as `AdminStrings` and `features/store_catalog`: one class with
/// `ar` and `en`, and a getter that reads [AppMoney.language]. The dashboard
/// used to print every label, dialog and empty state in Arabic whatever the
/// app's language said.
final class StoreAdminStrings {
  const StoreAdminStrings({
    this.isArabic = true,
    required this.cancel,
    required this.delete,
    required this.save,
    required this.saving,
    required this.newCategory,
    required this.editCategory,
    required this.newProduct,
    required this.editProduct,
    required this.name,
    required this.shortDescription,
    required this.category,
    required this.brand,
    required this.description,
    required this.price,
    required this.oldPriceOptional,
    required this.sizes,
    required this.colors,
    required this.isNew,
    required this.manageStore,
    required this.am,
    required this.pm,
    required this.lastUpdatedTemplate,
    required this.refreshNumbers,
    required this.products,
    required this.inCatalog,
    required this.sections,
    required this.sectionUnit,
    required this.orders,
    required this.orderUnit,
    required this.totalSales,
    required this.revenueHint,
    required this.averageOrder,
    required this.biggestOrder,
    required this.canceledOrders,
    required this.search,
    required this.noResults,
    required this.nextPage,
    required this.previousPage,
    required this.pageOfTemplate,
    required this.preparingDashboard,
    required this.retry,
  });

  final String cancel;
  final String delete;
  final String save;
  final String saving;
  final String newCategory;
  final String editCategory;
  final String newProduct;
  final String editProduct;
  final String name;
  final String shortDescription;
  final String category;
  final String brand;
  final String description;
  final String price;
  final String oldPriceOptional;
  final String sizes;
  final String colors;
  final String isNew;
  final String manageStore;

  /// "AM" and "PM" after the clock in the header.
  final String am;
  final String pm;

  /// "آخر تحديث 12:34 م" — `{time}` is the clock.
  final String lastUpdatedTemplate;
  final String refreshNumbers;

  final String products;
  final String inCatalog;
  final String sections;
  final String sectionUnit;
  final String orders;
  final String orderUnit;
  final String totalSales;
  final String revenueHint;

  final String averageOrder;
  final String biggestOrder;
  final String canceledOrders;

  final String search;
  final String noResults;
  final String nextPage;
  final String previousPage;

  /// "1–10 من 25" — `{from}`, `{to}` and `{total}` are the page's numbers.
  final String pageOfTemplate;
  final String preparingDashboard;
  final String retry;

  /// Whether these words are Arabic.
  final bool isArabic;

  /// The strings for the app's own language.
  static StoreAdminStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  /// "آخر تحديث 12:34 م" with the clock filled in.
  String lastUpdated(String time) =>
      lastUpdatedTemplate.replaceAll('{time}', time);

  /// "1–10 من 25" with the page's numbers filled in.
  String pageOf(int from, int to, int total) => pageOfTemplate
      .replaceAll('{from}', '$from')
      .replaceAll('{to}', '$to')
      .replaceAll('{total}', '$total');

  static const StoreAdminStrings ar = StoreAdminStrings(
    cancel: 'إلغاء',
    delete: 'حذف',
    save: 'حفظ',
    saving: 'بيتحفظ…',
    newCategory: 'قسم جديد',
    editCategory: 'تعديل القسم',
    newProduct: 'منتج جديد',
    editProduct: 'تعديل المنتج',
    name: 'الاسم',
    shortDescription: 'وصف قصير',
    category: 'القسم',
    brand: 'العلامة',
    description: 'الوصف',
    price: 'السعر',
    oldPriceOptional: 'السعر قبل الخصم (اختياري)',
    sizes: 'المقاسات (مفصولة بفاصلة)',
    colors: 'الألوان (مفصولة بفاصلة)',
    isNew: 'جديد',
    manageStore: 'إدارة المتجر',
    am: 'ص',
    pm: 'م',
    lastUpdatedTemplate: 'آخر تحديث {time}',
    refreshNumbers: 'تحديث الأرقام',
    products: 'منتجات',
    inCatalog: 'في الكتالوج',
    sections: 'أقسام',
    sectionUnit: 'قسم',
    orders: 'طلبات',
    orderUnit: 'طلب',
    totalSales: 'إجمالي المبيعات',
    revenueHint: 'جنيه من الطلبات، بدون الملغي',
    averageOrder: 'متوسط الطلب',
    biggestOrder: 'أكبر طلب',
    canceledOrders: 'طلبات ملغية',
    search: 'ابحث...',
    noResults: 'مفيش نتائج مطابقة للبحث.',
    nextPage: 'الصفحة اللي بعدها',
    previousPage: 'الصفحة اللي قبلها',
    pageOfTemplate: '{from}–{to} من {total}',
    preparingDashboard: 'بنجهّز لوحة التحكم…',
    retry: 'إعادة المحاولة',
  );

  static const StoreAdminStrings en = StoreAdminStrings(
    isArabic: false,
    cancel: 'Cancel',
    delete: 'Delete',
    save: 'Save',
    saving: 'Saving…',
    newCategory: 'New section',
    editCategory: 'Edit the section',
    newProduct: 'New product',
    editProduct: 'Edit the product',
    name: 'Name',
    shortDescription: 'A short description',
    category: 'Section',
    brand: 'Brand',
    description: 'Description',
    price: 'Price',
    oldPriceOptional: 'The price before the discount (optional)',
    sizes: 'Sizes (separated by a comma)',
    colors: 'Colors (separated by a comma)',
    isNew: 'New',
    manageStore: 'Store management',
    am: 'AM',
    pm: 'PM',
    lastUpdatedTemplate: 'Updated {time}',
    refreshNumbers: 'Refresh the numbers',
    products: 'Products',
    inCatalog: 'In the catalogue',
    sections: 'Sections',
    sectionUnit: 'Section',
    orders: 'Orders',
    orderUnit: 'Order',
    totalSales: 'Total sales',
    revenueHint: 'From orders, canceled ones left out',
    averageOrder: 'Average order',
    biggestOrder: 'Biggest order',
    canceledOrders: 'Canceled orders',
    search: 'Search...',
    noResults: 'Nothing matches the search.',
    nextPage: 'The next page',
    previousPage: 'The previous page',
    pageOfTemplate: '{from}–{to} of {total}',
    preparingDashboard: 'Getting the dashboard ready…',
    retry: 'Try again',
  );
}
