import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/prescription.dart';
import '../../domain/repositories/prescription_repository.dart';
import '../../prescription_strings.dart';

/// What the upload screen shows: the last state the server gave, whether it
/// is working, and the reason when it refused.
class PrescriptionUploadState {
  const PrescriptionUploadState({
    this.hasPrescription = false,
    this.busy = false,
    this.error,
  });

  final bool hasPrescription;
  final bool busy;
  final String? error;

  PrescriptionUploadState copyWith({
    bool? hasPrescription,
    bool? busy,
    String? error,
    bool clearError = false,
  }) => PrescriptionUploadState(
    hasPrescription: hasPrescription ?? this.hasPrescription,
    busy: busy ?? this.busy,
    error: clearError ? null : (error ?? this.error),
  );
}

/// The customer's side: send one image for one order, and say what happened.
class PrescriptionCubit extends Cubit<PrescriptionUploadState> {
  PrescriptionCubit({
    required PrescriptionRepository repository,
    required this.userId,
    required this.number,
  }) : _repository = repository,
       super(const PrescriptionUploadState());

  final PrescriptionRepository _repository;
  final String userId;
  final String number;

  /// The largest image the backend accepts, checked here first so a 10 MB
  /// upload is not spent to learn it was too big.
  static const int maxBytes = 10 * 1024 * 1024;

  /// The types the backend accepts.
  static const List<String> allowedTypes = [
    'image/jpeg',
    'image/png',
    'image/gif',
    'image/webp',
    'image/heic',
  ];

  /// The refusal a file gets before it is sent, or null when it may go.
  static String? reject(
    List<int> bytes,
    String contentType, {
    PrescriptionStrings? strings,
  }) {
    final s = strings ?? PrescriptionStrings.forAppLanguage;
    if (!allowedTypes.contains(contentType)) return s.fileType;
    if (bytes.isEmpty) return s.emptyFile;
    if (bytes.length > maxBytes) return s.tooBig;
    return null;
  }

  Future<bool> upload({
    required List<int> bytes,
    required String filename,
    required String contentType,
  }) async {
    final refusal = reject(bytes, contentType);
    if (refusal != null) {
      emit(state.copyWith(error: refusal, busy: false));
      return false;
    }
    emit(state.copyWith(busy: true, clearError: true));
    try {
      final answer = await _repository.upload(
        userId,
        number,
        bytes: bytes,
        filename: filename,
        contentType: contentType,
      );
      emit(
        PrescriptionUploadState(
          hasPrescription: answer.hasPrescription,
          busy: false,
        ),
      );
      return answer.hasPrescription;
    } on PrescriptionException catch (e) {
      emit(state.copyWith(busy: false, error: e.message));
      return false;
    }
  }

  /// Reads whether this order already has a prescription.
  ///
  /// The screen trusted a flag on the order, and the orders route does not
  /// set it, so a customer who had just sent a photo reopened the screen and
  /// read the same invitation, with no sign the photo had arrived. The
  /// prescription route is the source of truth: an image means sent, and
  /// PRESCRIPTION_NOT_FOUND means the prompt, not a complaint.
  Future<void> loadSent() async {
    if (state.busy) return;
    emit(state.copyWith(busy: true, clearError: true));
    try {
      final bytes = await _repository.customerImage(userId, number);
      emit(PrescriptionUploadState(hasPrescription: bytes.isNotEmpty));
    } on PrescriptionException catch (e) {
      emit(
        PrescriptionUploadState(
          hasPrescription: false,
          error: e.code == 'PRESCRIPTION_NOT_FOUND' ? null : e.message,
        ),
      );
    }
  }

  /// The image the customer already sent, when there is one.
  Future<Uint8List?> image() async {
    if (!state.hasPrescription) return null;
    try {
      return await _repository.customerImage(userId, number);
    } on PrescriptionException catch (e) {
      emit(state.copyWith(error: e.message));
      return null;
    }
  }
}
