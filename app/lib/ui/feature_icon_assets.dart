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
  'auth': 'assets/feature_icons/lock.png',
  'profile': 'assets/feature_icons/boy.png',
  'settings': 'assets/feature_icons/setting.png',
  'notifications': 'assets/feature_icons/megaphone.png',
  'theme_mode': 'assets/feature_icons/moon.png',
  'addresses': 'assets/feature_icons/location.png',

  // الحجز
  'booking_branches': 'assets/feature_icons/map-pin.png',
  'booking_catalog': 'assets/feature_icons/notebook.png',
  'booking_chat': 'assets/feature_icons/chat-bubble.png',
  'booking_flow': 'assets/feature_icons/calender.png',
  'booking_rating': 'assets/feature_icons/star.png',
  'booking_reminders': 'assets/feature_icons/clock.png',
  'booking_search': 'assets/feature_icons/zoom.png',
  'my_bookings': 'assets/feature_icons/file-text.png',
  'orders': 'assets/feature_icons/file-text.png',
  'rating': 'assets/feature_icons/star.png',

  // المطعم
  'catalog': 'assets/feature_icons/takeaway-cup.png',
  'cart': 'assets/feature_icons/bag.png',
  'favorites': 'assets/feature_icons/heart.png',
  'coupons': 'assets/feature_icons/card.png',
  'loyalty': 'assets/feature_icons/medal.png',
  'support': 'assets/feature_icons/chat-text.png',

  // المتجر
  'store_catalog': 'assets/feature_icons/cube.png',
  'store_cart': 'assets/feature_icons/bag.png',
  'store_coupons': 'assets/feature_icons/card.png',
  'store_favorites': 'assets/feature_icons/heart.png',
  'store_orders': 'assets/feature_icons/file-text.png',
  'store_payment': 'assets/feature_icons/wallet.png',
  'store_support': 'assets/feature_icons/chat-text.png',

  // الرئيسية
  'banners': 'assets/feature_icons/picture.png',
};

/// The icon asset for a feature id, or null when it has none yet.
String? featureIcon3dFor(String id) => featureIcon3d[id];
