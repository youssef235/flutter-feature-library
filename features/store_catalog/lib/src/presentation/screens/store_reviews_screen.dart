import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_review.dart';
import '../../store_catalog_strings.dart';
import '../cubit/store_reviews_cubit.dart';
import '../widgets/store_format.dart';

/// The reviews screen in the Atelier language: the overview block (average,
/// stars, count, distribution), the filter chips, the review rows separated
/// by hairlines and the اكتب تقييمك button.
class StoreReviewsScreen extends StatelessWidget {
  const StoreReviewsScreen({
    super.key,
    this.productSizes = const ['٤٢'],
    this.strings,
  });

  /// Null reads the app's own language at build time.
  final StoreCatalogStrings? strings;

  /// The مقاس chips offered as filters.
  final List<String> productSizes;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? StoreCatalogStrings.forAppLanguage;
    return BlocBuilder<StoreReviewsCubit, StoreReviewsState>(
      builder: (context, state) {
        final cubit = context.read<StoreReviewsCubit>();
        final inset = AppFrameInsets.of(context, maxWidth: 1120);
        Widget body;
        if (state.status == StoreReviewsStatus.loading ||
            state.status == StoreReviewsStatus.idle) {
          body = const Center(child: CircularProgressIndicator());
        } else if (state.status == StoreReviewsStatus.failure) {
          body = ErrorRetry(
            message: state.errorMessage ?? s.error,
            onRetry: cubit.retry,
          );
        } else {
          body = ListView(
            padding: EdgeInsets.fromLTRB(inset, 4, inset, 24),
            children: [
              if (state.summary != null)
                _Overview(summary: state.summary!, s: s),
              const SizedBox(height: 14),
              SizedBox(
                height: 34,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final filter in StoreReviewFilter.values)
                      _Chip(
                        label: filter.label(s),
                        on: state.filter == filter,
                        onTap: () => cubit.selectFilter(filter),
                      ),
                    for (final size in productSizes)
                      _Chip(
                        label: s.size(size),
                        on: state.sizeLabel == size,
                        onTap: () => cubit.toggleSize(size),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              if (state.reviews.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      s.noMatchingReviews,
                      style: MidnightType.body.copyWith(color: Midnight.muted),
                    ),
                  ),
                )
              else
                for (final review in state.reviews)
                  _ReviewRow(review: review, s: s),
            ],
          );
        }
        return MidnightScaffold(
          tint: MidnightTint.app,
          // The composer lives here now, so the button always opens something
          // real. canWriteReview stays for a host that has to switch it off.
          bottom: cubit.canWriteReview
              ? Padding(
                  padding: EdgeInsets.fromLTRB(inset, 10, inset, 16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: _Cta(
                        label: s.writeReview,
                        onTap: () => _openComposer(context, cubit),
                      ),
                    ),
                  ),
                )
              : null,
          child: Column(
            children: [
              MidnightAppBar(title: s.reviews),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}

/// The screen's one filled action: square, accent, ink in the canvas colour.
class _Cta extends StatelessWidget {
  const _Cta({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Midnight.action,
      borderRadius: BorderRadius.circular(2),
      child: InkWell(
        borderRadius: BorderRadius.circular(2),
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Center(
            child: Text(
              label,
              style: MidnightType.bodyStrong.copyWith(color: Midnight.bg),
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            border: Border.all(color: on ? Midnight.action : Midnight.line),
          ),
          child: Text(
            label,
            style: MidnightType.label.copyWith(
              color: on ? Midnight.action : Midnight.muted,
              fontWeight: on ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

/// Average, stars and count beside the 5..1 distribution, closed by a
/// hairline instead of sitting on a card.
class _Overview extends StatelessWidget {
  const _Overview({required this.summary, this.s});

  final StoreReviewSummary summary;

  /// Null reads the app's own language.
  final StoreCatalogStrings? s;

  @override
  Widget build(BuildContext context) {
    final t = s ?? StoreCatalogStrings.forAppLanguage;
    final averageText = arabicDigits(
      summary.average.toStringAsFixed(1),
    ).replaceAll('.', t.decimalSeparator);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            children: [
              Column(
                children: [
                  Text(
                    averageText,
                    style: MidnightType.displayXl.copyWith(
                      color: Midnight.ink,
                      fontFeatures: MidnightType.tabular,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _Stars(stars: summary.average.round(), size: 12),
                  const SizedBox(height: 6),
                  Text(
                    t.reviewCount(formatCount(summary.count)),
                    style: MidnightType.label.copyWith(color: Midnight.muted),
                  ),
                ],
              ),
              const SizedBox(width: 22),
              Expanded(
                child: Column(
                  children: [
                    for (var star = 5; star >= 1; star--)
                      _DistributionRow(
                        star: star,
                        fraction: summary.distribution[star] ?? 0.0,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(height: 1, color: Midnight.line),
      ],
    );
  }
}

class _DistributionRow extends StatelessWidget {
  const _DistributionRow({required this.star, required this.fraction});

  final int star;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final value = fraction.clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 10,
            child: Text(
              arabicDigits('$star'),
              style: MidnightType.label.copyWith(color: Midnight.muted),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                children: [
                  Container(height: 3, color: Midnight.line),
                  Container(
                    height: 3,
                    width: constraints.maxWidth * value,
                    color: Midnight.action,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One review: initial, author, size and age, stars, the text, the store's
/// reply when there is one, and the helpful count. Rows are separated by a
/// hairline, not boxed in a card.
class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.review, this.s});

  /// Null reads the app's own language.
  final StoreCatalogStrings? s;

  final StoreReview review;

  @override
  Widget build(BuildContext context) {
    final reply = review.storeReply;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(color: Midnight.line),
                    ),
                    child: Text(
                      review.author.isEmpty
                          ? '؟'
                          : review.author.characters.first,
                      style: MidnightType.bodyStrong.copyWith(
                        color: Midnight.action,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          review.author,
                          style: MidnightType.bodyStrong.copyWith(
                            color: Midnight.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          (s ?? StoreCatalogStrings.forAppLanguage).reviewSize(
                            review.sizeLabel,
                            review.ago,
                          ),
                          style: MidnightType.label.copyWith(
                            color: Midnight.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _Stars(stars: review.stars, size: 11),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                AppMoney.serverText(review.text),
                style: MidnightType.body.copyWith(color: Midnight.label),
              ),
              if (reply != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsetsDirectional.only(start: 10),
                  decoration: BoxDecoration(
                    border: BorderDirectional(
                      start: BorderSide(color: Midnight.line),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (s ?? StoreCatalogStrings.forAppLanguage).storeReply,
                        style: MidnightType.label.copyWith(
                          color: Midnight.muted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        reply,
                        style: MidnightType.body.copyWith(
                          color: Midnight.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Text(
                (s ?? StoreCatalogStrings.forAppLanguage).helpful(
                  formatCount(review.helpfulCount),
                ),
                style: MidnightType.label.copyWith(color: Midnight.action),
              ),
            ],
          ),
        ),
        Container(height: 1, color: Midnight.line),
      ],
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.stars, required this.size});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            i <= stars ? Icons.star : Icons.star_border,
            size: size,
            color: i <= stars ? Midnight.action : Midnight.muted,
          ),
      ],
    );
  }
}

/// The composer the CTA opens: stars, a sentence, and the server's answer.
Future<void> _openComposer(BuildContext context, StoreReviewsCubit cubit) {
  // Measured live: opening the sheet after a failed attempt showed the old
  // «لازم تشتري…» before the customer had done anything.
  cubit.resetSubmit();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Midnight.surface,
    builder: (sheetContext) => BlocProvider.value(
      value: cubit,
      child: _ReviewComposer(s: StoreCatalogStrings.forAppLanguage),
    ),
  );
}

class _ReviewComposer extends StatefulWidget {
  const _ReviewComposer({this.s});

  /// Null reads the app's own language.
  final StoreCatalogStrings? s;

  @override
  State<_ReviewComposer> createState() => _ReviewComposerState();
}

class _ReviewComposerState extends State<_ReviewComposer> {
  final _text = TextEditingController();
  int _stars = 0;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final cubit = context.read<StoreReviewsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final ok = await cubit.submitReview(stars: _stars, text: _text.text.trim());
    if (!mounted) return;
    if (ok) {
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(StoreCatalogStrings.forAppLanguage.thanksPublished),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.s ?? StoreCatalogStrings.forAppLanguage;
    return BlocBuilder<StoreReviewsCubit, StoreReviewsState>(
      builder: (context, state) {
        final sending = state.submitStatus == StoreReviewSubmitStatus.sending;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            18,
            20,
            18 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                t.writeReview,
                style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      key: Key('review.star.$i'),
                      onPressed: sending
                          ? null
                          : () => setState(() => _stars = i),
                      tooltip: t.stars(arabicDigits('$i')),
                      icon: Icon(
                        i <= _stars ? Icons.star_rounded : Icons.star_border,
                        color: i <= _stars ? Midnight.action : Midnight.muted,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              TextField(
                key: const Key('review.text'),
                controller: _text,
                enabled: !sending,
                maxLines: 3,
                style: MidnightType.body.copyWith(color: Midnight.ink),
                decoration: InputDecoration(
                  hintText: t.reviewHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              if (state.submitStatus == StoreReviewSubmitStatus.failed) ...[
                const SizedBox(height: 10),
                Text(
                  state.submitCode == 'not_purchased'
                      // Measured: the server took the review on an order that
                      // is still قيد التحضير, so the condition is a purchase,
                      // not a delivery.
                      ? t.mustBuyFirst
                      : state.submitMessage ?? t.reviewFailed,
                  key: const Key('review.error'),
                  style: MidnightType.label.copyWith(color: Midnight.action),
                ),
              ],
              const SizedBox(height: 14),
              _Cta(
                label: sending ? t.publishing : t.publishReview,
                onTap: sending || _stars == 0 ? () {} : _send,
              ),
            ],
          ),
        );
      },
    );
  }
}
