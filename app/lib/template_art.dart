import 'package:material_ui/material_ui.dart';

/// The one place a template's picture is chosen: a template id to its asset.
///
/// Every type in the carousel has Youssef's own picture. A type added without
/// a line here still gets a card: it draws its own colour and its icon from
/// [templateGlyph], so the carousel never shows an empty square.
const Map<String, String> templateArt = {
  'restaurant': 'assets/templates/restaurant.webp',
  'store': 'assets/templates/store.webp',
  'bookings': 'assets/templates/bookings.webp',
  'delivery': 'assets/templates/delivery.webp',
  'clinic': 'assets/templates/clinic.webp',
  'realestate': 'assets/templates/realestate.webp',
  'education': 'assets/templates/education.webp',
  'marketplace': 'assets/templates/marketplace.webp',
  'wallet': 'assets/templates/wallet.webp',
  'crm': 'assets/templates/crm.webp',
  'homeservices': 'assets/templates/homeservices.webp',
  'islamic': 'assets/templates/islamic.webp',
  'fitness': 'assets/templates/fitness.webp',
  'travel': 'assets/templates/travel.webp',
};

/// The icon a template without a picture shows in the middle of its gradient.
const Map<String, IconData> templateGlyph = {
  'delivery': Icons.delivery_dining_rounded,
  'clinic': Icons.medical_services_outlined,
  'realestate': Icons.apartment_rounded,
  'education': Icons.school_outlined,
  'marketplace': Icons.storefront_outlined,
  'wallet': Icons.account_balance_wallet_outlined,
  'crm': Icons.business_center_outlined,
  'homeservices': Icons.handyman_outlined,
  'islamic': Icons.mosque_outlined,
  'fitness': Icons.fitness_center_rounded,
  'travel': Icons.flight_takeoff_rounded,
};

bool templateHasArt(String id) => templateArt.containsKey(id);
