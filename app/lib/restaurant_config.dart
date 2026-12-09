import 'presets/presets.dart';

/// Sample-restaurant values (FE-9), the typed config of the restaurant
/// feature. Nothing on the store path or in the generated app reads them:
/// BuildConfig returns them only for the platform app and for a preset whose
/// data says `sampleRestaurant` (docs/presets), and an explicit
/// `BANNA_RESTAURANT_ID` / `BANNA_RESTAURANT_NAME` always wins.
class RestaurantDefaults {
  const RestaurantDefaults._();

  /// The sample restaurant name shown on checkout. The restaurant itself is
  /// never named by the app: the server picks it from the token.
  static const name = 'مطعم الشرق';

  /// The platform app (no template) and every preset that asks for it. The
  /// choice is preset data; this class holds no template name.
  static bool appliesTo(String template) =>
      template.isEmpty || (Presets.byId(template)?.sampleRestaurant ?? false);

  /// The restaurant id for [template]: only an explicit build-time value.
  /// Empty means "the restaurant of this app's token" (GET catalog/menu).
  static String idFor({required String template, required String env}) => env;

  /// The name shown on checkout for [template]: the build-time value, else
  /// the restaurant default for restaurant builds, else [appTitle].
  static String nameFor({
    required String template,
    required String env,
    required String appTitle,
  }) =>
      env.isNotEmpty
      ? env
      // The app's own name beats the template's sample name: a real order must
      // not be stamped with «مطعم الشرق» just because nothing was set at build.
      : (appTitle.isNotEmpty
            ? appTitle
            : (appliesTo(template) ? name : appTitle));
}
