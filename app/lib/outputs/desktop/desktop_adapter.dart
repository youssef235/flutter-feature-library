import '../output_adapter.dart';

/// The desktop output (Windows, macOS). No feature declares it yet, so
/// nothing ships on it until a feature is verified and added to
/// docs/platform_support.json.
class DesktopAdapter extends OutputAdapter {
  const DesktopAdapter();

  @override
  String get target => 'desktop';
}
