import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/loyalty_account.dart';
import '../../loyalty_config.dart';
import '../cubit/loyalty_cubit.dart';

/// Western digits -> Arabic-Indic, matching the design's numbers.
String _arabicDigits(num value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.toString().split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : digits[i];
  }).join();
}

/// The loyalty screen (design restaurant/ro3: نقاط الولاء): hero balance
/// with tier badge, next-tier progress, the rewards list (استبدل نقاطك)
/// with locked rows, and آخر الحركات. Arabic-first RTL, pure UI (rule 12).
Color get _amber => MidnightTint.amber.acc;
final TextStyle _heading = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w800,
  color: Midnight.ink,
);

class LoyaltyScreen extends StatelessWidget {
  const LoyaltyScreen({super.key, required this.config});

  final LoyaltyConfig config;

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.amber,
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
                _HeroCard(account: account),
                const SizedBox(height: 12),
                if (account.nextTierLabel != null)
                  _TierProgressCard(account: account),
                const SizedBox(height: 18),
                Text('استبدل نقاطك', style: _heading),
                const SizedBox(height: 10),
                for (final reward in state.rewards)
                  _RewardRow(
                    reward: reward,
                    enabled: config.redeemEnabled && !reward.locked,
                    onRedeem: () => showDialog<void>(
                      context: context,
                      builder: (_) => BlocProvider.value(
                        value: cubit,
                        child: _RedeemDialog(reward: reward),
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                Text('آخر الحركات', style: _heading),
                const SizedBox(height: 10),
                for (final entry in state.history) _HistoryRow(entry: entry),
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
              const MidnightAppBar(title: 'نقاط الولاء'),
              Expanded(child: body),
            ],
          );
        },
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.account});

  final LoyaltyAccount account;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            MidnightTint.amber.acc.withValues(alpha: 0.251),
            MidnightTint.amber.acc.withValues(alpha: 0.051),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: MidnightTint.amber.acc.withValues(alpha: 0.333),
        ),
      ),
      child: Column(
        children: [
          Text(
            _arabicDigits(account.points),
            key: const Key('loyalty.points'),
            style: TextStyle(
              fontSize: 52,
              fontWeight: FontWeight.w900,
              color: _amber,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'نقطة متاحة',
            style: TextStyle(fontSize: 11.5, color: Midnight.muted),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              color: MidnightTint.amber.acc.withValues(alpha: 0.149),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star, size: 14, color: _amber),
                const SizedBox(width: 6),
                Text(
                  account.tierLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: _amber,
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
  const _TierProgressCard({required this.account});

  final LoyaltyAccount account;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'باقي ${_arabicDigits(account.pointsToNextTier)} نقطة للمستوى ${account.nextTierLabel!.replaceFirst('العضوية ', '')}',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: Midnight.ink,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              key: const Key('loyalty.tierProgress'),
              value: account.tierProgress,
              minHeight: 8,
              backgroundColor: Midnight.glass2,
              valueColor: AlwaysStoppedAnimation(_amber),
            ),
          ),
          if (account.nextTierPerks != null) ...[
            const SizedBox(height: 10),
            Text(
              account.nextTierPerks!,
              style: TextStyle(fontSize: 10, color: Midnight.muted),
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
    this.onRedeem,
  });

  final LoyaltyReward reward;
  final bool enabled;
  final VoidCallback? onRedeem;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: reward.locked ? .5 : 1,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: GlassCard(
          key: Key('loyalty.reward.${reward.id}'),
          onTap: enabled ? onRedeem : null,
          radius: 16,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: MidnightTint.amber.acc.withValues(alpha: 0.149),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  reward.locked ? Icons.lock_outline : Icons.card_giftcard,
                  size: 20,
                  color: _amber,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reward.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Midnight.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reward.subtitle,
                      style: TextStyle(fontSize: 10, color: Midnight.muted),
                    ),
                  ],
                ),
              ),
              Text(
                reward.locked ? 'مقفلة' : '${_arabicDigits(reward.cost)} نقطة',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: reward.locked ? Midnight.muted : _amber,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.entry});

  final LoyaltyHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final positive = entry.pointsDelta >= 0;
    final delta =
        '${positive ? '+' : '-'}${_arabicDigits(entry.pointsDelta.abs())}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        radius: 14,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                entry.label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Midnight.ink,
                ),
              ),
            ),
            Text(
              delta,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: positive
                    ? SemanticColors.success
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
  const _RedeemDialog({required this.reward});

  final LoyaltyReward reward;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Text('استبدال النقاط'),
        content: Text(
          'هتخصم ${_arabicDigits(reward.cost)} نقطة مقابل "${reward.title}". متأكد؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            key: const Key('loyalty.confirmRedeem'),
            onPressed: () {
              context.read<LoyaltyCubit>().redeem(reward.id);
              Navigator.of(context).pop();
            },
            child: const Text('استبدال'),
          ),
        ],
      ),
    );
  }
}
