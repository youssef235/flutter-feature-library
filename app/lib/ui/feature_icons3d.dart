// 3D icon set for the platform's own cards (Atelier).
//
// Source: design/assets3d delivered Dec 7 2026 — 35 transparent 128px PNGs,
// 34 from 3dicons (CC0) and fl-cart from Fluent UI Emoji (MIT). The licence
// texts ship beside the images in assets/icons3d/. The file name is not the
// feature id (cart -> fl-cart.png), so this table is the reference.

/// Feature id -> 3D icon asset.
const Map<String, String> featureIcon3dPaths = <String, String>{
  'catalog': 'assets/icons3d/3d-cup.png',
  'store_catalog': 'assets/icons3d/3d-can.png',
  'cart': 'assets/icons3d/fl-cart.png',
  'store_cart': 'assets/icons3d/3d-bucket.png',
  'orders': 'assets/icons3d/3d-notebook.png',
  'store_orders': 'assets/icons3d/3d-folder.png',
  'addresses': 'assets/icons3d/3d-map-pin.png',
  'auth': 'assets/icons3d/3d-key.png',
  'store_payment': 'assets/icons3d/3d-card.png',
  'coupons': 'assets/icons3d/3d-gift.png',
  'store_coupons': 'assets/icons3d/3d-money-bag.png',
  'rating': 'assets/icons3d/3d-star.png',
  'booking_branches': 'assets/icons3d/3d-flag.png',
  'booking_catalog': 'assets/icons3d/3d-file-text.png',
  'booking_flow': 'assets/icons3d/3d-forward.png',
  'booking_search': 'assets/icons3d/3d-zoom.png',
  'booking_reminders': 'assets/icons3d/3d-clock.png',
  'booking_chat': 'assets/icons3d/3d-chat.png',
  'my_bookings': 'assets/icons3d/3d-tick.png',
  'booking_rating': 'assets/icons3d/3d-medal.png',
  'favorites': 'assets/icons3d/3d-bookmark-fav.png',
  'store_favorites': 'assets/icons3d/3d-heart.png',
  'notifications': 'assets/icons3d/3d-megaphone.png',
  'loyalty': 'assets/icons3d/3d-coin.png',
  'support': 'assets/icons3d/3d-chat-bubble.png',
  'store_support': 'assets/icons3d/3d-headphone.png',
  'profile': 'assets/icons3d/3d-boy.png',
  'settings': 'assets/icons3d/3d-setting.png',
  'theme_mode': 'assets/icons3d/3d-moon.png',
};

/// A template's 3D icon, keyed by the icon name the preset itself declares
/// (docs/presets/*.json `icon`). A template without an entry keeps its drawn
/// icon; the custom "blank" template has no 3D icon on purpose.
const Map<String, String> templateArtByIconName = <String, String>{
  'restaurant_menu': 'assets/icons3d/3d-takeaway-cup.png',
  'layers_outlined': 'assets/icons3d/3d-bag.png',
  'event_available': 'assets/icons3d/3d-calender.png',
};
