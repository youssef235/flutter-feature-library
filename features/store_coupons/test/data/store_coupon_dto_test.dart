import 'package:feature_store_coupons/feature_store_coupons.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the wallet payload splits available from history', () {
    final dto = StoreCouponWalletDto.fromJson(const {
      'available': [
        {
          'code': 'SEASON30',
          'title': '٣٠٪ خصم',
          'terms': 'على كل الأحذية',
          'validityLabel': 'نهاية الموسم',
          'state': 'active',
        },
      ],
      'history': [
        {
          'code': 'REF50',
          'title': '٥٠ ج خصم',
          'terms': 'مكافأة الإحالة',
          'validityLabel': 'اتستخدمت ٨ نوفمبر',
          'state': 'used',
        },
      ],
    });
    expect(dto.available.single.code, 'SEASON30');
    expect(dto.available.single.state, StoreCouponState.active);
    expect(dto.history.single.state, StoreCouponState.used);
  });
}
