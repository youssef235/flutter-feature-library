import '../platform_targets.g.dart';

/// One delivery output of the shared engine (web, desktop, ios). The engine
/// is the same for every output; an adapter only holds what is specific to
/// its output: which features can ship on it and, later, its own tweaks
/// (for example wider layouts for the web). Each output has its own folder
/// under `lib/outputs/`. An adapter never changes the build pipeline.
abstract class OutputAdapter {
  const OutputAdapter();

  /// One of [outputTargets].
  String get target;

  /// True when [featureId] is declared for this output (its manifest
  /// `targets` plus docs/platform_support.json). An unknown feature is not
  /// supported.
  bool supports(String featureId) =>
      featureTargets[featureId]?.contains(target) ?? false;

  /// The ids of [featureIds] that cannot ship on this output, in input order.
  List<String> unsupported(Iterable<String> featureIds) => [
    for (final id in featureIds)
      if (!supports(id)) id,
  ];

  /// The display variant [featureId] declares for this output, or null for
  /// its default look. The app kind (for example `store`, `restaurant`,
  /// `clinic`) wins over the platform: a feature may declare both
  /// `kind:store` and the platform id in docs/platform_support.json.
  /// Declaring a variant does not build one: each output and app kind adds
  /// its variants step by step.
  String? variantFor(String featureId, {String? kind}) =>
      pickVariant(featureVariants, featureId, target, kind);

  /// The variant rule on any table (the generated one in the app, a fixture
  /// in tests): app kind first, then platform, else null.
  static String? pickVariant(
    Map<String, Map<String, String>> table,
    String featureId,
    String target,
    String? kind,
  ) {
    final by = table[featureId];
    if (by == null) return null;
    return (kind == null ? null : by['kind:$kind']) ?? by[target];
  }
}
