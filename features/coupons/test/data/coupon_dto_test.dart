import 'package:feature_coupons/feature_coupons.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CouponDto', () {
    test('parses the backend wire shape', () {
      final dto = CouponDto.fromJson(const {
        'code': 'SHARQ25',
        'title': 'خصم ٢٥٪ على أي طلب',
        'terms': 'حد أقصى للخصم ١٠٠ ج — على كل المنيو',
        'validityLabel': 'صالح حتى الخميس ٢٧ نوفمبر',
        'state': 'active',
      });
      expect(dto.coupon.code, 'SHARQ25');
      expect(dto.coupon.isActive, isTrue);
      expect(dto.coupon.validityLabel, 'صالح حتى الخميس ٢٧ نوفمبر');
    });

    test('maps used and expired states', () {
      Coupon parse(String state) => CouponDto.fromJson({
        'code': 'X',
        'title': 't',
        'state': state,
      }).coupon;
      expect(parse('used').state, CouponState.used);
      expect(parse('expired').state, CouponState.expired);
      expect(parse('active').state, CouponState.active);
    });
  });

  group('CouponWalletDto', () {
    test('parses active, expired and progress together', () {
      final dto = CouponWalletDto.fromJson(const {
        'active': [
          {'code': 'A', 'title': 'أ', 'state': 'active'},
        ],
        'expired': [
          {'code': 'B', 'title': 'ب', 'state': 'used'},
        ],
        'progress': {
          'ordersRemaining': 2,
          'ordersRequired': 3,
          'rewardTitle': 'كوبون خصم ٣٠٪',
        },
      });
      expect(dto.wallet.active.single.code, 'A');
      expect(dto.wallet.expired.single.code, 'B');
      expect(dto.wallet.progress!.ordersRemaining, 2);
      expect(dto.wallet.progress!.fraction, closeTo(1 / 3, 0.001));
    });

    test('reads the restaurant wallet: available and history', () {
      final dto = CouponWalletDto.fromJson(const {
        'available': [
          {'code': 'FOOD10', 'title': 'خصم ١٠٪', 'state': 'active'},
        ],
        'history': [
          {'code': 'FOOD5', 'title': 'خصم ٥٪', 'state': 'used'},
        ],
      });
      expect(dto.wallet.active.single.code, 'FOOD10');
      expect(dto.wallet.expired.single.code, 'FOOD5');
      expect(dto.wallet.expired.single.state, CouponState.used);
    });

    test('a wallet without a progress block shows no progress', () {
      final dto = CouponWalletDto.fromJson(const {
        'available': [],
        'history': [],
      });
      expect(dto.wallet.progress, isNull);
    });
  });
}
