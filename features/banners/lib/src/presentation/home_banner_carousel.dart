import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../banners_config.dart';
import '../data/home_banners_repository.dart';
import '../domain/entities/home_banner.dart';
import '../banners_strings.dart';

/// The strip itself. It says which state it is in instead of drawing an empty
/// frame: a soft placeholder while it loads, a line saying no banners are
/// published when the app has none, and a line with a retry when the call
/// failed. A silent box made "no banners" and "the call failed" look exactly
/// the same, which is how a banner that never showed went unnoticed.
class HomeBannerCarousel extends StatefulWidget {
  const HomeBannerCarousel({
    super.key,
    required this.repository,
    this.config = const BannersConfig(),
    this.onOpen,
    this.strings,
  });

  final HomeBannersRepository repository;
  final BannersConfig config;

  /// Null reads the app's own language at build time.
  final BannersStrings? strings;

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
  BannersStrings get _s => widget.strings ?? BannersStrings.forAppLanguage;

  final PageController _pages = PageController();
  List<HomeBanner> _items = const [];
  Timer? _timer;
  int _index = 0;
  _StripStatus _status = _StripStatus.loading;

  @override
  void initState() {
    super.initState();
    _load();
    AppRefresh.resumed.addListener(_reloadOnShow);
  }

  /// The strip follows the screen it sits on: when its tab comes back to the
  /// front, or the app returns from the background, the owner's newest
  /// banners replace what was on screen.
  bool? _active;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = ScreenActivity.of(context);
    final was = _active;
    _active = active;
    if (was == false && active) _reloadOnShow();
  }

  void _reloadOnShow() {
    if (!mounted || _active == false) return;
    _load(silent: true);
  }

  @override
  void dispose() {
    AppRefresh.resumed.removeListener(_reloadOnShow);
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent && mounted && _status != _StripStatus.loading) {
      setState(() => _status = _StripStatus.loading);
    }
    List<HomeBanner> items;
    try {
      items = await widget.repository.home();
    } on HomeBannersException catch (e) {
      if (!mounted) return;
      if (e.code == 'FEATURE_NOT_ENABLED') {
        // The app did not pick the banners feature: there is no strip to show
        // and nothing for the owner to fix, so no error line and no retry.
        setState(() {
          _items = const [];
          _status = _StripStatus.hidden;
        });
        return;
      }
      setState(() {
        _items = const [];
        _status = _StripStatus.failed;
      });
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _items = const [];
        _status = _StripStatus.failed;
      });
      return;
    }
    if (!mounted) return;
    final visible = items
        .where((b) => b.imageUrl.isNotEmpty)
        .take(widget.config.maxBanners)
        .toList();
    setState(() {
      _items = visible;
      _status = visible.isEmpty ? _StripStatus.empty : _StripStatus.ready;
    });
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    if (!widget.config.autoPlay || _items.length < 2) return;
    _timer = Timer.periodic(Duration(seconds: widget.config.intervalSeconds), (
      _,
    ) {
      if (!mounted || !_pages.hasClients) return;
      final next = (_index + 1) % _items.length;
      _pages.animateToPage(
        next,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    });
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
    if (_status != _StripStatus.ready) {
      return switch (_status) {
        _StripStatus.loading => const _StripPlaceholder(),
        _StripStatus.empty => _StripNotice(
          key: const Key('banners.empty'),
          icon: Icons.image_outlined,
          text: _s.empty,
        ),
        _StripStatus.failed => _StripNotice(
          key: const Key('banners.failed'),
          icon: Icons.cloud_off_outlined,
          text: _s.failed,
          actionLabel: _s.retry,
          onAction: _load,
        ),
        // The feature is not in the app: nothing to show and nothing to say.
        _StripStatus.hidden => const SizedBox.shrink(),
        _StripStatus.ready => const SizedBox.shrink(),
      };
    }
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
              final hasText =
                  banner.title.isNotEmpty || banner.subtitle.isNotEmpty;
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
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                28,
                                16,
                                14,
                              ),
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

enum _StripStatus { loading, ready, empty, failed, hidden }

/// The soft block a home shows while the strip loads, so the page does not
/// jump when the banners land.
class _StripPlaceholder extends StatelessWidget {
  const _StripPlaceholder();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const Key('banners.loading'),
      height: 176,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: .5),
        borderRadius: BorderRadius.circular(18),
      ),
    );
  }
}

/// One line for a strip with nothing to show. The empty state and the failed
/// state read differently on purpose: only the failed one offers a retry.
class _StripNotice extends StatelessWidget {
  const _StripNotice({
    super.key,
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: scheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}
