import 'package:flutter/foundation.dart' show ValueListenable, ValueNotifier;
import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_catalog_config.dart';
import '../../booking_catalog_events.dart';
import '../../domain/entities/booking_home.dart';
import '../../domain/entities/booking_specialty.dart';
import '../../domain/entities/booking_venue.dart';
import '../../booking_catalog_strings.dart';
import '../cubit/booking_catalog_cubit.dart';
import '../widgets/booking_format.dart';
import 'booking_venue_screen.dart';
import 'booking_specialist_screen.dart';

/// The bookings home (design b1): greeting, search, the promo banner,
/// specialty chips, featured specialists and nearby venues.
/// Arabic-first RTL, pure UI (rule 12).
class BookingHomeScreen extends StatelessWidget {
  const BookingHomeScreen({
    super.key,
    required this.config,
    this.userName,
    this.clock,
    this.profileEnabled = true,
    this.strings,
  });

  /// Null reads the app's own language at build time.
  final BookingCatalogStrings? strings;

  /// Display name for the greeting; null shows a generic greeting.
  final ValueListenable<String?>? userName;

  /// The clock the greeting reads, so a test can pin the time of day.
  /// Null means the device clock.
  final DateTime Function()? clock;

  final BookingCatalogConfig config;

  /// False when the app carries no profile screen: the avatar then stays a
  /// plain avatar instead of a button that goes nowhere.
  final bool profileEnabled;

  /// The promo CTA (design b1 «احجز الآن»). The banner promises a first
  /// booking, so it opens a real bookable route: the nearest venue's service
  /// list. A hardcoded service id can be missing from the server, and then the
  /// most prominent button on the home leads to a dead end.
  void _openPromo(BuildContext context) {
    final cubit = context.read<BookingCatalogCubit>();
    final home = cubit.state.home;
    final venues = home?.nearbyVenues ?? const <BookingVenue>[];
    if (venues.isNotEmpty) {
      openBookingVenue(context, venues.first.id);
      return;
    }
    final specialists = home?.featuredSpecialists ?? const <SpecialistCard>[];
    if (specialists.isNotEmpty) {
      _openSpecialist(context, specialists.first.id);
      return;
    }
    cubit.refresh();
  }

  void _openSpecialist(BuildContext context, String specialistId) {
    final cubit = context.read<BookingCatalogCubit>();
    cubit.openSpecialist(specialistId);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: const BookingSpecialistScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = strings ?? BookingCatalogStrings.forAppLanguage;
    return ScreenRefresh(
      onRefresh: () => context.read<BookingCatalogCubit>().refresh(),
      color: Midnight.action,
      backgroundColor: Midnight.surface,
      child: MidnightScaffold(
        tint: MidnightTint.app,
        bottom: EmbeddedInShell.of(context)
            ? null
            : _HomeNavBar(
                s: s,
                onTap: (i) {
                  final cubit = context.read<BookingCatalogCubit>();
                  if (i == 1) cubit.navigate(BookingNavDestination.myBookings);
                  if (i == 2) cubit.navigate(BookingNavDestination.profile);
                },
              ),
        child: SafeArea(
          child: BlocBuilder<BookingCatalogCubit, BookingCatalogState>(
            builder: (context, state) {
              if (state.status != BookingCatalogStatus.ready ||
                  state.home == null) {
                if (state.status == BookingCatalogStatus.failure) {
                  return ErrorRetry(
                    message: state.errorMessage ?? s.error,
                    onRetry: context.read<BookingCatalogCubit>().retry,
                  );
                }
                return const Center(child: CircularProgressIndicator());
              }
              final home = state.home!;
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                children: [
                  _GreetingHeader(
                    s: s,
                    userName,
                    now: (clock ?? DateTime.now)(),
                    onTap: profileEnabled
                        ? () => context.read<BookingCatalogCubit>().navigate(
                            BookingNavDestination.profile,
                          )
                        : null,
                  ),
                  const SizedBox(height: 14),
                  _SearchBar(
                    s: s,
                    onTap: () => context.read<BookingCatalogCubit>().navigate(
                      BookingNavDestination.search,
                    ),
                  ),
                  // A feature that fills this named slot lands here without the
                  // booking catalog importing it (rule 11). The banners strip is
                  // one; an empty slot leaves the home exactly as it was.
                  if (FeatureSlots.widgetFor(context, FeatureSlots.homeTop)
                      case final Widget strip) ...[
                    const SizedBox(height: 14),
                    strip,
                  ],
                  if (config.promoEnabled) ...[
                    const SizedBox(height: 14),
                    _PromoBanner(
                      promo: home.promo,
                      onTap: () => _openPromo(context),
                    ),
                  ],
                  const SizedBox(height: 16),
                  _SectionTitle(s.specialties),
                  Row(
                    children: [
                      for (var i = 0; i < home.specialties.length; i++) ...[
                        if (i > 0) const SizedBox(width: 9),
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                context.read<BookingCatalogCubit>().navigate(
                                  BookingNavDestination.search,
                                  query: home.specialties[i].name,
                                ),
                            child: _SpecialtyTile(
                              specialty: home.specialties[i],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (home.featuredSpecialists.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _SectionTitle(s.featuredSpecialists),
                    SizedBox(
                      height: 112,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (
                            var i = 0;
                            i < home.featuredSpecialists.length;
                            i++
                          )
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 9),
                              child: GestureDetector(
                                onTap: () => _openSpecialist(
                                  context,
                                  home.featuredSpecialists[i].id,
                                ),
                                child: _SpecialistCard(
                                  specialist: home.featuredSpecialists[i],
                                  index: i,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  if (home.nearbyVenues.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _SectionTitle(s.nearYou),
                  ],
                  if (home.featuredSpecialists.isEmpty &&
                      home.nearbyVenues.isEmpty)
                    EmptyState(
                      icon: Icons.event_available,
                      message: s.noServices,
                    ),
                  for (final v in home.nearbyVenues)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: GestureDetector(
                        // Keyed so a walk can open a venue without knowing its
                        // name: the names are the owner's data, the key is the
                        // server's id.
                        key: Key('venue_card_${v.id}'),
                        onTap: () => openBookingVenue(context, v.id),
                        child: _VenueRow(venue: v, s: s),
                      ),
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

Color get _accent => Midnight.action;

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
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
      ],
    ),
  );
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap, this.s});

  /// Null reads the app's own language.
  final BookingCatalogStrings? s;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
      decoration: BoxDecoration(
        color: Midnight.surface,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: Midnight.line),
        boxShadow: Midnight.cardShadow,
      ),
      child: Row(
        children: [
          Icon(Icons.search, size: 16, color: Midnight.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              (s ?? BookingCatalogStrings.forAppLanguage).searchHint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Midnight.muted, fontSize: 12),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SpecialtyTile extends StatelessWidget {
  const _SpecialtyTile({required this.specialty});

  final BookingSpecialty specialty;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(6, 12, 6, 10),
    decoration: BoxDecoration(
      color: Midnight.surface,
      borderRadius: BorderRadius.circular(MidnightAppRadius.image),
      border: Border.all(color: Midnight.line),
      boxShadow: Midnight.cardShadow,
    ),
    child: Column(
      children: [
        // A specialty with a photo draws it in the chip's own icon slot. The
        // image needs a size: with none it asks for the whole chip, and a
        // tile in a row of four cannot give it one, so the home drew nothing
        // at all under «التخصصات».
        ContentImage(
          imageUrl: specialty.imageUrl,
          iconKey: specialty.iconKey,
          iconSize: 26,
          color: Midnight.action,
          width: 34,
          height: 34,
        ),
        const SizedBox(height: 8),
        Text(
          PlatformText.of(AppMoney.serverText(specialty.name)),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Midnight.ink,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _SpecialistCard extends StatelessWidget {
  const _SpecialistCard({required this.specialist, required this.index});

  final SpecialistCard specialist;
  final int index;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 118,
      child: GlassCard(
        radius: MidnightAppRadius.image,
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              margin: const EdgeInsets.only(bottom: 7),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Midnight.action.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.antiAlias,
              child: Builder(
                builder: (_) {
                  final initial = Text(
                    specialist.initial,
                    style: TextStyle(
                      color: Midnight.action,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  );
                  final url = specialist.imageUrl;
                  if (url == null || url.isEmpty) return initial;
                  return ContentImage(
                    imageUrl: url,
                    iconKey: 'booking_catalog',
                    color: Midnight.imgBg,
                    iconSize: 22,
                    width: 48,
                    height: 48,
                    fallback: Center(child: initial),
                  );
                },
              ),
            ),
            Text(
              specialist.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Midnight.ink,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text.rich(
              TextSpan(
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: AppIcon('ui_star', size: 11, color: Midnight.muted),
                  ),
                  TextSpan(text: ' ${bookingArabicRating(specialist.rating)}'),
                  TextSpan(text: ' · ${specialist.title}'),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: MidnightType.meta.copyWith(color: Midnight.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _VenueRow extends StatelessWidget {
  const _VenueRow({required this.venue, this.s});

  /// Null reads the app's own language.
  final BookingCatalogStrings? s;

  final BookingVenue venue;

  @override
  Widget build(BuildContext context) => GlassCard(
    radius: 2,
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
    child: Row(
      children: [
        Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Midnight.action.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(MidnightAppRadius.image),
          ),
          clipBehavior: Clip.antiAlias,
          child: venue.imageUrl == null
              // A place, not a shop: the clinic was wearing a storefront.
              ? AppIcon('booking_branches', size: 22, color: Midnight.action)
              : ContentImage(
                  imageUrl: venue.imageUrl,
                  iconKey: venue.iconKey,
                  iconSize: 22,
                  color: Midnight.muted,
                ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                venue.name,
                style: TextStyle(
                  color: Midnight.ink,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                // A venue's tag is a catalogue specialty where the owner
                // picked one, so the dictionary translates what it knows and
                // leaves the owner's own words alone.
                PlatformText.of(venue.tags),
                style: MidnightType.meta.copyWith(color: Midnight.muted),
              ),
            ],
          ),
        ),
        Column(
          children: [
            Text(
              (s ?? BookingCatalogStrings.forAppLanguage).fromPrice(
                bookingArabicPrice(venue.priceFrom),
              ),
              style: TextStyle(
                color: _accent,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              PlatformText.of(venue.nextSlotLabel),
              style: MidnightType.meta.copyWith(color: Midnight.muted),
            ),
          ],
        ),
      ],
    ),
  );
}

/// The greeting header (design b1): avatar ي, صباح الخير يا يوسف,
/// محتاج تحجز إيه النهاردة؟.
/// صباح الخير before noon, مساء الخير after it: the greeting follows the
/// clock, never a fixed string.
String bookingGreeting(DateTime now, [BookingCatalogStrings? strings]) {
  final t = strings ?? BookingCatalogStrings.forAppLanguage;
  return now.hour < 12 ? t.goodMorning : t.goodEvening;
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader(
    this.userName, {
    required this.onTap,
    required this.now,
    this.s,
  });

  final ValueListenable<String?>? userName;

  /// Null reads the app's own language.
  final BookingCatalogStrings? s;

  /// Null when the app has no profile screen: the avatar is drawn, but it is
  /// not a button and nothing is promised by pressing it.
  final VoidCallback? onTap;
  final DateTime now;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String?>(
    valueListenable: userName ?? ValueNotifier<String?>(null),
    builder: (context, name, _) => _row(name?.trim() ?? ''),
  );

  Widget _row(String name) {
    final t = s ?? BookingCatalogStrings.forAppLanguage;
    final greeting = bookingGreeting(now, s);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.greeting(greeting, name.split(' ').first),
                style: TextStyle(color: Midnight.muted, fontSize: 11),
              ),
              SizedBox(height: 2),
              Text(
                t.whatToBook,
                style: TextStyle(
                  color: Midnight.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        // Measured live on the clinic preview: the whole greeting row reached
        // the reader as one button reading «مساء الخير محتاج تحجز إيه
        // النهاردة؟», with no hint of what pressing it does, because the
        // avatar's tap merged the row's texts into its node. The avatar is its
        // own boundary and says where it goes — and when the app carries no
        // profile screen it is no button at all, because measured live it then
        // announced «حسابي» and went nowhere.
        Semantics(
          button: onTap != null,
          container: true,
          label: onTap == null ? null : t.account,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Midnight.action.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: name.isEmpty
                  ? AppIcon('ui_user', size: 20, color: Midnight.action)
                  : Text(
                      name.characters.first,
                      style: TextStyle(
                        color: Midnight.action,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The promo banner (design b1): خصم ٢٥٪ على أول حجز + احجز الآن.
class _PromoBanner extends StatelessWidget {
  const _PromoBanner({required this.promo, required this.onTap});

  final BookingPromo promo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        // The banner carries the action colour itself: a shade deeper at the
        // foot, so it reads as one lit surface instead of a white card.
        gradient: LinearGradient(
          begin: AlignmentDirectional.topCenter,
          end: AlignmentDirectional.bottomCenter,
          colors: [
            Midnight.action,
            Color.lerp(Midnight.action, const Color(0xFF000000), 0.16)!,
          ],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (promo.imageUrl != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: SizedBox(
                width: 54,
                height: 54,
                child: ContentImage(
                  imageUrl: promo.imageUrl,
                  iconSize: 24,
                  color: _accent,
                ),
              ),
            ),
            const SizedBox(width: 12),
          ] else ...[
            // No banner art from the backend: a large muted mark instead of a
            // blank half-card.
            SizedBox(
              width: 54,
              height: 54,
              child: Center(
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(
                      MidnightAppRadius.image,
                    ),
                  ),
                  child: AppIcon('ui_ticket', size: 26, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  PlatformText.of(AppMoney.serverText(promo.title)),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  PlatformText.of(AppMoney.serverText(promo.subtitle)),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 9),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Text(
                    PlatformText.of(promo.cta),
                    style: TextStyle(
                      color: Midnight.action,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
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

/// The design's bottom nav with الرئيسية active (pure UI, rule 12).
class _HomeNavBar extends StatelessWidget {
  const _HomeNavBar({required this.onTap, this.s});

  final void Function(int index) onTap;

  /// Null reads the app's own language.
  final BookingCatalogStrings? s;

  List<(String, IconData, String)> get _items {
    final t = s ?? BookingCatalogStrings.forAppLanguage;
    return [
      ('home', Icons.home_rounded, t.tabHome),
      ('my_bookings', Icons.calendar_month_rounded, t.tabMyBookings),
      ('profile', Icons.person_rounded, t.tabProfile),
    ];
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: GlassCard(
        radius: 2,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
        child: Row(
          children: [
            for (var i = 0; i < _items.length; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIcon(
                        _items[i].$1,
                        size: 20,
                        color: i == 0 ? _accent : Midnight.muted,
                        fallbackIcon: _items[i].$2,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _items[i].$3,
                        style: TextStyle(
                          color: i == 0 ? _accent : Midnight.muted,
                          fontSize: 11,
                          fontWeight: i == 0
                              ? FontWeight.w800
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
