import 'package:app_core/app_core.dart';
import 'package:feature_booking_branches/feature_booking_branches.dart';
import 'package:flutter_test/flutter_test.dart';

/// The live `/api/v1/booking-branches` payload carries `distanceKm: null`,
/// `mapX: 0.0`, `mapY: 0.0` for a branch with no coordinates yet. The DTO
/// used to cast those as `num`, so the parse threw a TypeError that escaped
/// the cubit's `on BookingBranchesException` and left the branch map on an
/// endless spinner.
class _Api implements ApiClient {
  _Api(this.payload);

  final Map<String, dynamic> payload;

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? headers,
  }) async => payload;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

Map<String, dynamic> _branch(Map<String, dynamic> overrides) => {
  'branches': [
    {
      'id': 'bvn-elegance',
      'name': 'صالون إليجانس',
      'address': 'حلاقة + عناية',
      'distanceKm': null,
      'closesAt': 'أقرب موعد ٤:٣٠ م',
      'open': true,
      'mapX': 0.0,
      'mapY': 0.0,
      ...overrides,
    },
  ],
};

void main() {
  test('a branch without coordinates still parses', () async {
    final repo = SpringBootBookingBranchesRepository(
      apiClient: _Api(_branch({})),
    );
    final items = await repo.list();
    expect(items.single.id, 'bvn-elegance');
    expect(items.single.distanceKm, 0);
    expect(items.single.mapX, 0);
  });

  test('a malformed payload becomes a retryable failure, not a spinner', () {
    final repo = SpringBootBookingBranchesRepository(
      apiClient: _Api(_branch({'distanceKm': 'far'})),
    );
    expect(
      () => repo.list(),
      throwsA(
        isA<BookingBranchesException>().having(
          (e) => e.message,
          'message',
          genericServerMessage,
        ),
      ),
    );
  });
}
