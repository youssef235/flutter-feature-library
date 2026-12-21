import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/booking_service_detail.dart';
import '../cubit/booking_catalog_cubit.dart';
import '../widgets/booking_format.dart';

Color get _accent => Midnight.action;

/// The service detail (design b2): hero, title block, stats, the selectable
/// package cards, the description, and the يبدأ من + اختار الموعد
/// footer. Arabic-first RTL, pure UI (rule 12).
class BookingServiceScreen extends StatelessWidget {
  const BookingServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.app,
      bottom: const _ServiceFooter(),
      child: BlocBuilder<BookingCatalogCubit, BookingCatalogState>(
        builder: (context, state) {
          final service = state.service;
          if (state.serviceStatus != BookingCatalogStatus.ready ||
              service == null) {
            if (state.serviceStatus == BookingCatalogStatus.failure) {
              return ErrorRetry(
                message: state.errorMessage ?? 'حصل خطأ',
                onRetry: context.read<BookingCatalogCubit>().retry,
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
                      // The area is optional on the wire: a missing one leaves
                      // the venue's name alone instead of a dangling dash.
                      [
                        service.venueName,
                        if (service.area?.trim().isNotEmpty ?? false)
                          service.area!,
                      ].join(' — '),
                      style: TextStyle(
                        color: _accent,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (service.rating != null)
                          Text.rich(
                            TextSpan(
                              children: [
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: Icon(
                                    Icons.star_rounded,
                                    size: 12,
                                    color: Midnight.action,
                                  ),
                                ),
                                TextSpan(
                                  text:
                                      ' ${bookingArabicRating(service.rating!)} ',
                                ),
                                TextSpan(
                                  text:
                                      '(${bookingArabicDigits('${service.reviewCount ?? 0}')} تقييم)',
                                  style: TextStyle(color: Midnight.muted),
                                ),
                              ],
                            ),
                            style: TextStyle(
                              color: Midnight.ink,
                              fontSize: 12.5,
                            ),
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
                          style: TextStyle(color: Midnight.ink, fontSize: 12.5),
                        ),
                        // No distance line: the number is typed by the owner
                        // in the dashboard, not computed from the customer's
                        // location, so the screen does not show it.
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'اختار الباقة',
                      style: TextStyle(
                        color: Midnight.ink,
                        fontSize: 15,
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
                    if (service.description?.trim().isNotEmpty ?? false)
                      GlassCard(
                        radius: 17,
                        padding: const EdgeInsets.all(15),
                        child: Text(
                          service.description!,
                          style: TextStyle(
                            color: Midnight.label,
                            fontSize: 13,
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
    Widget roundBtn(IconData icon, VoidCallback? onTap, {String? label}) {
      final button = GestureDetector(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Midnight.glass,
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: Midnight.line),
          ),
          child: Icon(icon, size: 18, color: Midnight.ink),
        ),
      );
      if (label == null) return button;
      return Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: button,
      );
    }
    return Container(
      height: 255,
      decoration: BoxDecoration(
        color: Midnight.placeholder,
        border: Border(bottom: BorderSide(color: Midnight.line)),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Center(
              child: Icon(Icons.content_cut, size: 92, color: Midnight.muted),
            ),
            Positioned(
              top: 14,
              right: 20,
              child: roundBtn(
                Icons.chevron_right,
                () => Navigator.of(context).maybePop(),
                label: 'رجوع',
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
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          decoration: BoxDecoration(
            color: selected
                ? Midnight.action.withValues(alpha: 0.122)
                : Midnight.glass,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: selected ? _accent : Midnight.line,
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
                    color: selected ? _accent : Midnight.muted,
                    width: 2,
                  ),
                ),
                child: selected
                    ? Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _accent,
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
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${bookingPackage.description} — ${bookingArabicDuration(bookingPackage.durationMin)}',
                      style: TextStyle(color: Midnight.muted, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              Text(
                bookingArabicPrice(bookingPackage.priceEgp),
                style: TextStyle(
                  color: _accent,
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
        // «يبدأ من» is the cheapest package, not the selected one: the footer
        // read «يبدأ من ١٢٠» on a service whose first package is 80. With a
        // package chosen the number is that package's price and says so.
        final label = index >= 0 ? 'سعر الباقة' : 'يبدأ من';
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
                      label,
                      style: TextStyle(color: Midnight.muted, fontSize: 11),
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
                  child: PrimaryButton(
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
