import 'package:material_ui/material_ui.dart';

/// The one place a template's picture is chosen.
///
/// Youssef's three types have real art under `assets/templates/`. The eleven
/// types his guide lists are waiting for his generated pictures: until a line
/// lands here for one of them, its card draws a soft gradient and its own
/// icon, so the carousel reads as a set of types rather than blank squares.
/// Swapping one in is a single line.
const Map<String, String> templateArt = {
  'restaurant': 'assets/templates/restaurant.webp',
  'store': 'assets/templates/store.webp',
  'bookings': 'assets/templates/bookings.webp',
};

/// The icon a template without art shows in the middle of its gradient.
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
