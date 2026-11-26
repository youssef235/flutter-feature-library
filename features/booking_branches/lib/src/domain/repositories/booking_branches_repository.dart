import '../entities/branch.dart';

abstract interface class BookingBranchesRepository {
  Future<List<Branch>> list();
}

final class BookingBranchesException implements Exception {
  const BookingBranchesException(this.message);

  final String message;

  @override
  String toString() => 'BookingBranchesException: $message';
}
