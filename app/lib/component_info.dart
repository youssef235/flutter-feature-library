import 'package:material_ui/material_ui.dart';

/// What a component is, in plain Arabic, for the wizard's picker: a visual,
/// one line on what it does, and the screens it adds to the app.
class ComponentInfo {
  const ComponentInfo(this.icon, this.what, this.adds);
  final IconData icon;
  final String what;
  final List<String> adds;
}

const Map<String, ComponentInfo> componentInfo = {
  'auth': ComponentInfo(
    Icons.lock_rounded,
    'عملاؤك بيسجّلوا ويدخلوا بحساب خاص بيهم.',
    ['تسجيل الدخول', 'إنشاء حساب'],
  ),
  'profile': ComponentInfo(
    Icons.person_rounded,
    'العميل يشوف بياناته ويعدّلها.',
    ['الملف الشخصي', 'تعديل البيانات'],
  ),
  'settings': ComponentInfo(
    Icons.settings_rounded,
    'العميل يتحكم في اللغة والإشعارات.',
    ['الإعدادات'],
  ),
  'notifications': ComponentInfo(
    Icons.notifications_rounded,
    'قائمة إشعارات داخل التطبيق.',
    ['الإشعارات'],
  ),
  'theme_mode': ComponentInfo(
    Icons.contrast_rounded,
    'العميل يختار الشكل الفاتح أو الداكن.',
    ['اختيار المظهر'],
  ),
  'addresses': ComponentInfo(
    Icons.location_on_rounded,
    'العميل يحفظ عناوين التوصيل.',
    ['عناويني', 'إضافة عنوان'],
  ),
  'booking_branches': ComponentInfo(
    Icons.store_mall_directory_rounded,
    'عرض فروعك وعناوينها.',
    ['الفروع'],
  ),
  'booking_catalog': ComponentInfo(
    Icons.spa_rounded,
    'عرض خدماتك وأخصائييك وأسعارهم.',
    ['الرئيسية', 'تفاصيل الخدمة'],
  ),
  'booking_chat': ComponentInfo(
    Icons.chat_bubble_rounded,
    'يتواصل العميل معك بخصوص حجزه.',
    ['الدردشة'],
  ),
  'booking_flow': ComponentInfo(
    Icons.event_available_rounded,
    'العميل يختار اليوم والميعاد ويحجز.',
    ['خطوات الحجز', 'تأكيد الحجز'],
  ),
  'booking_rating': ComponentInfo(
    Icons.star_rounded,
    'العميل يقيّم الخدمة بعد الحجز.',
    ['تقييم الحجز'],
  ),
  'booking_reminders': ComponentInfo(
    Icons.alarm_rounded,
    'تذكير بمواعيد الحجز.',
    ['التذكيرات'],
  ),
  'booking_search': ComponentInfo(
    Icons.search_rounded,
    'العميل يدوّر على خدمة أو أخصائي.',
    ['البحث'],
  ),
  'my_bookings': ComponentInfo(
    Icons.event_note_rounded,
    'العميل يشوف حجوزاته ويغيّر ميعادها أو يلغيها.',
    ['حجوزاتي', 'تفاصيل الحجز'],
  ),
  'catalog': ComponentInfo(
    Icons.restaurant_menu_rounded,
    'قائمة الطعام بالأقسام والأطباق.',
    ['المنيو', 'تفاصيل الطبق'],
  ),
  'cart': ComponentInfo(
    Icons.shopping_cart_rounded,
    'العميل يجمّع طلبه قبل ما يأكّده.',
    ['السلة'],
  ),
  'orders': ComponentInfo(Icons.receipt_long_rounded, 'إتمام الطلب ومتابعته.', [
    'إتمام الطلب',
    'طلباتي',
    'تتبّع الطلب',
  ]),
  'favorites': ComponentInfo(
    Icons.favorite_rounded,
    'العميل يحفظ أطباقه المفضلة.',
    ['المفضلة'],
  ),
  'coupons': ComponentInfo(
    Icons.local_offer_rounded,
    'أكواد خصم يستخدمها العميل.',
    ['الكوبونات'],
  ),
  'loyalty': ComponentInfo(
    Icons.card_giftcard_rounded,
    'نقاط مكافأة مع كل طلب.',
    ['نقاط الولاء'],
  ),
  'rating': ComponentInfo(Icons.star_rounded, 'العميل يقيّم الطلب.', [
    'التقييم',
  ]),
  'support': ComponentInfo(
    Icons.support_agent_rounded,
    'العميل يبعتلك مشكلته.',
    ['الدعم'],
  ),
  'store_catalog': ComponentInfo(
    Icons.storefront_rounded,
    'منتجاتك بالتصنيفات والبحث والتقييمات.',
    ['الرئيسية', 'التصنيفات', 'تفاصيل المنتج', 'البحث'],
  ),
  'store_cart': ComponentInfo(
    Icons.shopping_bag_rounded,
    'سلة مشتريات المتجر.',
    ['السلة'],
  ),
  'store_coupons': ComponentInfo(
    Icons.local_offer_rounded,
    'أكواد خصم للمتجر.',
    ['الكوبونات'],
  ),
  'store_favorites': ComponentInfo(
    Icons.favorite_rounded,
    'العميل يحفظ منتجاته المفضلة.',
    ['المفضلة'],
  ),
  'store_orders': ComponentInfo(
    Icons.receipt_long_rounded,
    'طلبات المتجر ومتابعتها.',
    ['طلباتي', 'تتبّع الطلب'],
  ),
  'prescription': ComponentInfo(
    Icons.medication_rounded,
    'العميل يرفع صورة الروشتة على طلبه، والصيدلي يشوفها من الطلبات.',
    ['رفع الروشتة', 'قراءة الروشتة'],
  ),
  'booking_payment': ComponentInfo(
    Icons.payments_rounded,
    'يدفع العميل عربون الحجز أونلاين من المبلغ الذي أكّده السيرفر.',
    ['دفع العربون', 'تأكيد الدفع'],
  ),
  'store_payment': ComponentInfo(
    Icons.payments_rounded,
    'شاشة اختيار طريقة الدفع. الدفع الإلكتروني الفعلي غير موصول بعد.',
    ['الدفع'],
  ),
  'store_support': ComponentInfo(
    Icons.support_agent_rounded,
    'العميل يبعتلك مشكلته.',
    ['الدعم'],
  ),
  'banners': ComponentInfo(
    Icons.view_carousel_rounded,
    'بانرات صور في أعلى الرئيسية، يمكنك تغييرها من الداشبورد.',
    ['بانرات الرئيسية'],
  ),
};

/// Components that work better together. Suggestions only: features never
/// import each other, the host wires them with events (rule 11), so no
/// component is blocked by another.
const Map<String, List<String>> componentPartners = {
  'booking_flow': ['booking_catalog'],
  'my_bookings': ['booking_flow'],
  'booking_rating': ['my_bookings'],
  'cart': ['catalog'],
  'orders': ['cart'],
  'favorites': ['catalog'],
  'coupons': ['cart'],
  'rating': ['orders'],
  'store_cart': ['store_catalog'],
  'store_orders': ['store_cart'],
  'store_payment': ['store_cart'],
  'store_favorites': ['store_catalog'],
  'store_coupons': ['store_cart'],
};
