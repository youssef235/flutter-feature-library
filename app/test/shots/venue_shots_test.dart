import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'shot_support.dart';

class _Missing implements BookingCatalogRepository {
  final _inner = FakeBookingCatalogRepository();
  @override
  Future<BookingHome> home() => _inner.home();
  @override
  Future<BookingServiceDetail> serviceDetail(String id) =>
      _inner.serviceDetail(id);
  @override
  Future<BookingSpecialist> specialist(String id) => _inner.specialist(id);
  @override
  Future<BookingVenueDetail> venueDetail(String id) =>
      throw const BookingCatalogException(
        'not_found',
        'المكان هذا غير موجود أو حُذف.',
      );
}

void main() {
  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(loadShotFonts);

  for (final c in [
    ('venue_full', 'bvn-elegance', false),
    ('venue_empty', 'bvn-smilecare', false),
    ('venue_404', 'bvn-gone', true),
  ]) {
    testWidgets(c.$1, (tester) async {
      final bus = EventBus();
      final cubit = BookingCatalogCubit(
        repository: c.$3 ? _Missing() : FakeBookingCatalogRepository(),
        eventBus: bus,
      );
      await shoot(
        tester,
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: BlocProvider.value(
            value: cubit,
            child: const BookingVenueScreen(),
          ),
        ),
        const Size(390, 844),
        '/tmp/shots/${c.$1}.png',
        before: () => cubit.openVenue(c.$2),
      );
    });
  }
}
