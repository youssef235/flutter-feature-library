import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../booking_catalog_strings.dart';
import '../../domain/entities/booking_home.dart';
import '../../domain/entities/booking_service_detail.dart';
import '../../domain/entities/booking_specialist.dart';
import '../../domain/entities/booking_venue_detail.dart';
import '../../domain/repositories/booking_catalog_repository.dart';
import '../../booking_catalog_events.dart';

part 'booking_catalog_state.dart';

/// Coordinates the booking catalog (designs b1-b3): the home bundle,
/// one service's detail with its selected package, and one specialist's
/// profile. Pure UI + events (rule 12): booking steps leave as events;
/// the cubit never knows about the booking flow.
final class BookingCatalogCubit extends Cubit<BookingCatalogState> {
  BookingCatalogCubit({
    required BookingCatalogRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const BookingCatalogState());

  final BookingCatalogRepository _repository;
  final EventBus _eventBus;

  /// The customer's words for a failure: the code picks the sentence in
  /// the app's own language, so an English app never reads Arabic.
  String _failure(BookingCatalogException e) {
    // Arabic keeps the repository's own words, letter for letter. An English
    // app gets the sentence the code names.
    if (AppMoney.language.isArabic) return e.message;
    final s = BookingCatalogStrings.forAppLanguage;
    return switch (e.code) {
      final code when code.endsWith('not_found') => s.notFound,
      _ => e.message,
    };
  }

  Future<void> Function()? _retryLoad;

  /// Re-runs the last load that was started; the screen's retry button.
  Future<void> retry() async => _retryLoad?.call();

  /// Loads the home bundle (design b1).
  Future<void> load() async {
    _retryLoad = () => load();
    emit(state.copyWith(status: BookingCatalogStatus.loading));
    try {
      final home = await _repository.home().timeout(
        const Duration(seconds: 25),
      );
      emit(state.copyWith(status: BookingCatalogStatus.ready, home: home));
    } on BookingCatalogException catch (e) {
      emit(
        state.copyWith(
          status: BookingCatalogStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: BookingCatalogStatus.failure,
          errorMessage: () => BookingCatalogStrings.forAppLanguage.loadFailed,
        ),
      );
    }
  }

  /// Re-reads the home bundle without blanking the page (tab came back, app
  /// resumed, or the customer pulled down). A failure keeps what is shown.
  Future<void> refresh() async {
    if (state.status != BookingCatalogStatus.ready) return load();
    try {
      final home = await _repository.home().timeout(
        const Duration(seconds: 25),
      );
      if (isClosed) return;
      emit(state.copyWith(status: BookingCatalogStatus.ready, home: home));
    } catch (_) {
      // Keep the page the customer is on; the next pull tries again.
    }
  }

  /// Loads one service's detail (design b2) and resets the selected
  /// package to the design's middle pick.
  Future<void> openService(String serviceId) async {
    _retryLoad = () => openService(serviceId);
    emit(state.copyWith(serviceStatus: BookingCatalogStatus.loading));
    try {
      final detail = await _repository.serviceDetail(serviceId);
      final middle = detail.packages.length ~/ 2;
      emit(
        state.copyWith(
          serviceStatus: BookingCatalogStatus.ready,
          service: detail,
          selectedPackageIndex: detail.packages.isEmpty ? -1 : middle,
        ),
      );
      _eventBus.emit(BookingServiceOpened(serviceId: serviceId));
    } on BookingCatalogException catch (e) {
      emit(
        state.copyWith(
          serviceStatus: BookingCatalogStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    }
  }

  /// Selects a package on the open service detail (design b2).
  void selectPackage(int index) {
    final service = state.service;
    if (service == null || index < 0 || index >= service.packages.length) {
      return;
    }
    emit(state.copyWith(selectedPackageIndex: index));
  }

  /// The اختار الموعد CTA (design b2): leaves as an event; the booking
  /// flow feature picks it up on the bus (rule 11).
  void requestSlotSelection() {
    final service = state.service;
    final index = state.selectedPackageIndex;
    if (service == null || index < 0) return;
    final selected = service.packages[index];
    _eventBus.emit(
      BookingSlotSelectionRequested(
        serviceId: service.id,
        packageName: selected.name,
        priceEgp: selected.priceEgp,
        venueName: service.venueName,
        durationMin: selected.durationMin,
        specialistName: service.specialistName,
      ),
    );
  }

  /// Bottom tabs, avatar, search: leaves as an event for the host. A
  /// specialty tile passes its name so the host can pre-fill the search.
  void navigate(BookingNavDestination destination, {String? query}) => _eventBus
      .emit(BookingNavRequested(destination: destination, query: query));

  /// Loads one specialist's profile (design b3).
  Future<void> openSpecialist(String specialistId) async {
    _retryLoad = () => openSpecialist(specialistId);
    emit(state.copyWith(specialistStatus: BookingCatalogStatus.loading));
    try {
      final specialist = await _repository.specialist(specialistId);
      emit(
        state.copyWith(
          specialistStatus: BookingCatalogStatus.ready,
          specialist: specialist,
        ),
      );
      _eventBus.emit(BookingSpecialistOpened(specialistId: specialistId));
    } on BookingCatalogException catch (e) {
      emit(
        state.copyWith(
          specialistStatus: BookingCatalogStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    }
  }

  /// The احجز مع <name> CTA (design b3): books the specialist's first
  /// service with them, through the same slot-selection event the service
  /// detail emits, so the host's wiring (never an import, rule 11) starts
  /// the flow. A specialist without services keeps the CTA hidden, so the
  /// event is never orphaned.
  void requestBookingWithSpecialist() {
    final specialist = state.specialist;
    if (specialist == null) return;
    _eventBus.emit(BookingWithSpecialistRequested(specialistId: specialist.id));
    SpecialistService? service;
    for (final s in specialist.services) {
      if (s.id.isNotEmpty) {
        service = s;
        break;
      }
    }
    if (service == null) return;
    _eventBus.emit(
      BookingSlotSelectionRequested(
        serviceId: service.id,
        packageName: service.name,
        priceEgp: service.priceEgp,
        venueName: specialist.venueName,
        durationMin: service.durationMin,
        specialistName: specialist.name,
      ),
    );
  }

  /// A nearby venue card tap (design b1 قريب منك): loads that venue's
  /// detail. The id always comes from the tapped card, never a constant.
  Future<void> openVenue(String venueId) async {
    _retryLoad = () => openVenue(venueId);
    emit(
      state.copyWith(
        venueStatus: BookingCatalogStatus.loading,
        clearVenue: true,
      ),
    );
    try {
      final venue = await _repository
          .venueDetail(venueId)
          .timeout(const Duration(seconds: 25));
      emit(
        state.copyWith(venueStatus: BookingCatalogStatus.ready, venue: venue),
      );
      _eventBus.emit(BookingVenueOpened(venueId: venueId));
    } on BookingCatalogException catch (e) {
      emit(
        state.copyWith(
          venueStatus: BookingCatalogStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          venueStatus: BookingCatalogStatus.failure,
          errorMessage: () =>
              BookingCatalogStrings.forAppLanguage.venueLoadFailed,
        ),
      );
    }
  }
}
