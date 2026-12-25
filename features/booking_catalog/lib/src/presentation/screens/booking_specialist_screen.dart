import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/booking_specialist.dart';
import '../../booking_catalog_strings.dart';
import '../cubit/booking_catalog_cubit.dart';
import '../widgets/booking_format.dart';

Color get _accent => Midnight.action;

/// The specialist profile (design b3): the avatar/name header, the
/// stats row, خدماته, آخر التقييمات, and the احجز مع <name> CTA.
/// Arabic-first RTL, pure UI (rule 12).
class BookingSpecialistScreen extends StatelessWidget {
  const BookingSpecialistScreen({super.key, this.strings});

  /// Null reads the app's own language at build time.
  final BookingCatalogStrings? strings;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? BookingCatalogStrings.forAppLanguage;
    return MidnightScaffold(
      tint: MidnightTint.app,
      bottom: _SpecialistFooter(s: s),
      child: SafeArea(
        child: BlocBuilder<BookingCatalogCubit, BookingCatalogState>(
          builder: (context, state) {
            final sp = state.specialist;
            if (state.specialistStatus != BookingCatalogStatus.ready ||
                sp == null) {
              if (state.specialistStatus == BookingCatalogStatus.failure) {
                return ErrorRetry(
                  message: state.errorMessage ?? s.error,
                  onRetry: context.read<BookingCatalogCubit>().retry,
                );
              }
              return const Center(child: CircularProgressIndicator());
            }
            return Column(
              children: [
                MidnightAppBar(
                  title: s.specialistProfile,
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    children: [
                      _ProfileHeader(specialist: sp),
                      const SizedBox(height: 18),
                      _StatsRow(specialist: sp, s: s),
                      const SizedBox(height: 22),
                      if (sp.services.isNotEmpty) ...[
                        _Title(s.hisServices),
                        for (final s in sp.services)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: GlassCard(
                              radius: 17,
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                13,
                                16,
                                13,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          s.name,
                                          style: TextStyle(
                                            color: Midnight.ink,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          bookingArabicDuration(s.durationMin),
                                          style: TextStyle(
                                            color: Midnight.muted,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    bookingArabicPrice(s.priceEgp),
                                    style: TextStyle(
                                      color: _accent,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 10),
                      ],
                      if (sp.reviews.isNotEmpty) ...[
                        // No «الكل» link: the catalog has no reviews screen to
                        // open, and the count next to it was the literal 320
                        // for every specialist, not the server's number.
                        _Title(s.latestReviews),
                        for (var i = 0; i < sp.reviews.length; i++)
                          _ReviewCard(review: sp.reviews[i], index: i),
                      ],
                      const SizedBox(height: 72),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: Row(
      children: [
        Text(
          title,
          style: TextStyle(
            color: Midnight.ink,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
      ],
    ),
  );
}

/// Avatar + name + title — venue (design b3).
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.specialist});

  final BookingSpecialist specialist;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 78,
          height: 78,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: Midnight.line),
          ),
          child: Text(
            specialist.initial,
            style: TextStyle(
              color: Midnight.ink,
              fontSize: 30,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          specialist.name,
          style: TextStyle(
            color: Midnight.ink,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${specialist.title} — ${specialist.venueName}',
          style: TextStyle(
            color: _accent,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

/// The four stats (design b3): التقييم / خبرة / حجز / التزام.
class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.specialist, this.s});

  final BookingSpecialist specialist;

  /// Null reads the app's own language.
  final BookingCatalogStrings? s;

  @override
  Widget build(BuildContext context) {
    final t = s ?? BookingCatalogStrings.forAppLanguage;
    Widget cell(String value, String label, {bool last = false}) => Expanded(
      child: Container(
        decoration: BoxDecoration(
          border: last ? null : Border(left: BorderSide(color: Midnight.line)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: Midnight.ink,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(color: Midnight.muted, fontSize: 11)),
          ],
        ),
      ),
    );
    return GlassCard(
      radius: 17,
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 14),
      child: IntrinsicHeight(
        child: Row(
          children: [
            cell(bookingArabicRating(specialist.rating), t.rating),
            cell(
              t.years(bookingArabicDigits('${specialist.yearsExperience}')),
              t.experience,
            ),
            cell(
              bookingCountLabel(specialist.bookingsLabel, t),
              t.bookingsCell,
            ),
            cell(
              t.commitmentPct(
                bookingArabicDigits('${specialist.commitmentPct}'),
              ),
              t.commitment,
              last: true,
            ),
          ],
        ),
      ),
    );
  }
}

/// One review card (design b3): initial avatar, name, stars, body.
class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review, required this.index});

  final SpecialistReview review;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: GlassCard(
        radius: 17,
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(color: Midnight.line),
                  ),
                  child: Text(
                    review.authorInitial,
                    style: TextStyle(
                      color: Midnight.ink,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  review.authorName,
                  style: TextStyle(
                    color: Midnight.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                for (var s = 0; s < review.stars; s++)
                  Icon(Icons.star_rounded, size: 11, color: Midnight.action),
              ],
            ),
            const SizedBox(height: 9),
            Text(
              AppMoney.serverText(review.body),
              style: TextStyle(
                color: Midnight.label,
                fontSize: 11.5,
                height: 1.7,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The sticky احجز مع <name> CTA (design b3).
class _SpecialistFooter extends StatelessWidget {
  const _SpecialistFooter({this.s});

  /// Null reads the app's own language.
  final BookingCatalogStrings? s;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingCatalogCubit, BookingCatalogState>(
      builder: (context, state) {
        final sp = state.specialist;
        // No bookable service, no book button: the CTA would be dead. A
        // service the server sent without an id cannot be booked either, and
        // a tap would only produce «الخدمة دي مش متاحة للحجز دلوقتي», so the
        // button says why instead of failing.
        if (sp == null || sp.services.isEmpty) {
          return const SizedBox.shrink();
        }
        if (!sp.services.any((s) => s.id.isNotEmpty)) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: Text(
                (s ?? BookingCatalogStrings.forAppLanguage)
                    .specialistBookingUnavailable,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          );
        }
        final firstName = sp.name.split(' ').length > 1
            ? sp.name.split(' ')[1]
            : sp.name;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
            child: PrimaryButton(
              label: (s ?? BookingCatalogStrings.forAppLanguage).bookWith(
                firstName,
              ),
              onPressed: () => context
                  .read<BookingCatalogCubit>()
                  .requestBookingWithSpecialist(),
            ),
          ),
        );
      },
    );
  }
}
