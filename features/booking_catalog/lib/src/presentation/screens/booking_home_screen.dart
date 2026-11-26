import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_catalog_config.dart';
import '../../domain/entities/booking_home.dart';
import '../cubit/booking_catalog_cubit.dart';
import '../widgets/booking_format.dart';
import 'booking_service_screen.dart';
import 'booking_specialist_screen.dart';

/// The bookings home (design b1): greeting, search, the promo banner,
/// specialty chips, featured specialists and nearby venues.
/// Arabic-first RTL, pure UI (rule 12).
class BookingHomeScreen extends StatelessWidget {
  const BookingHomeScreen({super.key, required this.config});

  final BookingCatalogConfig config;

  void _openService(BuildContext context) {
    final cubit = context.read<BookingCatalogCubit>();
    cubit.openService('bsvc-haircut');
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => BlocProvider.value(
          value: cubit, child: const BookingServiceScreen()),
    ));
  }

  void _openSpecialist(BuildContext context, String specialistId) {
    final cubit = context.read<BookingCatalogCubit>();
    cubit.openSpecialist(specialistId);
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => BlocProvider.value(
          value: cubit, child: const BookingSpecialistScreen()),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<BookingCatalogCubit, BookingCatalogState>(
            builder: (context, state) {
              if (state.status != BookingCatalogStatus.ready ||
                  state.home == null) {
                if (state.status == BookingCatalogStatus.failure) {
                  return Center(
                      child: Text(state.errorMessage ?? 'حصل خطأ'));
                }
                return const Center(child: CircularProgressIndicator());
              }
              final home = state.home!;
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const _GreetingHeader(),
                  const SizedBox(height: 12),
                  const TextField(
                    decoration: InputDecoration(
                      hintText: 'دور على خدمة أو أخصائي...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  if (config.promoEnabled) ...[
                    const SizedBox(height: 12),
                    _PromoBanner(promo: home.promo),
                  ],
                  const SizedBox(height: 16),
                  const Text('التخصصات',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: Chip(
                            label: Text('الكل'),
                            backgroundColor: Colors.teal,
                            labelStyle: TextStyle(color: Colors.white),
                          ),
                        ),
                        for (final s in home.specialties)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Chip(label: Text(s.name)),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('أخصائيين مميزين',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 8),
                  for (final s in home.featuredSpecialists)
                    Card(
                      child: ListTile(
                        onTap: () => _openSpecialist(context, s.id),
                        leading: CircleAvatar(
                          backgroundColor: Colors.teal,
                          child: Text(s.initial,
                              style:
                                  const TextStyle(color: Colors.white)),
                        ),
                        title: Text(s.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13)),
                        subtitle: Text(
                            '${s.title} ★ ${bookingArabicRating(s.rating)}',
                            style: const TextStyle(fontSize: 11)),
                      ),
                    ),
                  const SizedBox(height: 8),
                  const Text('قريب منك',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 8),
                  for (final v in home.nearbyVenues)
                    Card(
                      child: ListTile(
                        onTap: () => v.id == 'bvn-elegance'
                            ? _openService(context)
                            : context
                                .read<BookingCatalogCubit>()
                                .openVenue(v.id),
                        leading: const CircleAvatar(
                          backgroundColor: Colors.teal,
                          child: Icon(Icons.storefront,
                              color: Colors.white, size: 18),
                        ),
                        title: Text(v.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13)),
                        subtitle: Text(
                          '${v.tags} — ${bookingArabicDistance(v.distanceKm)}\n'
                          'من ${bookingArabicPrice(v.priceFrom)} · ${v.nextSlotLabel}',
                          style: const TextStyle(
                              fontSize: 11, height: 1.5),
                        ),
                        isThreeLine: true,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        bottomNavigationBar: const _HomeNavBar(),
      ),
    );
  }
}

/// The greeting header (design b1): avatar ي, صباح الخير يا يوسف,
/// محتاج تحجز إيه النهاردة؟.
class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        CircleAvatar(
          backgroundColor: Colors.teal,
          child: Text('ي', style: TextStyle(color: Colors.white)),
        ),
        SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('صباح الخير يا يوسف',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
            SizedBox(height: 2),
            Text('محتاج تحجز إيه النهاردة؟',
                style:
                    TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          ],
        ),
      ],
    );
  }
}

/// The promo banner (design b1): خصم ٢٥٪ على أول حجز + احجز دلوقتي.
class _PromoBanner extends StatelessWidget {
  const _PromoBanner({required this.promo});

  final BookingPromo promo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.teal.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.teal.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(promo.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 4),
                Text(promo.subtitle,
                    style:
                        const TextStyle(fontSize: 11, height: 1.5)),
              ],
            ),
          ),
          FilledButton(
            onPressed: () {},
            style: FilledButton.styleFrom(backgroundColor: Colors.teal),
            child: Text(promo.cta,
                style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

/// The design's bottom nav with الرئيسية active (pure UI, rule 12).
class _HomeNavBar extends StatelessWidget {
  const _HomeNavBar();

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: 0,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home), label: 'الرئيسية'),
        NavigationDestination(
            icon: Icon(Icons.calendar_month), label: 'حجوزاتي'),
        NavigationDestination(
            icon: Icon(Icons.person_outline), label: 'حسابي'),
      ],
    );
  }
}
