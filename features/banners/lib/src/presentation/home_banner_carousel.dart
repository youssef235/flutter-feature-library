import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../banners_config.dart';
import '../data/home_banners_repository.dart';
import '../domain/entities/home_banner.dart';

/// The strip itself. It shows nothing while it loads and nothing when the app
/// has no banners, so a home never carries an empty frame.
class HomeBannerCarousel extends StatefulWidget {
  const HomeBannerCarousel({
    super.key,
    required this.repository,
    this.config = const BannersConfig(),
    this.onOpen,
  });

  final HomeBannersRepository repository;
  final BannersConfig config;

  /// Called with the banner's `target` when a banner is tapped.
  final void Function(String target)? onOpen;

  /// The route each target names. A host that names its screens differently
  /// passes its own [onOpen].
  static const Map<String, String> targetRoutes = {
    'store_catalog': '/store',
    'menu': '/catalog/menu',
    'bookables': '/booking-home',
  };

  static String? routeFor(String target) => targetRoutes[target];

  @override
  State<HomeBannerCarousel> createState() => _HomeBannerCarouselState();
}

class _HomeBannerCarouselState extends State<HomeBannerCarousel> {
  final PageController _pages = PageController();
  List<HomeBanner> _items = const [];
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    List<HomeBanner> items;
    try {
      items = await widget.repository.home();
    } catch (_) {
      items = const [];
    }
    if (!mounted) return;
    setState(() {
      _items = items
          .where((b) => b.imageUrl.isNotEmpty)
          .take(widget.config.maxBanners)
          .toList();
    });
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    if (!widget.config.autoPlay || _items.length < 2) return;
    _timer = Timer.periodic(
      Duration(seconds: widget.config.intervalSeconds),
      (_) {
        if (!mounted || !_pages.hasClients) return;
        final next = (_index + 1) % _items.length;
        _pages.animateToPage(
          next,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      },
    );
  }

  void _tap(HomeBanner banner) {
    final open = widget.onOpen;
    if (open != null) {
      open(banner.target);
      return;
    }
    final route = HomeBannerCarousel.routeFor(banner.target);
    if (route != null) Navigator.of(context).pushNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(18);
    return Column(
      children: [
        SizedBox(
          height: 176,
          child: PageView.builder(
            controller: _pages,
            itemCount: _items.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) {
              final banner = _items[i];
              final hasText = banner.title.isNotEmpty || banner.subtitle.isNotEmpty;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: GestureDetector(
                  onTap: () => _tap(banner),
                  child: ClipRRect(
                    borderRadius: radius,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          banner.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              ColoredBox(color: scheme.surfaceContainerHighest),
                        ),
                        if (hasText)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(16, 28, 16, 14),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    scheme.shadow.withValues(alpha: 0),
                                    scheme.shadow.withValues(alpha: .55),
                                  ],
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (banner.title.isNotEmpty)
                                    Text(
                                      banner.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(color: scheme.onPrimary),
                                    ),
                                  if (banner.subtitle.isNotEmpty)
                                    Text(
                                      banner.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(color: scheme.onPrimary),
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
            },
          ),
        ),
        if (_items.length > 1) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _items.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _index ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _index
                        ? scheme.primary
                        : scheme.primary.withValues(alpha: .25),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
