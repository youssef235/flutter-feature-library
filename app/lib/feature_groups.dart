import 'feature_groups.g.dart';

/// The loader group of [featureId], read from the feature's manifest `group`
/// (P2-E step 3). A feature with no manifest entry is an error: nothing is
/// silently treated as another group's feature.
String loaderGroupOf(String featureId) {
  final g = featureGroups[featureId];
  if (g == null) {
    throw StateError('feature "$featureId" has no group in the manifests');
  }
  return g;
}
