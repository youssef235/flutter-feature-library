/// The user's loyalty wallet (design ro3): balance, tier, and progress
/// toward the next tier. All values are server-owned.
final class LoyaltyAccount {
  const LoyaltyAccount({
    required this.points,
    required this.lifetimePoints,
    required this.tierLabel,
    this.nextTierLabel,
    this.pointsToNextTier = 0,
    this.nextTierPerks,
  });

  /// Spendable balance (٧٢٠ in the design).
  final int points;

  /// Lifetime earned; tiers are computed from it.
  final int lifetimePoints;

  /// e.g. العضوية الذهبية.
  final String tierLabel;

  /// e.g. العضوية البلاتينية; null at the top tier.
  final String? nextTierLabel;

  /// e.g. ٢٨٠ in the design.
  final int pointsToNextTier;

  /// e.g. البلاتيني: توصيل مجاني دائم + عروض حصرية.
  final String? nextTierPerks;

  /// Progress-bar fill toward the next tier (0.72 in the design); 1 at
  /// the top tier.
  double get tierProgress {
    if (nextTierLabel == null) return 1;
    final target = lifetimePoints + pointsToNextTier;
    if (target <= 0) return 0;
    return lifetimePoints / target;
  }

  @override
  bool operator ==(Object other) =>
      other is LoyaltyAccount &&
      other.points == points &&
      other.lifetimePoints == lifetimePoints &&
      other.tierLabel == tierLabel &&
      other.nextTierLabel == nextTierLabel &&
      other.pointsToNextTier == pointsToNextTier &&
      other.nextTierPerks == nextTierPerks;

  @override
  int get hashCode => Object.hash(
    points,
    lifetimePoints,
    tierLabel,
    nextTierLabel,
    pointsToNextTier,
    nextTierPerks,
  );
}

/// One redeemable reward; [locked] rewards show مقفلة and no action.
final class LoyaltyReward {
  const LoyaltyReward({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.cost,
    this.locked = false,
  });

  final String id;

  /// e.g. خصم ٢٥ ج على طلبك.
  final String title;

  /// e.g. يُطبق على أي مطعم / تتفتح عند ١٢٠٠ نقطة.
  final String subtitle;

  /// Cost in points.
  final int cost;
  final bool locked;

  @override
  bool operator ==(Object other) =>
      other is LoyaltyReward &&
      other.id == id &&
      other.title == title &&
      other.subtitle == subtitle &&
      other.cost == cost &&
      other.locked == locked;

  @override
  int get hashCode => Object.hash(id, title, subtitle, cost, locked);
}

/// One points movement under آخر الحركات; [pointsDelta] is signed.
final class LoyaltyHistoryEntry {
  const LoyaltyHistoryEntry({
    required this.label,
    required this.pointsDelta,
    this.at,
  });

  /// e.g. طلب #١٠٤٣ — مطعم الشرق / استبدال: خصم ٢٥ ج.
  final String label;
  final int pointsDelta;

  /// Server timestamp; the screen renders it as اليوم / أمس / date.
  final DateTime? at;

  @override
  bool operator ==(Object other) =>
      other is LoyaltyHistoryEntry &&
      other.label == label &&
      other.pointsDelta == pointsDelta &&
      other.at == at;

  @override
  int get hashCode => Object.hash(label, pointsDelta, at);
}
