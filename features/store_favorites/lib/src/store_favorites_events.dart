import 'package:app_core/app_core.dart';

/// Emitted when the user taps a favorite product card (design so1). The
/// host routes it to the product detail; this feature never imports the
/// catalog (rule 11).
final class StoreFavoriteProductOpened extends AppEvent {
  const StoreFavoriteProductOpened({required this.productId});

  final String productId;
}
