import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/booking_specialist.dart';
import '../cubit/booking_catalog_cubit.dart';
import '../widgets/booking_format.dart';

/// The specialist profile (design b3): the avatar/name header, the
/// stats row, خدماته, آخر التقييمات, and the احجز مع <name> CTA.
/// Arabic-first RTL, pure UI (rule 12).
class BookingSpecialistScreen extends StatelessWidget {
  const BookingSpecialistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('ملف الأخصائي'),
          centerTitle: true,
        ),
        body: SafeArea(
          child: BlocBuilder<BookingCatalogCubit, BookingCatalogState>(
            builder: (context, state) {
              final sp = state.specialist;
              if (state.specialistStatus != BookingCatalogStatus.ready ||
                  sp == null) {
                if (state.specialistStatus ==
                    BookingCatalogStatus.failure) {
                  return Center(
                      child: Text(state.errorMessage ?? 'حصل خطأ'));
                }
                return const Center(child: CircularProgressIndicator());
              }
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _ProfileHeader(specialist: sp),
                  const SizedBox(height: 16),
                  _StatsRow(specialist: sp),
                  const SizedBox(height: 16),
                  if (sp.services.isNotEmpty) ...[
                    const Text('خدماته',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 8),
                    for (final s in sp.services)
                      Card(
                        child: ListTile(
                          dense: true,
                          title: Text(s.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13)),
                          subtitle: Text(
                              bookingArabicDuration(s.durationMin),
                              style: const TextStyle(fontSize: 11)),
                          trailing: Text(
                              bookingArabicPrice(s.priceEgp),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.teal)),
                        ),
                      ),
                    const SizedBox(height: 8),
                  ],
                  if (sp.reviews.isNotEmpty) ...[
                    Text(
                        'آخر التقييمات · الكل (${bookingArabicDigits('320')})',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 8),
                    for (final r in sp.reviews)
                      _ReviewCard(review: r),
                  ],
                  const SizedBox(height: 72),
                ],
              );
            },
          ),
        ),
        bottomSheet: const _SpecialistFooter(),
      ),
    );
  }
}

/// Avatar + name + title — venue (design b3).
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.specialist});

  final BookingSpecialist specialist;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: Colors.teal,
          child: Text(specialist.initial,
              style: const TextStyle(color: Colors.white, fontSize: 22)),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(specialist.name,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 2),
            Text('${specialist.title} — ${specialist.venueName}',
                style:
                    const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ],
    );
  }
}

/// The four stats (design b3): التقييم / خبرة / حجز / التزام.
class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.specialist});

  final BookingSpecialist specialist;

  @override
  Widget build(BuildContext context) {
    Widget cell(String value, String label) => Expanded(
          child: Column(
            children: [
              Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: Colors.teal)),
              const SizedBox(height: 2),
              Text(label,
                  style:
                      const TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
        );
    return Row(
      children: [
        cell(bookingArabicRating(specialist.rating), 'التقييم'),
        cell(bookingArabicDigits('${specialist.yearsExperience} سنين'),
            'خبرة'),
        cell(specialist.bookingsLabel, 'حجز'),
        cell('${bookingArabicDigits('${specialist.commitmentPct}')}٪',
            'التزام'),
      ],
    );
  }
}

/// One review card (design b3): initial avatar, name, stars, body.
class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final SpecialistReview review;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor:
                      Colors.teal.withValues(alpha: 0.15),
                  child: Text(review.authorInitial,
                      style: const TextStyle(
                          fontSize: 11, color: Colors.teal)),
                ),
                const SizedBox(width: 8),
                Text(review.authorName,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 12)),
                const Spacer(),
                Text('★' * review.stars,
                    style: const TextStyle(
                        fontSize: 11, color: Colors.amber)),
              ],
            ),
            const SizedBox(height: 8),
            Text(review.body,
                style: const TextStyle(fontSize: 12, height: 1.6)),
          ],
        ),
      ),
    );
  }
}

/// The sticky احجز مع <name> CTA (design b3).
class _SpecialistFooter extends StatelessWidget {
  const _SpecialistFooter();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingCatalogCubit, BookingCatalogState>(
      builder: (context, state) {
        final sp = state.specialist;
        if (sp == null) return const SizedBox.shrink();
        final firstName = sp.name.split(' ').length > 1
            ? sp.name.split(' ')[1]
            : sp.name;
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
                top: BorderSide(color: Theme.of(context).dividerColor)),
          ),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => context
                  .read<BookingCatalogCubit>()
                  .requestBookingWithSpecialist(),
              style:
                  FilledButton.styleFrom(backgroundColor: Colors.teal),
              child: Text('احجز مع $firstName'),
            ),
          ),
        );
      },
    );
  }
}
