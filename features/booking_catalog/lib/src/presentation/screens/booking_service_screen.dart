import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/booking_service_detail.dart';
import '../cubit/booking_catalog_cubit.dart';
import '../widgets/booking_format.dart';

/// The service detail (design b2): title block, stats, the selectable
/// package cards, the description, and the يبدأ من + اختار الموعد
/// footer. Arabic-first RTL, pure UI (rule 12).
class BookingServiceScreen extends StatelessWidget {
  const BookingServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(automaticallyImplyLeading: true),
        body: SafeArea(
          child: BlocBuilder<BookingCatalogCubit, BookingCatalogState>(
            builder: (context, state) {
              final service = state.service;
              if (state.serviceStatus != BookingCatalogStatus.ready ||
                  service == null) {
                if (state.serviceStatus == BookingCatalogStatus.failure) {
                  return Center(
                      child: Text(state.errorMessage ?? 'حصل خطأ'));
                }
                return const Center(child: CircularProgressIndicator());
              }
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(service.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 18)),
                  const SizedBox(height: 4),
                  Text('${service.venueName} — ${service.area}',
                      style: const TextStyle(
                          fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Text(
                          '★ ${bookingArabicRating(service.rating)} '
                          '(${bookingArabicDigits('${service.reviewCount}')} تقييم)',
                          style: const TextStyle(fontSize: 12)),
                      Text(
                          'المدة: ${bookingArabicDuration(service.durationMin)}',
                          style: const TextStyle(fontSize: 12)),
                      Text(
                          'يبعد ${bookingArabicDistance(service.distanceKm)}',
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('اختار الباقة',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 8),
                  for (var i = 0; i < service.packages.length; i++)
                    _PackageCard(
                      bookingPackage: service.packages[i],
                      selected: state.selectedPackageIndex == i,
                      onTap: () => context
                          .read<BookingCatalogCubit>()
                          .selectPackage(i),
                    ),
                  const SizedBox(height: 12),
                  Text(service.description,
                      style: const TextStyle(fontSize: 12, height: 1.7)),
                  const SizedBox(height: 72),
                ],
              );
            },
          ),
        ),
        bottomSheet: const _ServiceFooter(),
      ),
    );
  }
}

/// One selectable package card (design b2).
class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.bookingPackage,
    required this.selected,
    required this.onTap,
  });

  final BookingPackage bookingPackage;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: selected ? Colors.teal : Theme.of(context).dividerColor,
            width: selected ? 2 : 1),
      ),
      child: ListTile(
        onTap: onTap,
        title: Text(bookingPackage.name,
            style: const TextStyle(
                fontWeight: FontWeight.w700, fontSize: 13)),
        subtitle: Text(
            '${bookingPackage.description} — ${bookingArabicDuration(bookingPackage.durationMin)}',
            style: const TextStyle(fontSize: 11)),
        trailing: Text(
            bookingArabicPrice(bookingPackage.priceEgp),
            style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: Colors.teal)),
      ),
    );
  }
}

/// The sticky footer (design b2): يبدأ من <price> + اختار الموعد.
class _ServiceFooter extends StatelessWidget {
  const _ServiceFooter();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingCatalogCubit, BookingCatalogState>(
      builder: (context, state) {
        final service = state.service;
        if (service == null) return const SizedBox.shrink();
        final index = state.selectedPackageIndex;
        final price = index >= 0
            ? service.packages[index].priceEgp
            : service.priceFrom;
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
                top: BorderSide(color: Theme.of(context).dividerColor)),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('يبدأ من',
                      style:
                          TextStyle(fontSize: 10, color: Colors.grey)),
                  Text(bookingArabicPrice(price),
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16)),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FilledButton(
                  onPressed: () => context
                      .read<BookingCatalogCubit>()
                      .requestSlotSelection(),
                  style: FilledButton.styleFrom(
                      backgroundColor: Colors.teal),
                  child: const Text('اختار الموعد'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
