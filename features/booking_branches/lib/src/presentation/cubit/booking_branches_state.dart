part of 'booking_branches_cubit.dart';

enum BookingBranchesStatus { loading, ready, failure }

final class BookingBranchesState {
  const BookingBranchesState({
    this.status = BookingBranchesStatus.loading,
    this.branches = const [],
    this.selectedId,
    this.errorMessage,
  });

  final BookingBranchesStatus status;
  final List<Branch> branches;
  final String? selectedId;
  final String? errorMessage;

  Branch? get selected => branches
      .where((b) => b.id == selectedId)
      .cast<Branch?>()
      .firstOrNull;

  BookingBranchesState copyWith({
    BookingBranchesStatus? status,
    List<Branch>? branches,
    String? selectedId,
    String? Function()? errorMessage,
  }) =>
      BookingBranchesState(
        status: status ?? this.status,
        branches: branches ?? this.branches,
        selectedId: selectedId ?? this.selectedId,
        errorMessage:
            errorMessage != null ? errorMessage() : this.errorMessage,
      );
}
