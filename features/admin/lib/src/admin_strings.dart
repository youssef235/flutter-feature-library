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
  });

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

  /// Whether these words are Arabic.
  final bool isArabic;

  /// The strings for the app's own language.
  static AdminStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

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
  );
}
