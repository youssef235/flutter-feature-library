/// What the server says about an order's prescription. The image itself is
/// never a URL: it is bytes behind an authenticated route, so nothing here
/// can be pasted into a browser or stored on the device.
class PrescriptionState {
  const PrescriptionState({required this.number, required this.hasPrescription});

  /// The number the customer quotes (SO-1043).
  final String number;

  final bool hasPrescription;

  static PrescriptionState fromJson(Map<String, dynamic> j) => PrescriptionState(
    number: (j['number'] ?? '').toString(),
    hasPrescription: j['hasPrescription'] == true,
  );
}

/// A prescription that could not be uploaded or read, in the words the
/// screens show. [code] is the server's own code when it sent one.
class PrescriptionException implements Exception {
  const PrescriptionException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'PrescriptionException($code): $message';
}
