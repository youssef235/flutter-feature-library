import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/booking_venue_detail.dart';
import '../cubit/booking_catalog_cubit.dart';
import '../widgets/booking_format.dart';
import 'booking_service_screen.dart';
import 'booking_specialist_screen.dart';

Color get _accent => Midnight.action;
Color get _accentInk => Midnight.bg;

/// Opens the detail of the venue the user tapped. The id comes from the
/// tapped card; nothing is hardcoded.
void openBookingVenue(BuildContext context, String venueId) {
  final cubit = context.read<BookingCatalogCubit>();
  cubit.openVenue(venueId);
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: '/booking/venue'),
      builder: (_) =>
          BlocProvider.value(value: cubit, child: const BookingVenueScreen()),
    ),
  );
}

/// A venue's page: header, its services and its specialists. Pure UI
/// (rule 12). Area, rating and description appear only when the backend
/// sends them; a venue with no services or specialists says so.
class BookingVenueScreen extends StatelessWidget {
  const BookingVenueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: SafeArea(
        child: BlocBuilder<BookingCatalogCubit, BookingCatalogState>(
          builder: (context, state) {
            final venue = state.venue;
            if (state.venueStatus == BookingCatalogStatus.failure) {
              return Column(
                children: [
                  MidnightAppBar(
                    title: 'المكان',
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: ErrorRetry(
                      message: state.errorMessage ?? 'حصل خطأ',
                      onRetry: context.read<BookingCatalogCubit>().retry,
                    ),
                  ),
                ],
              );
            }
            if (state.venueStatus != BookingCatalogStatus.ready ||
                venue == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return Column(
              children: [
                MidnightAppBar(
                  title: venue.name,
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      _Header(venue: venue),
                      const SizedBox(height: 20),
                      const _Title('الخدمات'),
                      if (venue.services.isEmpty)
                        const _Empty('لا توجد خدمات متاحة في هذا المكان حاليًا')
                      else
                        for (final s in venue.services) _ServiceRow(service: s),
                      const SizedBox(height: 12),
                      const _Title('الأخصائيون'),
                      if (venue.specialists.isEmpty)
                        const _Empty('لا يوجد أخصائيون مسجّلون في هذا المكان')
                      else
                        for (final p in venue.specialists)
                          _SpecialistRow(specialist: p),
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
  const _Title(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: TextStyle(
        color: Midnight.ink,
        fontSize: 14,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => GlassCard(
    radius: 17,
    padding: const EdgeInsets.all(16),
    child: Text(
      text,
      key: const Key('venue_empty'),
      style: TextStyle(color: Midnight.muted, fontSize: 12.5, height: 1.5),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.venue});
  final BookingVenueDetail venue;

  @override
  Widget build(BuildContext context) {
    // No distance line: the number comes from what the owner typed in the
    // dashboard, not from the customer's location, so it is not shown.
    final meta = <String>[
      if (venue.area != null) venue.area!,
    ].join(' · ');
    return GlassCard(
      radius: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: _accent.withValues(alpha: 0.141),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Midnight.line),
                ),
                clipBehavior: Clip.antiAlias,
                child: venue.imageUrl == null && venue.iconKey == null
                    ? Icon(Icons.storefront, size: 28, color: _accent)
                    : ContentImage(
                        imageUrl: venue.imageUrl,
                        iconKey: venue.iconKey,
                        iconSize: 28,
                        color: _accent,
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      venue.name,
                      style: TextStyle(
                        color: Midnight.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (venue.tags.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        venue.tags,
                        style: TextStyle(color: Midnight.muted, fontSize: 11.5),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (meta.isNotEmpty || venue.rating != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (venue.rating != null) ...[
                  Icon(
                    Icons.star_rounded,
                    size: 15,
                    color: Midnight.action,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    bookingArabicRating(venue.rating!),
                    key: const Key('venue_rating'),
                    style: TextStyle(
                      color: Midnight.ink,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                if (meta.isNotEmpty)
                  Flexible(
                    child: Text(
                      meta,
                      key: const Key('venue_meta'),
                      style: TextStyle(color: Midnight.muted, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ],
          if (venue.description != null) ...[
            const SizedBox(height: 10),
            Text(
              venue.description!,
              key: const Key('venue_description'),
              style: TextStyle(
                color: Midnight.ink.withValues(alpha: 0.85),
                fontSize: 12.5,
                height: 1.6,
              ),
            ),
          ],
          if (venue.priceFrom > 0 || venue.nextSlotLabel.isNotEmpty) ...[
            const SizedBox(height: 12),
            Divider(height: 1, color: Midnight.line),
            const SizedBox(height: 12),
            Row(
              children: [
                if (venue.priceFrom > 0)
                  Text(
                    'من ${bookingArabicPrice(venue.priceFrom)}',
                    style: TextStyle(
                      color: _accent,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                const Spacer(),
                if (venue.nextSlotLabel.isNotEmpty)
                  Text(
                    venue.nextSlotLabel,
                    style: TextStyle(color: Midnight.muted, fontSize: 11.5),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({required this.service});
  final VenueServiceItem service;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: GestureDetector(
        key: Key('venue_service_${service.id}'),
        onTap: () {
          final cubit = context.read<BookingCatalogCubit>();
          cubit.openService(service.id);
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => BlocProvider.value(
                value: cubit,
                child: const BookingServiceScreen(),
              ),
            ),
          );
        },
        child: GlassCard(
          radius: 17,
          padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.title,
                      style: TextStyle(
                        color: Midnight.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      [
                        if (service.durationMin > 0)
                          bookingArabicDuration(service.durationMin),
                        if (service.rating != null)
                          'تقييم ${bookingArabicRating(service.rating!)}',
                      ].join(' · '),
                      style: TextStyle(color: Midnight.muted, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              Text(
                'من ${bookingArabicPrice(service.priceFrom)}',
                style: TextStyle(
                  color: _accent,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpecialistRow extends StatelessWidget {
  const _SpecialistRow({required this.specialist});
  final VenueSpecialistItem specialist;

  @override
  Widget build(BuildContext context) {
    final initial = Text(
      specialist.initial,
      style: TextStyle(
        color: _accentInk,
        fontSize: 16,
        fontWeight: FontWeight.w900,
      ),
    );
    final url = specialist.imageUrl;
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: GestureDetector(
        key: Key('venue_specialist_${specialist.id}'),
        onTap: () {
          final cubit = context.read<BookingCatalogCubit>();
          cubit.openSpecialist(specialist.id);
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => BlocProvider.value(
                value: cubit,
                child: const BookingSpecialistScreen(),
              ),
            ),
          );
        },
        child: GlassCard(
          radius: 17,
          padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  border: Border.all(color: Midnight.line),
                ),
                clipBehavior: Clip.antiAlias,
                child: url == null
                    ? initial
                    : ContentImage(
                        imageUrl: url,
                        iconKey: 'booking_catalog',
                        color: Midnight.muted,
                        iconSize: 22,
                        width: 44,
                        height: 44,
                        fallback: Center(child: initial),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      specialist.name,
                      style: TextStyle(
                        color: Midnight.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (specialist.title.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        specialist.title,
                        style: TextStyle(color: Midnight.muted, fontSize: 10.5),
                      ),
                    ],
                  ],
                ),
              ),
              if (specialist.rating != null) ...[
                Icon(
                  Icons.star_rounded,
                  size: 14,
                  color: Midnight.action,
                ),
                const SizedBox(width: 3),
                Text(
                  bookingArabicRating(specialist.rating!),
                  style: TextStyle(
                    color: Midnight.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
