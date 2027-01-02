import 'package:app_core/app_core.dart';

/// The words the admin editor draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and the editor used to name every
/// field in Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class AdminStrings {
  const AdminStrings({
    this.isArabic = true,
    required this.name,
    required this.icon,
    required this.image,
    required this.published,
    required this.position,
    required this.description,
    required this.shortDescription,
    required this.category,
    required this.brand,
    required this.price,
    required this.oldPrice,
    required this.isNew,
    required this.cuisines,
    required this.deliveryTime,
    required this.deliveryFee,
    required this.restaurant,
    required this.menuCategory,
    required this.badge,
    required this.calories,
    required this.title,
    required this.place,
    required this.specialty,
    required this.yearsExperience,
    required this.tags,
    required this.storeCategories,
    required this.products,
    required this.restaurants,
    required this.menuCategories,
    required this.menuItems,
    required this.specialties,
    required this.specialists,
    required this.venues,
    required this.add,
    required this.edit,
    required this.saving,
    required this.save,
    required this.imageUrlHint,
    required this.uploading,
    required this.uploadImage,
    required this.choicesLoadFailed,
    required this.retry,
    required this.deleteItemTitle,
    required this.deleteItemBodyTemplate,
    required this.cancel,
    required this.delete,
    required this.itemsLoadFailed,
    required this.noItems,
    required this.manageContent,
    required this.manageContentHint,
    required this.requiredFields,
    required this.signInFirst,
    required this.notAllowed,
    required this.itemNotFound,
    required this.imageTooBigOneMb,
    required this.uploadUnavailable,
    required this.uploadNoUrl,
    required this.serverUnreachable,
  });

  /// The server did not answer.
  final String serverUnreachable;

  final String name;
  final String icon;
  final String image;
  final String published;
  final String position;
  final String description;
  final String shortDescription;
  final String category;
  final String brand;
  final String price;
  final String oldPrice;
  final String isNew;
  final String cuisines;
  final String deliveryTime;
  final String deliveryFee;
  final String restaurant;
  final String menuCategory;
  final String badge;
  final String calories;
  final String title;
  final String place;
  final String specialty;
  final String yearsExperience;
  final String tags;
  final String storeCategories;
  final String products;
  final String restaurants;
  final String menuCategories;
  final String menuItems;
  final String specialties;
  final String specialists;
  final String venues;

  /// The add / edit form.
  final String add;
  final String edit;
  final String saving;
  final String save;
  final String imageUrlHint;
  final String uploading;
  final String uploadImage;
  final String choicesLoadFailed;

  /// The way forward after a list or a choice list failed.
  final String retry;

  final String deleteItemTitle;

  /// "هيتحذف "أحذية" من التطبيق." — `{name}` is the row's own name.
  final String deleteItemBodyTemplate;
  final String cancel;
  final String delete;
  final String itemsLoadFailed;
  final String noItems;

  /// The collections screen: what this editor manages, and what it changes.
  final String manageContent;
  final String manageContentHint;
  final String requiredFields;

  /// What the admin API answers when the server refuses.
  final String signInFirst;
  final String notAllowed;
  final String itemNotFound;
  final String imageTooBigOneMb;
  final String uploadUnavailable;
  final String uploadNoUrl;

  /// Whether these words are Arabic.
  final bool isArabic;

  /// The strings for the app's own language.
  static AdminStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  /// "هيتحذف "أحذية" من التطبيق." with the row's own name filled in.
  String deleteItemBody(String name) =>
      deleteItemBodyTemplate.replaceAll('{name}', name);

  static const AdminStrings ar = AdminStrings(
    name: 'الاسم',
    icon: 'الأيقونة',
    image: 'الصورة',
    published: 'ظاهر في التطبيق',
    position: 'الترتيب',
    description: 'الوصف',
    shortDescription: 'وصف قصير',
    category: 'القسم',
    brand: 'الماركة',
    price: 'السعر',
    oldPrice: 'السعر قبل الخصم',
    isNew: 'جديد',
    cuisines: 'نوع الأكل',
    deliveryTime: 'مدة التوصيل',
    deliveryFee: 'سعر التوصيل',
    restaurant: 'المطعم',
    menuCategory: 'قسم المنيو',
    badge: 'شارة',
    calories: 'السعرات',
    title: 'المسمى',
    place: 'المكان',
    specialty: 'التخصص',
    yearsExperience: 'سنين الخبرة',
    tags: 'الوصف',
    storeCategories: 'أقسام المتجر',
    products: 'منتجات المتجر',
    restaurants: 'المطاعم',
    menuCategories: 'أقسام المنيو',
    menuItems: 'أطباق المنيو',
    specialties: 'تخصصات الحجوزات',
    specialists: 'الأخصائيين',
    venues: 'الأماكن',
    add: 'إضافة',
    edit: 'تعديل',
    saving: 'جاري الحفظ...',
    save: 'حفظ',
    imageUrlHint: 'رابط الصورة',
    uploading: 'جاري الرفع...',
    uploadImage: 'رفع صورة',
    choicesLoadFailed: 'تعذّر تحميل الاختيارات.',
    retry: 'إعادة المحاولة',
    deleteItemTitle: 'حذف العنصر؟',
    deleteItemBodyTemplate: 'سيُحذف "{name}" من التطبيق.',
    cancel: 'إلغاء',
    delete: 'حذف',
    itemsLoadFailed: 'تعذّر تحميل العناصر.',
    noItems: 'لا توجد عناصر بعد. اضغط + للإضافة.',
    manageContent: 'إدارة المحتوى',
    manageContentHint: 'كل أيقونة وصورة واسم بيظهر في التطبيق بيتعدّل من هنا.',
    requiredFields: 'كمّل الحقول المطلوبة.',
    signInFirst: 'سجّل دخولك الأول.',
    notAllowed: 'غير مسموح لك بتعديل هذا التطبيق.',
    itemNotFound: 'العنصر غير موجود.',
    imageTooBigOneMb: 'الصورة أكبر من 1 ميجا.',
    uploadUnavailable: 'رفع الصور غير متاح هنا.',
    uploadNoUrl: 'السيرفر مرجّعش رابط الصورة.',
    serverUnreachable: 'تعذّر الاتصال بالسيرفر.',
  );

  static const AdminStrings en = AdminStrings(
    isArabic: false,
    name: 'Name',
    icon: 'Icon',
    image: 'Image',
    published: 'Shown in the app',
    position: 'Order',
    description: 'Description',
    shortDescription: 'A short description',
    category: 'Section',
    brand: 'Brand',
    price: 'Price',
    oldPrice: 'The price before the discount',
    isNew: 'New',
    cuisines: 'The kind of food',
    deliveryTime: 'Delivery time',
    deliveryFee: 'The delivery price',
    restaurant: 'Restaurant',
    menuCategory: 'Menu section',
    badge: 'Badge',
    calories: 'Calories',
    title: 'Title',
    place: 'Place',
    specialty: 'Specialty',
    yearsExperience: 'Years of experience',
    tags: 'Description',
    storeCategories: 'Store sections',
    products: 'Store products',
    restaurants: 'Restaurants',
    menuCategories: 'Menu sections',
    menuItems: 'Menu dishes',
    specialties: 'Booking specialties',
    specialists: 'Specialists',
    venues: 'Places',
    add: 'Add',
    edit: 'Edit',
    saving: 'Saving...',
    save: 'Save',
    imageUrlHint: 'The image link',
    uploading: 'Uploading...',
    uploadImage: 'Upload an image',
    choicesLoadFailed: 'Could not load the choices.',
    retry: 'Try again',
    deleteItemTitle: 'Delete the item?',
    deleteItemBodyTemplate: '"{name}" will be removed from the app.',
    cancel: 'Cancel',
    delete: 'Delete',
    itemsLoadFailed: 'Could not load the items.',
    noItems: 'No items yet. Press + to add one.',
    manageContent: 'Manage the content',
    manageContentHint:
        'Every icon, image and name the app shows is edited here.',
    requiredFields: 'Fill in the required fields.',
    signInFirst: 'Sign in first.',
    notAllowed: 'You are not allowed to edit this app.',
    itemNotFound: 'That item is not there.',
    imageTooBigOneMb: 'The image is over 1 MB.',
    uploadUnavailable: 'Image upload is not available here.',
    uploadNoUrl: 'The server did not send an image link.',
    serverUnreachable: 'I cannot reach the server.',
  );
}
