import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../shell/preview_shell.dart';
import 'presets.g.dart';

/// One tab of a preset's preview, as data: label, icon name, route.
class PresetTab {
  const PresetTab(this.label, this.labelEn, this.icon, this.route);

  /// The tab's words in Arabic, then in English: platform chrome, so it
  /// follows the app's language, never the device's.
  final String label;
  final String labelEn;
  final String icon;
  final String route;
}

/// A named preset's preview data (P2-E step 2). Data, not code: the source is
/// `docs/presets/<id>.json`, turned into `presets.g.dart` by
/// `tools/gen_presets.py`. [previewAppId] is the template app a preview signs
/// in to, or null when the preview needs no app session.
class Preset {
  const Preset({
    required this.id,
    required this.previewAppId,
    required this.sampleRestaurant,
    this.sampleStore = false,
    this.icon = 'add_box_outlined',
    this.components = const [],
    this.openComponents = false,
    required this.tabs,
  });
  final String id;
  final String? previewAppId;

  /// True when builds of this preset load the sample restaurant (the data of
  /// `RestaurantDefaults`) unless an explicit id is set at build time.
  final bool sampleRestaurant;

  /// True when this template's preview may show the store's own sample content
  /// (its banner and product photos). Data from `docs/presets/<id>.json`, so
  /// nothing in the app compares a template name to a literal.
  final bool sampleStore;

  /// Icon name (see [Presets.icons]) the builder shows for this template.
  final String icon;

  /// The feature ids of the template (docs/presets `components`).
  final List<String> components;

  /// True for the empty template: the owner picks the features, so the preset
  /// list above is only where the wizard starts, never a limit.
  final bool openComponents;

  final List<PresetTab> tabs;
}

/// The presets the preview knows. Nothing here branches on a preset id.
class Presets {
  const Presets._();

  static List<Preset> _all = builtInPresets;

  static List<Preset> get all => _all;

  /// Test seam: replaces the presets (null restores the built-in ones).
  @visibleForTesting
  static void debugSet(List<Preset>? presets) =>
      _all = presets ?? builtInPresets;

  static Preset? byId(String id) {
    for (final p in _all) {
      if (p.id == id) return p;
    }
    return null;
  }

  static bool has(String id) => byId(id) != null;

  /// Whether the preview of [templateId] may wear the store's sample content.
  /// An unknown or missing template says no: a template that never asked for
  /// the store's marketing must not inherit it.
  static bool showsStoreSample(String? templateId) {
    if (templateId == null) return false;
    return byId(templateId)?.sampleStore ?? false;
  }

  /// The word the store catalog's search bar offers in this template.
  /// A pharmacy sells medicine, not pieces and brands: the hint is the first
  /// line a customer reads, so the template that mounted the catalog says it.
  /// Null lets the feature keep its own fallback.
  static String? storeSearchHint(String? templateId) => switch (templateId) {
    'store' => 'دور على قطعة أو ماركة',
    'pharmacy' => 'دور على دوا أو منتج',
    _ => null,
  };

  /// Preset id -> preview tabs.
  /// A preset with no tabs has no preview and is left out.
  static Map<String, List<PreviewTab>> get tabs => {
    for (final p in _all)
      if (p.tabs.isNotEmpty) p.id: [for (final t in p.tabs) _tab(t)],
  };

  /// Preset ids whose preview needs an app session -> the template app id.
  static Map<String, String> get appIds => {
    for (final p in _all)
      if (p.previewAppId != null) p.id: p.previewAppId!,
  };

  static PreviewTab _tab(PresetTab t) => PreviewTab(
    t.label,
    iconFor(t.icon),
    t.route,
    labelEn: t.labelEn,
    iconKey: uiIconKeyFor(iconKeys[t.icon]) ?? iconKeys[t.icon],
  );

  /// Which icon of the designer's set draws a preset tab. A name missing here
  /// keeps its Material glyph, so a new preset never breaks.
  static const Map<String, String> iconKeys = {
    'home_rounded': 'home',
    'home_outlined': 'home',
    'event_note_rounded': 'orders',
    'person_rounded': 'profile',
    'person_outline': 'profile',
    'grid_view_rounded': 'catalog',
    'grid_view_outlined': 'catalog',
    'layers_outlined': 'catalog',
    'add_box_outlined': 'catalog',
    'storefront_rounded': 'store_catalog',
    'shopping_cart_rounded': 'cart',
    'receipt_long_rounded': 'orders',
    'restaurant_menu_rounded': 'catalog',
    'restaurant_menu': 'catalog',
    'favorite_rounded': 'favorites',
    'favorite_border': 'favorites',
    'event_available': 'booking_flow',
  };

  /// The icon names a preset may use. A name outside this list is a data
  /// error: the generator test fails, and the tab falls back to a dot.
  static const Map<String, IconData> icons = {
    'home_rounded': Icons.home_rounded,
    'event_note_rounded': Icons.event_note_rounded,
    'person_rounded': Icons.person_rounded,
    'grid_view_rounded': Icons.grid_view_rounded,
    'storefront_rounded': Icons.storefront_rounded,
    'shopping_cart_rounded': Icons.shopping_cart_rounded,
    'receipt_long_rounded': Icons.receipt_long_rounded,
    'restaurant_menu_rounded': Icons.restaurant_menu_rounded,
    'favorite_rounded': Icons.favorite_rounded,
    'restaurant_menu': Icons.restaurant_menu,
    'layers_outlined': Icons.layers_outlined,
    'event_available': Icons.event_available,
    'add_box_outlined': Icons.add_box_outlined,
    // The store nav is drawn in outline: the approved home render.
    'home_outlined': Icons.home_outlined,
    'grid_view_outlined': Icons.grid_view_outlined,
    'favorite_border': Icons.favorite_border,
    'person_outline': Icons.person_outline,
  };

  static IconData iconFor(String name) => icons[name] ?? Icons.circle;

  /// The builder's icon for template [id]; a plain box for an unknown id.
  static IconData templateIconFor(String id) =>
      iconFor(byId(id)?.icon ?? 'add_box_outlined');
}
