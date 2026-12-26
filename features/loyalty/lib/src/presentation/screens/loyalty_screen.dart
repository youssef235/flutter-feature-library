import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/loyalty_account.dart';
import '../../loyalty_config.dart';
import '../cubit/loyalty_cubit.dart';
import '../../loyalty_strings.dart';

/// The loyalty screen (design restaurant/ro3: نقاط الولاء): hero balance
/// with tier badge, next-tier progress, the rewards list (استبدل نقاطك)
/// with locked rows, and آخر الحركات. Arabic-first RTL, pure UI (rule 12).
///
/// The measurements are the reference's: a 30/900 balance, an 11 muted label,
/// a 10/800 tier chip with a 9 radius, a 7-high progress bar with its 11/800
/// line, 11.5/800 reward names over 9 muted subtitles, and 10.5 history rows.
Color get _accent => Midnight.brand;

final _heading = TextStyle(
  fontFamily: MidnightType.textFamily,
  fontSize: 12.5,
  height: 18 / 12.5,
  fontWeight: FontWeight.w800,
);

/// A reward's subtitle, the progress card's note: the reference's 9 muted.
final _fine = TextStyle(
  fontFamily: MidnightType.textFamily,
  fontSize: 11,
  height: 13 / 9,
  fontWeight: FontWeight.w400,
);

class LoyaltyScreen extends StatelessWidget {
  const LoyaltyScreen({super.key, required this.config, this.strings});

  final LoyaltyConfig config;

  /// Null reads the app's own language at build time.
  final LoyaltyStrings? strings;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? LoyaltyStrings.forAppLanguage;
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: BlocBuilder<LoyaltyCubit, LoyaltyState>(
        builder: (context, state) {
          Widget body;
          if (state.status == LoyaltyStatus.loading || state.account == null) {
            body = const Center(child: CircularProgressIndicator());
          } else {
            final cubit = context.read<LoyaltyCubit>();
            final account = state.account!;
            body = ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                _HeroCard(account: account, s: s),
                const SizedBox(height: 10),
                if (account.nextTierLabel != null)
                  _TierProgressCard(account: account, s: s),
                const SizedBox(height: 18),
                Text(
                  s.redeemHeading,
                  style: _heading.copyWith(color: Midnight.ink),
                ),
                const SizedBox(height: 10),
                for (final reward in state.rewards)
                  _RewardRow(
                    reward: reward,
                    s: s,
                    enabled: config.redeemEnabled && !reward.locked,
                    onRedeem: () => showDialog<void>(
                      context: context,
                      builder: (_) => BlocProvider.value(
                        value: cubit,
                        child: _RedeemDialog(reward: reward, s: s),
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                Text(
                  s.historyHeading,
                  style: _heading.copyWith(color: Midnight.ink),
                ),
                const SizedBox(height: 10),
                for (final entry in state.history)
                  _HistoryRow(entry: entry, s: s),
                if (state.status == LoyaltyStatus.failure &&
                    state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      state.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        color: SemanticColors.danger,
                      ),
                    ),
                  ),
              ],
            );
          }
          return Column(
            children: [
              MidnightAppBar(title: s.title),
              Expanded(child: body),
            ],
          );
        },
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.account, required this.s});

  final LoyaltyAccount account;
  final LoyaltyStrings s;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Midnight.glass,
        borderRadius: BorderRadius.circular(MidnightAppRadius.card),
        border: Border.all(color: _accent.withValues(alpha: .40)),
      ),
      child: Column(
        children: [
          Text(
            s.count(account.points),
            key: const Key('loyalty.points'),
            style: TextStyle(
              fontFamily: MidnightType.textFamily,
              fontSize: 30,
              height: 38 / 30,
              fontWeight: FontWeight.w900,
              color: _accent,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            s.availablePoints,
            style: TextStyle(
              fontFamily: MidnightType.textFamily,
              fontSize: 11,
              height: 16 / 11,
              fontWeight: FontWeight.w400,
              color: Midnight.muted,
            ),
          ),
          const SizedBox(height: 7),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Midnight.tint,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIcon('loyalty', size: 11, color: _accent),
                const SizedBox(width: 5),
                Text(
                  PlatformText.of(account.tierLabel),
                  style: TextStyle(
                    fontFamily: MidnightType.textFamily,
                    fontSize: 11,
                    height: 14 / 10,
                    fontWeight: FontWeight.w800,
                    color: _accent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TierProgressCard extends StatelessWidget {
  const _TierProgressCard({required this.account, required this.s});

  final LoyaltyAccount account;
  final LoyaltyStrings s;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: MidnightAppRadius.card,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.pointsToNext(
              s.count(account.pointsToNextTier),
              account.nextTierLabel!,
            ),
            style: TextStyle(
              fontFamily: MidnightType.textFamily,
              fontSize: 11,
              height: 16 / 11,
              fontWeight: FontWeight.w800,
              color: Midnight.ink,
            ),
          ),
          const SizedBox(height: 8),
          // The bar's own semantics announce a bare percentage in Latin
          // digits («0»), so it says its progress in the app's own digits.
          Semantics(
            label: s.tierProgress(
              s.count((account.tierProgress * 100).round()),
            ),
            excludeSemantics: true,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                key: const Key('loyalty.tierProgress'),
                value: account.tierProgress,
                minHeight: 7,
                backgroundColor: const Color(0x17FFFFFF),
                valueColor: AlwaysStoppedAnimation(_accent),
              ),
            ),
          ),
          if (account.nextTierPerks != null) ...[
            const SizedBox(height: 6),
            Text(
              PlatformText.of(account.nextTierPerks!),
              style: _fine.copyWith(color: Midnight.muted, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }
}

class _RewardRow extends StatelessWidget {
  const _RewardRow({
    required this.reward,
    required this.enabled,
    required this.s,
    this.onRedeem,
  });

  final LoyaltyReward reward;
  final LoyaltyStrings s;
  final bool enabled;
  final VoidCallback? onRedeem;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: GlassCard(
        key: Key('loyalty.reward.${reward.id}'),
        onTap: enabled ? onRedeem : null,
        radius: MidnightAppRadius.card,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Midnight.tint,
                borderRadius: BorderRadius.circular(11),
              ),
              child: reward.locked
                  ? Icon(Icons.lock_outline, size: 16, color: Midnight.muted)
                  : AppIcon('loyalty', size: 16, color: _accent),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    PlatformText.of(reward.title),
                    style: TextStyle(
                      fontFamily: MidnightType.textFamily,
                      fontSize: 11.5,
                      height: 16 / 11.5,
                      fontWeight: FontWeight.w800,
                      color: Midnight.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    PlatformText.of(reward.subtitle),
                    style: _fine.copyWith(color: Midnight.muted),
                  ),
                ],
              ),
            ),
            Text(
              reward.locked ? s.locked : s.cost(s.count(reward.cost)),
              style: TextStyle(
                fontFamily: MidnightType.textFamily,
                fontSize: reward.locked ? 9 : 11,
                height: reward.locked ? 13 / 9 : 16 / 11,
                fontWeight: reward.locked ? FontWeight.w700 : FontWeight.w900,
                color: reward.locked ? Midnight.muted : _accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.entry, required this.s});

  final LoyaltyHistoryEntry entry;
  final LoyaltyStrings s;

  @override
  Widget build(BuildContext context) {
    final positive = entry.pointsDelta >= 0;
    final delta = '${positive ? '+' : '-'}${s.count(entry.pointsDelta.abs())}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: GlassCard(
        radius: MidnightAppRadius.card,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          children: [
            Expanded(
              child: Text(
                PlatformText.of(entry.label),
                style: TextStyle(
                  fontFamily: MidnightType.textFamily,
                  fontSize: 11,
                  height: 15 / 10.5,
                  fontWeight: FontWeight.w700,
                  color: Midnight.ink,
                ),
              ),
            ),
            Text(
              delta,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontFamily: MidnightType.textFamily,
                fontSize: 11,
                height: 15 / 10.5,
                fontWeight: FontWeight.w900,
                color: positive
                    ? SemanticColors.successSoft
                    : SemanticColors.danger,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RedeemDialog extends StatelessWidget {
  const _RedeemDialog({required this.reward, required this.s});

  final LoyaltyReward reward;
  final LoyaltyStrings s;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: AppMoney.language.isArabic
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: AlertDialog(
        title: Text(s.redeemTitle),
        content: Text(
          s.redeemBody(s.count(reward.cost), PlatformText.of(reward.title)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.cancel),
          ),
          FilledButton(
            key: const Key('loyalty.confirmRedeem'),
            onPressed: () {
              context.read<LoyaltyCubit>().redeem(reward.id);
              Navigator.of(context).pop();
            },
            child: Text(s.redeem),
          ),
        ],
      ),
    );
  }
}
