import 'desktop/desktop_adapter.dart';
import 'ios/ios_adapter.dart';
import 'output_adapter.dart';
import 'web/web_adapter.dart';

export 'output_adapter.dart';

/// The adapters of the outputs that have their own folder. Android is the
/// engine's default output and has no adapter.
const List<OutputAdapter> outputAdapters = [
  WebAdapter(),
  DesktopAdapter(),
  IosAdapter(),
];

/// The adapter of [target], or null (android and unknown ids).
OutputAdapter? adapterFor(String target) {
  for (final a in outputAdapters) {
    if (a.target == target) return a;
  }
  return null;
}
