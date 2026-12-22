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
  test('a branch with no address yet parses as empty, not a crash', () {
    final branches = BranchesDto.fromJson({
      'branches': [
        {
          'id': 'bvn-1',
          'name': 'صالون',
          'address': null,
          'closesAt': '١١ م',
          'open': true,
        },
      ],
    });
    expect(branches.single.address, '');
  });

  test('a branch whose address is an empty or blank string parses as empty', () {
    for (final value in ['', '   ']) {
      final branches = BranchesDto.fromJson({
        'branches': [
          {
            'id': 'bvn-1',
            'name': 'صالون',
            'address': value,
            'closesAt': '١١ م',
            'open': true,
          },
        ],
      });
      expect(branches.single.address, '', reason: 'address: "$value"');
    }
  });

  test('a pin arrives as lat/lon and drives the map spot', () {
    final branches = BranchesDto.fromJson({
      'branches': [
        {
          'id': 'a',
          'name': 'أ',
          'address': 'ش ١',
          'distanceKm': null,
          'closesAt': '١١ م',
          'open': true,
          'mapX': 0.0,
          'mapY': 0.0,
          'lat': 30.06,
          'lon': 31.22,
        },
        {
          'id': 'b',
          'name': 'ب',
          'address': 'ش ٢',
          'distanceKm': null,
          'closesAt': '١٠ م',
          'open': true,
          'mapX': 0.0,
          'mapY': 0.0,
          'lat': 30.10,
          'lon': 31.34,
        },
      ],
    });
    expect(branches.first.hasPin, isTrue);
    final spots = branchPinSpots(branches);
    // Inset by the edge pad so the outermost pin stays inside the map box.
    expect(spots['a']!.x, closeTo(.08, 1e-9));
    expect(spots['a']!.y, closeTo(.80, 1e-9));
    expect(spots['b']!.x, closeTo(.92, 1e-9));
    expect(spots['b']!.y, closeTo(.08, 1e-9));
  });

  test('a branch without lat/lon keeps the legacy mapX/mapY spot', () {
    final spots = branchPinSpots(BranchesDto.fromJson(_branch({})));
    expect(spots['bvn-elegance']!.x, 0);
    expect(spots['bvn-elegance']!.y, 0);
  });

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
