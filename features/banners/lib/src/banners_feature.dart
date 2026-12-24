import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'banners_config.dart';
import 'data/home_banners_repository.dart';
import 'presentation/home_banner_carousel.dart';
import 'banners_strings.dart';

/// The `banners` feature module: the home strip the owner fills from the
/// dashboard.
///
/// It registers itself into the home slots a host reads (see [FeatureSlots]),
/// so a store, a restaurant menu or a bookings home shows the strip without
/// importing this package.
final class BannersFeature extends FeatureModule {
  BannersFeature({
    HomeBannersRepository? repository,
    this.config = const BannersConfig(),
  }) : _repositoryOverride = repository;

  static const String stripRoute = '/banners';

  final BannersConfig config;
  final HomeBannersRepository? _repositoryOverride;
  late final HomeBannersRepository _repository;

  @override
  String get id => 'banners';

  @override
  String get title => BannersStrings.forAppLanguage.title;

  @override
  String get initialRoute => stripRoute;

  @override
  void init(FeatureContext context) {
    final api = context.apiClient;
    _repository =
        _repositoryOverride ??
        (api == null
            ? const EmptyHomeBannersRepository()
            : HttpHomeBannersRepository(apiClient: api));
    // The homes that read this slot show the strip; the ones that do not are
    // untouched.
    // The one slot every template's home reads, then the three named ones a
    // host may already be reading.
    FeatureSlots.register(FeatureSlots.homeTop, (ctx) => _strip(ctx));
    FeatureSlots.register(FeatureSlots.storeHomeTop, (ctx) => _strip(ctx));
    FeatureSlots.register(FeatureSlots.menuHomeTop, (ctx) => _strip(ctx));
    FeatureSlots.register(FeatureSlots.bookingHomeTop, (ctx) => _strip(ctx));
  }

  Widget _strip(BuildContext context) =>
      HomeBannerCarousel(repository: _repository, config: config);

  @override
  Map<String, WidgetBuilder> get routes => {
    stripRoute: (context) => Scaffold(
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
        // Flutter's own back button names itself «Back» in English, in an app
        // that speaks Arabic.
        leading: Navigator.of(context).canPop()
            ? IconButton(
                tooltip: BannersStrings.forAppLanguage.back,
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).maybePop(),
              )
            : null,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _strip(context),
        ),
      ),
    ),
  };
}
