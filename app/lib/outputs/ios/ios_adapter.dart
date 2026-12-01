import '../output_adapter.dart';

/// The iOS output: the same Flutter code. Signing and the paid Apple account
/// belong to the customer and are not part of the engine. No feature
/// declares it yet, so nothing ships on it until a feature is verified and
/// added to docs/platform_support.json.
class IosAdapter extends OutputAdapter {
  const IosAdapter();

  @override
  String get target => 'ios';
}
