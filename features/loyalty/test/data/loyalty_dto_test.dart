import 'package:feature_loyalty/feature_loyalty.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LoyaltyOverviewDto', () {
    test('an account with no tier label still parses', () {
      final dto = LoyaltyOverviewDto.fromJson(const {
        'points': 10,
        'lifetimePoints': 10,
        'rewards': [],
        'history': [],
      });
      expect(dto.overview.account.tierLabel, '');
      expect(dto.overview.account.points, 10);
    });

    test('parses the backend camelCase shape', () {
      final dto = LoyaltyOverviewDto.fromJson(const {
        'points': 720,
        'lifetimePoints': 720,
        'tierLabel': 'العضوية الذهبية',
        'nextTierLabel': 'العضوية البلاتينية',
        'pointsToNextTier': 280,
        'nextTierPerks': 'البلاتيني: توصيل مجاني دائم + عروض حصرية',
        'rewards': [
          {
            'id': 'DISCOUNT25',
            'title': 'خصم ٢٥ ج على طلبك',
            'subtitle': 'يُطبق على أي مطعم',
            'cost': 500,
            'locked': false,
          },
          {
            'id': 'FREE_MEAL',
            'title': 'وجبة مجانية من المنيو',
            'subtitle': 'تتفتح عند ١٢٠٠ نقطة',
            'cost': 1200,
            'locked': true,
          },
        ],
        'history': [
          {
            'label': 'طلب #١٠٤٣ — مطعم الشرق',
            'pointsDelta': 30,
            'at': '2026-11-26T09:41:00Z',
          },
        ],
      });
      final overview = dto.overview;
      expect(overview.account.points, 720);
      expect(overview.account.tierLabel, 'العضوية الذهبية');
      expect(overview.account.pointsToNextTier, 280);
      expect(overview.account.tierProgress, closeTo(0.72, 0.001));
      expect(overview.rewards, hasLength(2));
      expect(overview.rewards.last.locked, isTrue);
      expect(overview.history.single.pointsDelta, 30);
      expect(overview.history.single.at, isNotNull);
    });

    test('the top tier parses with null next-tier fields', () {
      final dto = LoyaltyOverviewDto.fromJson(const {
        'points': 1500,
        'lifetimePoints': 1500,
        'tierLabel': 'العضوية البلاتينية',
        'nextTierLabel': null,
        'pointsToNextTier': 0,
        'nextTierPerks': null,
        'rewards': [],
        'history': [],
      });
      expect(dto.overview.account.nextTierLabel, isNull);
      expect(dto.overview.account.tierProgress, 1);
    });
  });
}
