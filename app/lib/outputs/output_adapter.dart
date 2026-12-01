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
}
