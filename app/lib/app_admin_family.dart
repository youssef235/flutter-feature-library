/// Which admin family an app's data lives on, by template id.
///
/// The server keeps a family's routes apart: a store app's data answers on
/// `store-admin`, a restaurant's on `restaurant-admin`, a bookings app's on
/// `booking-admin`, and a path from another family is refused with
/// `403 NOT_APP_FAMILY`. Routes that exist on every family (notifications,
/// password resets) still have to name the app's own family, or the server
/// answers `403 FEATURE_NOT_ENABLED` for a store feature the app never had.
library;

String adminFamilyFor(String templateId) => switch (templateId) {
  'restaurant' => 'restaurant-admin',
  'bookings' => 'booking-admin',
  _ => 'store-admin',
};
