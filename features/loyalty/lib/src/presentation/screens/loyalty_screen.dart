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
class LoyaltyScreen extends StatelessWidget {
  const LoyaltyScreen({super.key, required this.config});

  final LoyaltyConfig config;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar:
            AppBar(title: const Text('نقاط الولاء'), centerTitle: true),
        body: SafeArea(
          child: BlocBuilder<LoyaltyCubit, LoyaltyState>(
            builder: (context, state) {
              if (state.status == LoyaltyStatus.loading ||
                  state.account == null) {
                return const Center(child: CircularProgressIndicator());
              }
              final cubit = context.read<LoyaltyCubit>();
              final account = state.account!;
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _HeroCard(account: account),
                  const SizedBox(height: 10),
                  if (account.nextTierLabel != null)
                    _TierProgressCard(account: account),
                  const SizedBox(height: 10),
                  Text('استبدل نقاطك',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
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
                  const SizedBox(height: 8),
                  Text('آخر الحركات',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 6),
                  for (final entry in state.history)
                    _HistoryRow(entry: entry),
                  if (state.status == LoyaltyStatus.failure &&
                      state.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(state.errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error)),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.account});

  final LoyaltyAccount account;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            Text(_arabicDigits(account.points),
                key: const Key('loyalty.points'),
                style: theme.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w900)),
            Text('نقطة متاحة', style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Chip(
              avatar: const Icon(Icons.star, size: 14),
              label: Text(account.tierLabel,
                  style: theme.textTheme.labelSmall),
            ),
          ],
        ),
      ),
    );
  }
}

class _TierProgressCard extends StatelessWidget {
  const _TierProgressCard({required this.account});

  final LoyaltyAccount account;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                'باقي ${_arabicDigits(account.pointsToNextTier)} نقطة للمستوى ${account.nextTierLabel!.replaceFirst('العضوية ', '')}',
                style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            LinearProgressIndicator(
                key: const Key('loyalty.tierProgress'),
                value: account.tierProgress),
            if (account.nextTierPerks != null) ...[
              const SizedBox(height: 6),
              Text(account.nextTierPerks!,
                  style: theme.textTheme.labelSmall),
            ],
          ],
        ),
      ),
    );
  }
}

class _RewardRow extends StatelessWidget {
  const _RewardRow(
      {required this.reward, required this.enabled, this.onRedeem});

  final LoyaltyReward reward;
  final bool enabled;
  final VoidCallback? onRedeem;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Opacity(
      opacity: reward.locked ? 0.55 : 1,
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          key: Key('loyalty.reward.${reward.id}'),
          leading: Icon(
              reward.locked ? Icons.lock_outline : Icons.card_giftcard),
          title: Text(reward.title, style: theme.textTheme.titleSmall),
          subtitle: Text(reward.subtitle),
          trailing: reward.locked
              ? Text('مقفلة',
                  style: theme.textTheme.labelSmall)
              : Text('${_arabicDigits(reward.cost)} نقطة',
                  style: theme.textTheme.labelLarge),
          onTap: enabled ? onRedeem : null,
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
    final theme = Theme.of(context);
    final positive = entry.pointsDelta >= 0;
    final delta =
        '${positive ? '+' : '-'}${_arabicDigits(entry.pointsDelta.abs())}';
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Expanded(
                child: Text(entry.label,
                    style: theme.textTheme.bodySmall)),
            Text(delta,
                style: theme.textTheme.labelLarge?.copyWith(
                    color: positive ? Colors.green : Colors.red)),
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
            'هتخصم ${_arabicDigits(reward.cost)} نقطة مقابل "${reward.title}". متأكد؟'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء')),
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
