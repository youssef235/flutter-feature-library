part of 'booking_catalog_cubit.dart';

enum BookingCatalogStatus { loading, ready, failure }

/// Immutable view model for the booking catalog screens.
final class BookingCatalogState {
  const BookingCatalogState({
    this.status = BookingCatalogStatus.loading,
    this.home,
    this.serviceStatus = BookingCatalogStatus.loading,
    this.service,
    this.selectedPackageIndex = -1,
    this.specialistStatus = BookingCatalogStatus.loading,
    this.specialist,
    this.errorMessage,
  });

  final BookingCatalogStatus status;
  final BookingHome? home;

  final BookingCatalogStatus serviceStatus;
  final BookingServiceDetail? service;
  final int selectedPackageIndex;

  final BookingCatalogStatus specialistStatus;
  final BookingSpecialist? specialist;

  final String? errorMessage;

  BookingCatalogState copyWith({
    BookingCatalogStatus? status,
    BookingHome? home,
    BookingCatalogStatus? serviceStatus,
    BookingServiceDetail? service,
    int? selectedPackageIndex,
    BookingCatalogStatus? specialistStatus,
    BookingSpecialist? specialist,
    String? Function()? errorMessage,
  }) =>
      BookingCatalogState(
        status: status ?? this.status,
        home: home ?? this.home,
        serviceStatus: serviceStatus ?? this.serviceStatus,
        service: service ?? this.service,
        selectedPackageIndex:
            selectedPackageIndex ?? this.selectedPackageIndex,
        specialistStatus: specialistStatus ?? this.specialistStatus,
        specialist: specialist ?? this.specialist,
        errorMessage:
            errorMessage != null ? errorMessage() : this.errorMessage,
      );
}
