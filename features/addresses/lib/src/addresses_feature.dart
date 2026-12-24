import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'addresses_config.dart';
import 'domain/repositories/addresses_repository.dart';
import 'data/repositories/fake_addresses_repository.dart';
import 'presentation/cubit/addresses_cubit.dart';
import 'presentation/screens/addresses_screen.dart';

/// The `addresses` feature module: saved addresses (design
/// restaurant/ro1), ready to drop into any host app.
///
/// Inject [SpringBootAddressesRepository] to run against the platform
/// backend; the default [FakeAddressesRepository] keeps the feature fully
/// usable offline.
///
/// Mount-time behavior is set through [AddressesConfig] (rule 9), never
/// by editing feature code.
final class AddressesFeature extends FeatureModule {
  AddressesFeature({
    AddressesRepository? repository,
    this.config = const AddressesConfig(),
    this.tint = MidnightTint.amberBase,
    this.screenTitle,
  }) : _repositoryOverride = repository;

  static const String addressesRoute = '/addresses';

  /// The mounted configuration; defaults match module.yaml.
  final AddressesConfig config;

  /// Template tint: amber (restaurant ro1) or violet (store s8).
  final MidnightTint tint;

  /// Screen title: العناوين المحفوظة (ro1) or عناوين الشحن (s8).
  ///
  /// Null reads the app's own language. A host that names its own title here
  /// keeps whatever words it passes, in whatever language it writes them.
  final String? screenTitle;

  final AddressesRepository? _repositoryOverride;
  late final AddressesRepository _repository;
  late final AddressesCubit _cubit;

  /// The live cubit, available after [init].
  AddressesCubit get cubit => _cubit;

  @override
  String get id => 'addresses';

  @override
  String get title => 'Addresses';

  @override
  String get initialRoute => addressesRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakeAddressesRepository();
    _cubit = AddressesCubit(
      repository: _repository,
      eventBus: context.eventBus,
      config: config,
    );
  }

  /// Entry point for hosts: remembers the signed-in user and loads their
  /// addresses.
  void loadFor(String userId) => _cubit.loadFor(userId);

  @override
  Map<String, WidgetBuilder> get routes => {
    addressesRoute: (context) => BlocProvider.value(
      value: _cubit,
      child: AddressesScreen(config: config, tint: tint, title: screenTitle),
    ),
  };
}
