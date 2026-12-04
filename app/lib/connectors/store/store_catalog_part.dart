import 'package:feature_store_catalog/feature_store_catalog.dart';

import '../store_part.dart';

/// The catalog's entry route (re)loads when it opens without content.
final class StoreCatalogPart extends StorePart {
  const StoreCatalogPart();

  @override
  String? get featureId => 'store_catalog';

  @override
  void ensureEntryLoaded(StoreWiring w) {
    final catalog = w.feature<StoreCatalogFeature>();
    if (catalog == null) return;
    if (catalog.cubit.state.status != StoreCatalogStatus.ready) {
      catalog.load();
    }
  }
}
