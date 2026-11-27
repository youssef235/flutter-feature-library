import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/booking_service_detail.dart';
import '../cubit/booking_catalog_cubit.dart';
import '../widgets/booking_format.dart';

Color get _sky => MidnightTint.sky.acc;

/// The service detail (design b2): hero, title block, stats, the selectable
/// package cards, the description, and the يبدأ من + اختار الموعد
/// footer. Arabic-first RTL, pure UI (rule 12).
class BookingServiceScreen extends StatelessWidget {
  const BookingServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.sky,
      bottom: const _ServiceFooter(),
      child: BlocBuilder<BookingCatalogCubit, BookingCatalogState>(
        builder: (context, state) {
          final service = state.service;
          if (state.serviceStatus != BookingCatalogStatus.ready ||
              service == null) {
            if (state.serviceStatus == BookingCatalogStatus.failure) {
              return Center(
                child: Text(
                  state.errorMessage ?? 'حصل خطأ',
                  style: TextStyle(color: Midnight.muted),
                ),
              );
            }
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              const _Hero(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.title,
                      style: TextStyle(
                        color: Midnight.ink,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${service.venueName} — ${service.area}',
                      style: TextStyle(
                        color: _sky,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Icon(
                                  Icons.star_rounded,
                                  size: 12,
                                  color: MidnightTint.amber.acc,
                                ),
                              ),
                              TextSpan(
                                text:
                                    ' ${bookingArabicRating(service.rating)} ',
                              ),
                              TextSpan(
                                text:
                                    '(${bookingArabicDigits('${service.reviewCount}')} تقييم)',
                                style: TextStyle(color: Midnight.muted),
                              ),
                            ],
                          ),
                          style: TextStyle(color: Midnight.ink, fontSize: 11),
                        ),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'المدة: ',
                                style: TextStyle(color: Midnight.muted),
                              ),
                              TextSpan(
                                text: bookingArabicDuration(
                                  service.durationMin,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          style: TextStyle(color: Midnight.ink, fontSize: 11),
                        ),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'يبعد ',
                                style: TextStyle(color: Midnight.muted),
                              ),
                              TextSpan(
                                text: bookingArabicDistance(service.distanceKm),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          style: TextStyle(color: Midnight.ink, fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'اختار الباقة',
                      style: TextStyle(
                        color: Midnight.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 11),
                    for (var i = 0; i < service.packages.length; i++)
                      _PackageCard(
                        bookingPackage: service.packages[i],
                        selected: state.selectedPackageIndex == i,
                        onTap: () => context
                            .read<BookingCatalogCubit>()
                            .selectPackage(i),
                      ),
                    const SizedBox(height: 6),
                    GlassCard(
                      radius: 17,
                      padding: const EdgeInsets.all(15),
                      child: Text(
                        service.description,
                        style: TextStyle(
                          color: Midnight.label,
                          fontSize: 11.5,
                          height: 1.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Hero block: sky gradient panel with the service glyph and the
/// back / favourite buttons.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    Widget roundBtn(IconData icon, VoidCallback? onTap) => GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0x14FFFFFF),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: Midnight.line),
        ),
        child: Icon(icon, size: 18, color: Midnight.ink),
      ),
    );
    return Container(
      height: 255,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0C3B5C), Color(0xFF0A1A30)],
        ),
        border: Border(bottom: BorderSide(color: Midnight.line)),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Center(child: Icon(Icons.content_cut, size: 92, color: _sky)),
            Positioned(
              top: 14,
              right: 20,
              child: roundBtn(
                Icons.chevron_right,
                () => Navigator.of(context).maybePop(),
              ),
            ),
            Positioned(
              top: 14,
              left: 20,
              child: roundBtn(Icons.favorite_border, null),
            ),
          ],
        ),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: selected
                ? MidnightTint.sky.acc.withValues(alpha: 0.122)
                : Midnight.glass,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: selected ? _sky : Midnight.line,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? _sky : Midnight.muted,
                    width: 2,
                  ),
                ),
                child: selected
                    ? Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _sky,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bookingPackage.name,
                      style: TextStyle(
                        color: Midnight.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${bookingPackage.description} — ${bookingArabicDuration(bookingPackage.durationMin)}',
                      style: TextStyle(color: Midnight.muted, fontSize: 9.5),
                    ),
                  ],
                ),
              ),
              Text(
                bookingArabicPrice(bookingPackage.priceEgp),
                style: TextStyle(
                  color: _sky,
                  fontSize: 14,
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
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'يبدأ من',
                      style: TextStyle(color: Midnight.muted, fontSize: 9.5),
                    ),
                    Text(
                      bookingArabicPrice(price),
                      style: TextStyle(
                        color: Midnight.ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GradientButton(
                    tint: MidnightTint.sky,
                    label: 'اختار الموعد',
                    onPressed: () => context
                        .read<BookingCatalogCubit>()
                        .requestSlotSelection(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
