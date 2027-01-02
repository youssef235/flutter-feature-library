import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../admin_strings.dart';
import '../../domain/entities/admin_collection.dart';
import '../../domain/repositories/admin_repository.dart';

/// State of the add/edit form.
final class AdminFormState {
  const AdminFormState({
    required this.record,
    this.saving = false,
    this.uploading = false,
    this.saved,
    this.errorMessage,
    this.missing = const {},
  });

  final AdminRecord record;
  final bool saving;
  final bool uploading;

  /// Set once the backend accepted the record.
  final AdminRecord? saved;
  final String? errorMessage;

  /// Required field keys left empty on the last save attempt.
  final Set<String> missing;

  AdminFormState copyWith({
    AdminRecord? record,
    bool? saving,
    bool? uploading,
    AdminRecord? saved,
    String? Function()? errorMessage,
    Set<String>? missing,
  }) => AdminFormState(
    record: record ?? this.record,
    saving: saving ?? this.saving,
    uploading: uploading ?? this.uploading,
    saved: saved ?? this.saved,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    missing: missing ?? this.missing,
  );
}

/// Edits one record and saves it. Empty strings are sent as null so a
/// cleared icon or image falls back to the neutral placeholder.
final class AdminFormCubit extends Cubit<AdminFormState> {
  AdminFormCubit({
    required AdminRepository repository,
    required this.appId,
    required this.collection,
    AdminRecord? initial,
  }) : _repository = repository,
       super(AdminFormState(record: initial ?? const AdminRecord()));

  /// The owner's words for a failure. Arabic keeps the repository's own
  /// sentence, letter for letter; an English app reads the one the code names.
  String _failure(AdminException e) {
    if (AppMoney.language.isArabic) return e.message;
    final s = AdminStrings.forAppLanguage;
    return switch (e.code) {
      'server' => s.serverUnreachable,
      'not_found' => s.itemNotFound,
      _ => e.message,
    };
  }


  final AdminRepository _repository;
  final String appId;
  final AdminCollection collection;

  void setValue(String key, Object? value) {
    final v = value is String && value.trim().isEmpty ? null : value;
    emit(
      state.copyWith(
        record: state.record.withValue(key, v),
        missing: {...state.missing}..remove(key),
      ),
    );
  }

  Future<void> uploadImage(AdminPickedImage image, String fieldKey) async {
    if (state.uploading) return;
    emit(state.copyWith(uploading: true, errorMessage: () => null));
    try {
      final url = await _repository.uploadImage(appId, image);
      emit(
        state.copyWith(
          record: state.record.withValue(fieldKey, url),
          uploading: false,
        ),
      );
    } on AdminException catch (e) {
      emit(state.copyWith(uploading: false, errorMessage: () => _failure(e)));
    }
  }

  Future<void> save() async {
    if (state.saving) return;
    final missing = {
      for (final f in collection.fields)
        if (f.required && state.record.values[f.key] == null) f.key,
    };
    if (missing.isNotEmpty) {
      emit(
        state.copyWith(
          missing: missing,
          errorMessage: () => AdminStrings.forAppLanguage.requiredFields,
        ),
      );
      return;
    }
    emit(state.copyWith(saving: true, errorMessage: () => null));
    try {
      final saved = await _repository.save(appId, collection.id, state.record);
      emit(state.copyWith(saving: false, saved: saved));
    } on AdminException catch (e) {
      emit(state.copyWith(saving: false, errorMessage: () => _failure(e)));
    }
  }
}
