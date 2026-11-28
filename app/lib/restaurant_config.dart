/// Values that belong to the restaurant template only (FE-9). Nothing on the
/// store path or in the generated app reads them: BuildConfig returns them
/// only for the platform app and for `template == restaurant`, and an
/// explicit `BANNA_RESTAURANT_ID` / `BANNA_RESTAURANT_NAME` always wins.
class RestaurantDefaults {
  const RestaurantDefaults._();

  /// The sample restaurant the legacy platform/restaurant build loads.
  static const id = 'rest-sharq';
  static const name = 'مطعم الشرق';

  static bool appliesTo(String template) =>
      template.isEmpty || template == 'restaurant';

  /// The restaurant id for [template]: the build-time value, else the
  /// restaurant default for restaurant builds, else empty (no restaurant).
  static String idFor({required String template, required String env}) =>
      env.isNotEmpty ? env : (appliesTo(template) ? id : '');

  /// The name shown on checkout for [template]: the build-time value, else
  /// the restaurant default for restaurant builds, else [appTitle].
  static String nameFor({
    required String template,
    required String env,
    required String appTitle,
  }) => env.isNotEmpty ? env : (appliesTo(template) ? name : appTitle);
}
