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
    required this.tabSections,
    required this.tabProducts,
    required this.tabOrders,
    required this.siteTab,
    required this.back,
    required this.myStore,
    required this.genericError,
    required this.noCategories,
    required this.noCategoriesHint,
    required this.productCountHeader,
    required this.searchCategories,
    required this.deleteCategory,
    required this.confirmDeleteCategoryTemplate,
    required this.addSectionFirst,
    required this.noProducts,
    required this.noProductsNoSectionHint,
    required this.noProductsHint,
    required this.productHeader,
    required this.priceHeaderTemplate,
    required this.soldHeader,
    required this.searchProducts,
    required this.deleteProduct,
    required this.confirmDeleteProductTemplate,
    required this.noOrders,
    required this.noOrdersHint,
    required this.orderHeader,
    required this.totalHeaderTemplate,
    required this.statusHeader,
    required this.searchOrders,
    required this.itemsCountTemplate,
    required this.couponTemplate,
    required this.orderNumberTemplate,
    required this.changeOrderStatus,
    required this.fileEmpty,
    required this.imageTypeUnsupported,
    required this.imageTooBig,
    required this.couldNotOpenImages,
    required this.uploadFailed,
    required this.imageHint,
    required this.uploading,
    required this.changeImage,
    required this.uploadImage,
    required this.clearImage,
    required this.imageUrlLabel,
    required this.statusPreparing,
    required this.statusOnTheWay,
    required this.statusDelivered,
    required this.statusCanceled,
    required this.validateSectionName,
    required this.validateProductName,
    required this.validateSection,
    required this.validatePrice,
    required this.validateOldPrice,
    required this.validateOldPriceBelow,
    required this.validateUrl,
    required this.imageEmpty,
    required this.sectionNotFound,
    required this.sectionNotEmpty,
    required this.productNotFound,
    required this.orderNotFound,
    required this.invalidTransition,
    required this.uploadUnavailable,
    required this.uploadNoUrl,
    required this.unauthorized,
    required this.forbidden,
    required this.itemNotFound,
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

  /// The three tab names above the dashboard.
  final String tabSections;
  final String tabProducts;
  final String tabOrders;

  /// The website tab beside the store collections.
  final String siteTab;
  final String back;

  /// What the header calls the store when the host names none.
  final String myStore;
  final String genericError;

  final String noCategories;
  final String noCategoriesHint;
  final String productCountHeader;
  final String searchCategories;
  final String deleteCategory;

  /// "تحذف القسم "{name}"؟" — `{name}` is the row's own name.
  final String confirmDeleteCategoryTemplate;
  final String addSectionFirst;

  final String noProducts;
  final String noProductsNoSectionHint;
  final String noProductsHint;
  final String productHeader;

  /// "السعر (ج.م)" — `{symbol}` is the app's currency symbol.
  final String priceHeaderTemplate;
  final String soldHeader;
  final String searchProducts;
  final String deleteProduct;

  /// "تحذف المنتج "{name}"؟" — `{name}` is the row's own name.
  final String confirmDeleteProductTemplate;

  final String noOrders;
  final String noOrdersHint;
  final String orderHeader;

  /// "الإجمالي (ج.م)" — `{symbol}` is the app's currency symbol.
  final String totalHeaderTemplate;
  final String statusHeader;
  final String searchOrders;

  /// "{n} عنصر" — `{n}` is how many items the order holds.
  final String itemsCountTemplate;

  /// "كوبون {code}" — `{code}` is the coupon the order used.
  final String couponTemplate;

  /// "طلب رقم {n}" — `{n}` is the order's number.
  final String orderNumberTemplate;
  final String changeOrderStatus;

  final String fileEmpty;
  final String imageTypeUnsupported;
  final String imageTooBig;
  final String couldNotOpenImages;
  final String uploadFailed;
  final String imageHint;
  final String uploading;
  final String changeImage;
  final String uploadImage;
  final String clearImage;
  final String imageUrlLabel;

  /// An order's status, as the owner reads it.
  final String statusPreparing;
  final String statusOnTheWay;
  final String statusDelivered;
  final String statusCanceled;

  /// What the forms say before a round trip, mirroring the backend's codes.
  final String validateSectionName;
  final String validateProductName;
  final String validateSection;
  final String validatePrice;
  final String validateOldPrice;
  final String validateOldPriceBelow;
  final String validateUrl;

  /// What the repositories answer when the server refuses.
  final String imageEmpty;
  final String sectionNotFound;
  final String sectionNotEmpty;
  final String productNotFound;
  final String orderNotFound;
  final String invalidTransition;
  final String uploadUnavailable;
  final String uploadNoUrl;
  final String unauthorized;
  final String forbidden;
  final String itemNotFound;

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

  /// "تحذف القسم "الأحذية"؟" with the row's own name filled in.
  String confirmDeleteCategory(String name) =>
      confirmDeleteCategoryTemplate.replaceAll('{name}', name);

  /// "تحذف المنتج "حذاء"؟" with the row's own name filled in.
  String confirmDeleteProduct(String name) =>
      confirmDeleteProductTemplate.replaceAll('{name}', name);

  /// "3 عنصر" with the order's item count filled in.
  String itemsCount(int n) => itemsCountTemplate.replaceAll('{n}', '$n');

  /// "كوبون SAVE10" with the coupon filled in.
  String coupon(String code) => couponTemplate.replaceAll('{code}', code);

  /// "طلب رقم 12" with the order number filled in.
  String orderNumber(String number) =>
      orderNumberTemplate.replaceAll('{n}', number);

  /// "السعر (ج.م)" with the app's currency symbol filled in.
  String priceHeader(String symbol) =>
      priceHeaderTemplate.replaceAll('{symbol}', symbol);

  /// "الإجمالي (ج.م)" with the app's currency symbol filled in.
  String totalHeader(String symbol) =>
      totalHeaderTemplate.replaceAll('{symbol}', symbol);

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
    noResults: 'لا توجد نتائج مطابقة للبحث.',
    nextPage: 'الصفحة التالية',
    previousPage: 'الصفحة السابقة',
    pageOfTemplate: '{from}–{to} من {total}',
    preparingDashboard: 'بنجهّز لوحة التحكم…',
    retry: 'إعادة المحاولة',
    tabSections: 'الأقسام',
    tabProducts: 'المنتجات',
    tabOrders: 'الطلبات',
    siteTab: 'الموقع',
    back: 'رجوع',
    myStore: 'متجري',
    genericError: 'حصلت مشكلة، حاول مرة أخرى.',
    noCategories: 'لا توجد أقسام بعد. أضف أول قسم.',
    noCategoriesHint: 'الأقسام بترتّب منتجات متجرك. اضغط "قسم جديد".',
    productCountHeader: 'عدد المنتجات',
    searchCategories: 'ابحث باسم القسم...',
    deleteCategory: 'حذف القسم',
    confirmDeleteCategoryTemplate: 'تحذف القسم "{name}"؟',
    addSectionFirst: 'أضف قسم الأول.',
    noProducts: 'لا توجد منتجات بعد.',
    noProductsNoSectionHint: 'أضف قسم الأول، وبعدها أضف منتجاتك.',
    noProductsHint: 'اضغط "منتج جديد" وأضف أول منتج.',
    productHeader: 'المنتج',
    priceHeaderTemplate: 'السعر ({symbol})',
    soldHeader: 'اتباع',
    searchProducts: 'ابحث باسم المنتج أو الماركة...',
    deleteProduct: 'حذف المنتج',
    confirmDeleteProductTemplate: 'تحذف المنتج "{name}"؟',
    noOrders: 'لا توجد طلبات بعد.',
    noOrdersHint: 'أي طلب جديد من تطبيقك سيظهر هنا.',
    orderHeader: 'الطلب',
    totalHeaderTemplate: 'الإجمالي ({symbol})',
    statusHeader: 'الحالة',
    searchOrders: 'ابحث برقم الطلب أو الحالة...',
    itemsCountTemplate: '{n} عنصر',
    couponTemplate: 'كوبون {code}',
    orderNumberTemplate: 'طلب رقم {n}',
    changeOrderStatus: 'تغيير حالة الطلب',
    fileEmpty: 'الملف فاضي. اختار صورة تانية.',
    imageTypeUnsupported:
        'نوع الصورة غير مدعوم. المسموح: PNG أو JPEG أو WebP أو GIF.',
    imageTooBig: 'الصورة أكبر من 5 ميجا. صغّرها وارفعها مجددًا.',
    couldNotOpenImages: 'مقدرتش أفتح الصور.',
    uploadFailed: 'فشل رفع الصورة، حاول مرة أخرى.',
    imageHint: 'صورة PNG أو JPEG أو WebP أو GIF، لحد 5 ميجا',
    uploading: 'بيترفع...',
    changeImage: 'غيّر الصورة',
    uploadImage: 'ارفع صورة من الجهاز',
    clearImage: 'شيل الصورة',
    imageUrlLabel: 'رابط الصورة (http/https)',
    statusPreparing: 'قيد التجهيز',
    statusOnTheWay: 'في الطريق',
    statusDelivered: 'تم التسليم',
    statusCanceled: 'ملغي',
    validateSectionName: 'اكتب اسم القسم.',
    validateProductName: 'اكتب اسم المنتج.',
    validateSection: 'اختار القسم.',
    validatePrice: 'السعر لازم يكون أكبر من صفر.',
    validateOldPrice: 'السعر قبل الخصم لازم يكون أكبر من صفر.',
    validateOldPriceBelow: 'السعر قبل الخصم لازم يكون أكبر من السعر.',
    validateUrl: 'رابط الصورة لازم يبدأ بـ http أو https.',
    imageEmpty: 'الصورة فاضية.',
    sectionNotFound: 'القسم غير موجود.',
    sectionNotEmpty: 'القسم فيه منتجات، احذفها أو انقلها الأول.',
    productNotFound: 'المنتج غير موجود.',
    orderNotFound: 'الطلب غير موجود.',
    invalidTransition: 'لا يمكن تغيير حالة الطلب إلى هذه الحالة.',
    uploadUnavailable: 'رفع الصور غير متاح هنا.',
    uploadNoUrl: 'السيرفر مرجّعش رابط الصورة.',
    unauthorized: 'سجّل دخولك الأول.',
    forbidden: 'غير مسموح لك بإدارة هذا المتجر.',
    itemNotFound: 'العنصر غير موجود.',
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
    tabSections: 'Sections',
    tabProducts: 'Products',
    tabOrders: 'Orders',
    siteTab: 'Website',
    back: 'Back',
    myStore: 'My store',
    genericError: 'Something went wrong, try again.',
    noCategories: 'No sections yet. Add the first one.',
    noCategoriesHint:
        'Sections group your store products. Press "New section".',
    productCountHeader: 'Product count',
    searchCategories: 'Search by section name...',
    deleteCategory: 'Delete the section',
    confirmDeleteCategoryTemplate: 'Delete the section "{name}"?',
    addSectionFirst: 'Add a section first.',
    noProducts: 'No products yet.',
    noProductsNoSectionHint: 'Add a section first, then add your products.',
    noProductsHint: 'Press "New product" and add the first one.',
    productHeader: 'Product',
    priceHeaderTemplate: 'Price ({symbol})',
    soldHeader: 'Sold',
    searchProducts: 'Search by product name or brand...',
    deleteProduct: 'Delete the product',
    confirmDeleteProductTemplate: 'Delete the product "{name}"?',
    noOrders: 'No orders yet.',
    noOrdersHint: 'A new order from your app shows up here.',
    orderHeader: 'Order',
    totalHeaderTemplate: 'Total ({symbol})',
    statusHeader: 'Status',
    searchOrders: 'Search by order number or status...',
    itemsCountTemplate: '{n} items',
    couponTemplate: 'Coupon {code}',
    orderNumberTemplate: 'Order {n}',
    changeOrderStatus: 'Change the order status',
    fileEmpty: 'The file is empty. Pick another image.',
    imageTypeUnsupported:
        'That image type is not supported. Allowed: PNG, JPEG, WebP or GIF.',
    imageTooBig: 'The image is over 5 MB. Shrink it and upload it again.',
    couldNotOpenImages: 'Could not open the images.',
    uploadFailed: 'The upload failed, try again.',
    imageHint: 'A PNG, JPEG, WebP or GIF image, up to 5 MB',
    uploading: 'Uploading...',
    changeImage: 'Change the image',
    uploadImage: 'Upload an image from this device',
    clearImage: 'Remove the image',
    imageUrlLabel: 'The image link (http/https)',
    statusPreparing: 'Being prepared',
    statusOnTheWay: 'On the way',
    statusDelivered: 'Delivered',
    statusCanceled: 'Canceled',
    validateSectionName: 'Write the section name.',
    validateProductName: 'Write the product name.',
    validateSection: 'Choose the section.',
    validatePrice: 'The price has to be more than zero.',
    validateOldPrice: 'The price before the discount has to be more than zero.',
    validateOldPriceBelow:
        'The price before the discount has to be more than the price.',
    validateUrl: 'The image link has to start with http or https.',
    imageEmpty: 'The image is empty.',
    sectionNotFound: 'That section is not there.',
    sectionNotEmpty:
        'The section still has products. Delete or move them first.',
    productNotFound: 'That product is not there.',
    orderNotFound: 'That order is not there.',
    invalidTransition: 'The order cannot move to that status.',
    uploadUnavailable: 'Image upload is not available here.',
    uploadNoUrl: 'The server did not send an image link.',
    unauthorized: 'Sign in first.',
    forbidden: 'You are not allowed to manage this store.',
    itemNotFound: 'That item is not there.',
  );
}
