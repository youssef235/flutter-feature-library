import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_rating_config.dart';
import '../../domain/entities/review.dart';
import '../cubit/booking_rating_cubit.dart';
import '../../booking_rating_strings.dart';

/// إيه رأيك في ...؟ (design b10). Pure UI (rule 12).
class BookingRatingScreen extends StatelessWidget {
  const BookingRatingScreen({
    super.key,
    required this.config,
    required this.userId,
    this.onClose,
    this.strings,
  });

  /// Null reads the app's own language at build time.
  final BookingRatingStrings? strings;

  final BookingRatingConfig config;
  final String userId;

  /// Leaves the screen. The host decides where to: the screen itself knows
  /// nothing about the routes around it. Without it a link that opened the
  /// screen on its own left the customer with no way out.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? BookingRatingStrings.forAppLanguage;
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: SafeArea(
        child: Column(
          children: [
            MidnightAppBar(title: s.title, onBack: onClose),
            Expanded(
              child: BlocBuilder<BookingRatingCubit, BookingRatingState>(
                builder: (context, state) {
                  final cubit = context.read<BookingRatingCubit>();
                  final t = state.target;
                  if (t == null) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              s.empty,
                              key: const Key('rating_empty'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Midnight.ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (onClose != null) ...[
                              const SizedBox(height: 18),
                              GhostButton(
                                key: const Key('rating_close'),
                                label: s.backToBookings,
                                onPressed: onClose,
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }
                  final saved = state.mine
                      .where((r) => r.bookingId == t.bookingId)
                      .firstOrNull;
                  if (saved != null) {
                    return _SavedReview(target: t, review: saved, s: s);
                  }
                  if (state.status == BookingRatingStatus.done) {
                    return Center(
                      child: Text(
                        s.thanks,
                        style: TextStyle(
                          color: Midnight.ink,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
                          children: [
                            Center(
                              child: Container(
                                width: 64,
                                height: 64,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(2),
                                  border: Border.all(color: Midnight.line),
                                ),
                                child: Icon(
                                  Icons.content_cut,
                                  size: 30,
                                  color: Midnight.ink,
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            Text(
                              t.title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Midnight.ink,
                                fontWeight: FontWeight.w900,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              t.subtitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Midnight.muted,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 28),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (var i = 1; i <= 5; i++)
                                  // A star drawn as an icon has no name of its own:
                                  // a customer on a screen reader hears «زر» five
                                  // times and cannot rate at all.
                                  Semantics(
                                    button: true,
                                    selected: i <= state.stars,
                                    label: s.starLabel(i),
                                    child: GestureDetector(
                                      key: Key('star_$i'),
                                      onTap: () => cubit.setStars(i),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5,
                                        ),
                                        child: Icon(
                                          i <= state.stars
                                              ? Icons.star
                                              : Icons.star_border,
                                          size: 42,
                                          color: i <= state.stars
                                              ? Midnight.action
                                              : Midnight.muted,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 26),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 9,
                              runSpacing: 9,
                              children: [
                                for (final tag in reviewTags)
                                  _Chip(
                                    label: s.tag(tag),
                                    selected: state.tags.contains(tag),
                                    onTap: () => cubit.toggleTag(tag),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            TextField(
                              onChanged: cubit.setComment,
                              maxLines: 3,
                              style: TextStyle(
                                color: Midnight.ink,
                                fontSize: 12,
                              ),
                              decoration: InputDecoration(
                                hintText: s.commentHint,
                                hintStyle: TextStyle(
                                  color: Midnight.muted,
                                  fontSize: 11.5,
                                ),
                                filled: true,
                                fillColor: Midnight.glass,
                                contentPadding: const EdgeInsets.all(16),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(2),
                                  borderSide: BorderSide(color: Midnight.line),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(2),
                                  borderSide: BorderSide(color: Midnight.line),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(2),
                                  borderSide: BorderSide(
                                    color: Midnight.action,
                                  ),
                                ),
                              ),
                            ),
                            if (config.tipsEnabled) ...[
                              const SizedBox(height: 14),
                              GlassCard(
                                radius: 2,
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  12,
                                  16,
                                  12,
                                ),
                                // The question plus four price chips is wider
                                // than a phone in English: the question gives
                                // way and the chips wrap instead of running
                                // off the card.
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        s.tipQuestion,
                                        style: TextStyle(
                                          color: Midnight.ink,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    Flexible(
                                      child: Wrap(
                                        alignment: WrapAlignment.end,
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: [
                                          for (final egp in tipChoices)
                                            _Chip(
                                              label: s.tip(egp),
                                              selected: state.tipEgp == egp,
                                              onTap: () => cubit.setTip(egp),
                                              compact: true,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            if (state.errorMessage != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  state.errorMessage!,
                                  style: TextStyle(color: Midnight.danger),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                        child: PrimaryButton(
                          label: s.submit,
                          loading:
                              state.status == BookingRatingStatus.submitting,
                          onPressed: () => cubit.submit(userId),
                        ),
                      ),
                      TextButton(
                        onPressed: cubit.skip,
                        child: Text(
                          s.skip,
                          style: TextStyle(color: Midnight.muted, fontSize: 11),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 11 : 15,
        vertical: compact ? 9 : 11,
      ),
      decoration: BoxDecoration(
        color: selected ? Midnight.action : null,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: selected ? Midnight.action : Midnight.line),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: compact ? 10.5 : 11,
          fontWeight: FontWeight.w600,
          color: selected ? Midnight.bg : Midnight.ink,
        ),
      ),
    ),
  );
}

/// تقييمك: what the customer wrote, and the owner's answer under it.
class _SavedReview extends StatelessWidget {
  const _SavedReview({
    required this.target,
    required this.review,
    required this.s,
  });

  final ReviewTarget target;
  final BookingReview review;
  final BookingRatingStrings s;

  @override
  Widget build(BuildContext context) {
    final reply = review.reply.trim();
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: SafeArea(
        child: ListView(
          key: const Key('rating_saved'),
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
          children: [
            Text(
              target.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Midnight.ink,
                fontWeight: FontWeight.w900,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              target.subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: Midnight.muted, fontSize: 11),
            ),
            const SizedBox(height: 22),
            Text(
              s.yourRating,
              style: TextStyle(
                color: Midnight.ink,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 1; i <= 5; i++)
                  Icon(
                    i <= review.stars ? Icons.star : Icons.star_border,
                    size: 22,
                    color: i <= review.stars ? Midnight.action : Midnight.muted,
                  ),
                const SizedBox(width: 8),
                Text(
                  s.ofFive(review.stars),
                  style: TextStyle(
                    color: Midnight.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (review.comment.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                review.comment,
                style: TextStyle(color: Midnight.ink, fontSize: 12),
              ),
            ],
            const SizedBox(height: 18),
            Container(
              key: const Key('rating_owner_reply'),
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              decoration: BoxDecoration(
                color: Midnight.glass,
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: Midnight.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.ownerReply,
                    style: TextStyle(
                      color: Midnight.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    reply.isEmpty ? s.noReply : reply,
                    style: TextStyle(
                      color: reply.isEmpty ? Midnight.muted : Midnight.ink,
                      fontSize: 12,
                      fontWeight: reply.isEmpty
                          ? FontWeight.w500
                          : FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
