import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/admin_collection.dart';
import '../../domain/repositories/admin_repository.dart';
import '../../admin_strings.dart';

enum AdminStatus { idle, loading, ready, failure }

/// State of one collection's record list.
final class AdminState {
  const AdminState({
    this.status = AdminStatus.idle,
    this.records = const [],
    this.deletingId,
    this.errorMessage,
  });

  final AdminStatus status;
  final List<AdminRecord> records;
  final String? deletingId;
  final String? errorMessage;

  AdminState copyWith({
    AdminStatus? status,
    List<AdminRecord>? records,
    String? Function()? deletingId,
    String? Function()? errorMessage,
  }) => AdminState(
    status: status ?? this.status,
    records: records ?? this.records,
    deletingId: deletingId != null ? deletingId() : this.deletingId,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );
}

/// Lists, refreshes and deletes the records of one collection of one app.
/// Pure UI + repository calls (rule 12).
final class AdminCubit extends Cubit<AdminState> {
  AdminCubit({
    required AdminRepository repository,
    required this.appId,
    required this.collection,
  }) : _repository = repository,
       super(const AdminState());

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

  Future<void> load() async {
    emit(state.copyWith(status: AdminStatus.loading));
    try {
      final records = await _repository.list(appId, collection.id);
      emit(
        state.copyWith(
          status: AdminStatus.ready,
          records: records,
          errorMessage: () => null,
        ),
      );
    } on AdminException catch (e) {
      emit(
        state.copyWith(
          status: AdminStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    }
  }

  /// The error screen's retry button.
  Future<void> retry() => load();

  Future<void> delete(String recordId) async {
    if (state.deletingId != null) return;
    emit(state.copyWith(deletingId: () => recordId, errorMessage: () => null));
    try {
      await _repository.delete(appId, collection.id, recordId);
      emit(
        state.copyWith(
          records: state.records
              .where((r) => r.id != recordId)
              .toList(growable: false),
          deletingId: () => null,
        ),
      );
    } on AdminException catch (e) {
      emit(
        state.copyWith(deletingId: () => null, errorMessage: () => _failure(e)),
      );
    }
  }
}
