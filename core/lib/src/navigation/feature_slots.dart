import 'package:flutter/widgets.dart';

/// A named place in one feature's screen that another feature fills without
/// importing it (rule 11: a feature never imports another feature).
///
/// The screen that owns the place asks for it and shows nothing when the slot
/// is empty; the feature that fills it registers a builder when the host calls
/// [FeatureModule.init]. The names are constants here so both sides agree on
/// the string.
abstract final class FeatureSlots {
  /// The top of any home screen, whatever the template: store, restaurant,
  /// bookings or anything added later. A home reads this one slot and gets
  /// whatever a feature offers there, so a new template needs no constant of
  /// its own and no import of the feature that fills it.
  static const String homeTop = 'home.top';

  /// Directly under the header of a store's home screen. The banners feature
  /// fills this too, for hosts that already read it; new homes read [homeTop].
  static const String storeHomeTop = 'store.home.top';

  /// The same place on a restaurant menu.
  static const String menuHomeTop = 'catalog.home.top';

  /// The same place on a bookings home.
  static const String bookingHomeTop = 'booking.home.top';

  static final Map<String, WidgetBuilder> _builders = {};

  /// Fills [slot]; a second registration replaces the first.
  static void register(String slot, WidgetBuilder builder) {
    _builders[slot] = builder;
  }

  static void unregister(String slot) {
    _builders.remove(slot);
  }

  static bool has(String slot) => _builders.containsKey(slot);

  /// What to show in [slot], or null when nothing fills it.
  static Widget? widgetFor(BuildContext context, String slot) {
    final builder = _builders[slot];
    return builder == null ? null : builder(context);
  }
}
