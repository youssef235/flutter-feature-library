// The 3D icon on every feature card, keyed by feature id.
//
// Source: 3dicons (github.com/realvjy/3dicons), CC0 1.0 — no attribution
// required, commercial use and modification allowed. One style for the whole
// set: "gradient", the camera angle "dynamic", exported at 256px with a
// transparent background and drawn at 40px in the card. The licence text and
// the full export table ship beside the images in assets/feature_icons/.
//
// A feature with no entry here keeps its drawn icon; nothing is ever a bare
// Material glyph on its own.

/// Feature id -> 3D icon asset, one file per icon (two features may share).
const Map<String, String> featureIcon3d = <String, String>{
  // الحساب والإعدادات
  'auth': 'assets/feature_icons/lock.webp',
  'profile': 'assets/feature_icons/boy.webp',
  'settings': 'assets/feature_icons/setting.webp',
  'notifications': 'assets/feature_icons/megaphone.webp',
  'theme_mode': 'assets/feature_icons/moon.webp',
  'addresses': 'assets/feature_icons/location.webp',

  // الحجز
  'booking_branches': 'assets/feature_icons/map-pin.webp',
  'booking_catalog': 'assets/feature_icons/notebook.webp',
  'booking_chat': 'assets/feature_icons/chat-bubble.webp',
  'booking_flow': 'assets/feature_icons/calender.webp',
  'booking_rating': 'assets/feature_icons/star.webp',
  'booking_reminders': 'assets/feature_icons/clock.webp',
  'booking_search': 'assets/feature_icons/zoom.webp',
  'my_bookings': 'assets/feature_icons/file-text.webp',
  'orders': 'assets/feature_icons/file-text.webp',
  'rating': 'assets/feature_icons/star.webp',

  // المطعم
  'catalog': 'assets/feature_icons/takeaway-cup.webp',
  'cart': 'assets/feature_icons/bag.webp',
  'favorites': 'assets/feature_icons/heart.webp',
  'coupons': 'assets/feature_icons/card.webp',
  'loyalty': 'assets/feature_icons/medal.webp',
  'support': 'assets/feature_icons/chat-text.webp',

  // المتجر
  'store_catalog': 'assets/feature_icons/cube.webp',
  'store_cart': 'assets/feature_icons/bag.webp',
  'store_coupons': 'assets/feature_icons/card.webp',
  'store_favorites': 'assets/feature_icons/heart.webp',
  'store_orders': 'assets/feature_icons/file-text.webp',
  'store_payment': 'assets/feature_icons/wallet.webp',
  'store_support': 'assets/feature_icons/chat-text.webp',

  // الرئيسية
  'banners': 'assets/feature_icons/picture.webp',
};

/// The icon asset for a feature id, or null when it has none yet.
String? featureIcon3dFor(String id) => featureIcon3d[id];
