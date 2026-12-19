// Step 6 (P2-E): the values the AppTemplate consts had BEFORE they became
// preset data (docs/presets/*.json). Copied literally from the old code.
// If a preset value changes on purpose, this table changes in the same commit.
const oldTemplates = <String, Map<String, Object>>{
  'restaurant': {
    'title': 'مطعم وتوصيل',
    'kind': 'مطعم وتوصيل',
    'blurb': 'قائمة طعام، سلة، دفع، تتبّع الطلب، مفضلة وكوبونات.',
    'previewFeature': 'catalog',
    'screens': 26,
    'color': 0xFFFB923C,
    'components': [
      'auth',
      'catalog',
      'cart',
      'orders',
      'favorites',
      'rating',
      'addresses',
      'coupons',
      'loyalty',
      'support',
    ],
  },
  'store': {
    'title': 'متجر إلكتروني',
    'kind': 'متجر إلكتروني',
    'blurb': 'كتالوج منتجات، سلة، دفع، طلبات وكوبونات ودعم.',
    'previewFeature': 'store_catalog',
    'screens': 24,
    'color': 0xFF8B5CF6,
    'components': [
      'auth',
      'store_catalog',
      'store_cart',
      'store_payment',
      'store_orders',
      'store_favorites',
      'store_coupons',
      'store_support',
      // addresses is a shared feature: a store app gets it too, the same way
      // a restaurant app does.
      'addresses',
      'notifications',
      'profile',
      'settings',
    ],
  },
  'bookings': {
    'title': 'حجوزات ومواعيد',
    'kind': 'حجوزات ومواعيد',
    'blurb': 'كتالوج خدمات، حجز بخطوات، تذكيرات، فروع ودردشة.',
    'previewFeature': 'booking_catalog',
    'screens': 22,
    'color': 0xFF38BDF8,
    'components': [
      'auth',
      'booking_catalog',
      'booking_flow',
      // Added after the freeze: the clinic template's deposit step. The
      // bookings preset now carries it, which is the only component that
      // changed since these values were frozen.
      'booking_payment',
      'my_bookings',
      'booking_reminders',
      'booking_rating',
      'booking_search',
      'booking_branches',
      'booking_chat',
    ],
  },
  'blank': {
    'title': 'تطبيق فارغ',
    'kind': 'تطبيق مخصص',
    'blurb': 'ابدأ بالحسابات والإشعارات وأضف المكوّنات اللي تحتاجها.',
    'previewFeature': 'auth',
    'screens': 6,
    'color': 0xFF2DD4BF,
    'components': ['auth', 'profile', 'settings', 'notifications'],
  },
};
