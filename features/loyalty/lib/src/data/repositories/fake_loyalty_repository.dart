import '../../domain/entities/loyalty_account.dart';
import '../../domain/repositories/loyalty_repository.dart';

/// In-memory default: previews and tests run without a backend. Seeds the
/// design's wallet (٧٢٠ نقطة، ذهبية) and mirrors the server rules: locked
/// rewards refuse, redeeming deducts once and records the movement.
final class FakeLoyaltyRepository implements LoyaltyRepository {
  final Map<String, int> _points = {'u-1': 720, 'guest': 720};
  final Map<String, int> _lifetime = {'u-1': 720, 'guest': 720};
  final Map<String, List<LoyaltyHistoryEntry>> _history = {};

  static const List<LoyaltyReward> catalog = [
    LoyaltyReward(
        id: 'DISCOUNT25',
        title: 'خصم ٢٥ ج على طلبك',
        subtitle: 'يُطبق على أي مطعم',
        cost: 500),
    LoyaltyReward(
        id: 'FREEDLVR_WEEK',
        title: 'توصيل مجاني لمدة أسبوع',
        subtitle: 'كل الطلبات بلا رسوم توصيل',
        cost: 800),
    LoyaltyReward(
        id: 'FREE_MEAL',
        title: 'وجبة مجانية من المنيو',
        subtitle: 'تتفتح عند ١٢٠٠ نقطة',
        cost: 1200),
  ];

  int _pointsOf(String userId) => _points[userId] ?? 720;
  int _lifetimeOf(String userId) => _lifetime[userId] ?? 720;

  List<LoyaltyHistoryEntry> _historyOf(String userId) =>
      _history.putIfAbsent(
          userId,
          () => [
                const LoyaltyHistoryEntry(
                    label: 'طلب #١٠٤٣ — مطعم الشرق', pointsDelta: 30),
                const LoyaltyHistoryEntry(
                    label: 'استبدال: خصم ٢٥ ج', pointsDelta: -500),
                const LoyaltyHistoryEntry(
                    label: 'تقييم طلب #١٠٣٩', pointsDelta: 10),
              ]);

  String _tier(int lifetime) => lifetime >= 1000
      ? 'العضوية البلاتينية'
      : lifetime >= 500
          ? 'العضوية الذهبية'
          : 'العضوية البرونزية';

  LoyaltyOverview _build(String userId) {
    final points = _pointsOf(userId);
    final lifetime = _lifetimeOf(userId);
    final tier = _tier(lifetime);
    final isTop = lifetime >= 1000;
    return LoyaltyOverview(
      account: LoyaltyAccount(
        points: points,
        lifetimePoints: lifetime,
        tierLabel: tier,
        nextTierLabel: isTop
            ? null
            : lifetime >= 500
                ? 'العضوية البلاتينية'
                : 'العضوية الذهبية',
        pointsToNextTier: isTop
            ? 0
            : lifetime >= 500
                ? 1000 - lifetime
                : 500 - lifetime,
        nextTierPerks: isTop
            ? null
            : lifetime >= 500
                ? 'البلاتيني: توصيل مجاني دائم + عروض حصرية'
                : 'الذهبي: عروض أسبوعية خاصة',
      ),
      rewards: catalog
          .map((r) => LoyaltyReward(
              id: r.id,
              title: r.title,
              subtitle: r.subtitle,
              cost: r.cost,
              locked: lifetime < 1200 && r.id == 'FREE_MEAL'))
          .toList(growable: false),
      history: List.unmodifiable(_historyOf(userId)),
    );
  }

  @override
  Future<LoyaltyOverview> overview(String userId) async => _build(userId);

  @override
  Future<LoyaltyOverview> redeem(String userId, String rewardId) async {
    final reward = catalog.where((r) => r.id == rewardId).firstOrNull;
    if (reward == null) {
      throw const LoyaltyException('not_found', 'المكافأة دي مش موجودة');
    }
    if (reward.id == 'FREE_MEAL' && _lifetimeOf(userId) < 1200) {
      throw const LoyaltyException('locked', 'المكافأة دي لسه مقفلة');
    }
    if (_pointsOf(userId) < reward.cost) {
      throw const LoyaltyException(
          'insufficient', 'نقاطك مش كفاية للمكافأة دي');
    }
    _points[userId] = _pointsOf(userId) - reward.cost;
    _historyOf(userId).insert(
        0, LoyaltyHistoryEntry(label: 'استبدال: ${reward.title}',
            pointsDelta: -reward.cost));
    return _build(userId);
  }
}
