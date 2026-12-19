import 'package:feature_prescription/feature_prescription.dart';
import 'package:image_picker/image_picker.dart';

/// The app's own picker for a prescription photo.
///
/// The prescription feature carries no picker plugin: it asks the host for
/// one image as bytes ([PrescriptionPicker]), so the same screen runs on a
/// phone with a camera, in the browser and in a test. This is the phone
/// side of that contract.
Future<PickedPrescription?> pickPrescriptionPhoto() async {
  // The prescription is a photo of paper the customer already has, so the
  // gallery comes first; a cancel returns null and the screen stays put
  // (falling back to the camera after a cancel would open a second sheet
  // the customer never asked for).
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 2400,
    imageQuality: 90,
  );
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  return PickedPrescription(
    bytes: bytes,
    filename: file.name,
    contentType: prescriptionContentType(file.name),
  );
}

/// The type the backend is told, from the file's own extension. The upload
/// route accepts image/*; an unknown extension is sent as JPEG, which is
/// what both phone cameras write.
String prescriptionContentType(String filename) {
  final name = filename.toLowerCase();
  if (name.endsWith('.png')) return 'image/png';
  if (name.endsWith('.gif')) return 'image/gif';
  if (name.endsWith('.webp')) return 'image/webp';
  if (name.endsWith('.heic') || name.endsWith('.heif')) return 'image/heic';
  return 'image/jpeg';
}
