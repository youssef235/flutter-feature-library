import 'component_requires.dart';

/// Features every composed app gets whatever was selected (the same list as
/// `alwaysComposed` in tools/compose.dart; a test keeps the two equal).
const List<String> kAlwaysComposed = <String>['auth'];

/// The one answer to "which features will this app contain?": what the user
/// selected, the always-on ones, and everything they need, transitively
/// (the shared Resolver, the same data compose and the server use). The wizard
/// list, the live preview, the source export and the APK all use this set, so
/// they cannot drift apart. Sorted, without repeats. Throws
/// [RequirementsUnresolved] for a selection that cannot be built.
List<String> compositionClosure(
  Iterable<String> selected, {
  String target = '',
}) {
  final chosen = <String>{...kAlwaysComposed, ...selected};
  final all = <String>{
    ...chosen,
    ...missingRequirements(chosen, target: target),
  };
  return all.toList()..sort();
}
