/// How a host app hands a prescription photo to this feature.
///
/// The feature module itself carries no camera or gallery plugin: a host that
/// wants the upload mounts one (image_picker or its own picker) and passes a
/// [PrescriptionPicker] in [StoreOrdersConfig]. Apps that do not use
/// prescriptions therefore carry no extra plugin, and nothing native has to be
/// configured for the apps that do beyond what their own picker needs.
library;

/// One photo, already read into memory by the host.
final class PickedPhoto {
  const PickedPhoto({required this.bytes, required this.contentType});

  final List<int> bytes;

  /// The type the picker believes it has, such as `image/jpeg`. The server
  /// sniffs the bytes and stores what they actually are.
  final String contentType;
}

/// Supplies the photo; returns null when the customer backs out.
abstract interface class PrescriptionPicker {
  Future<PickedPhoto?> pick();
}
