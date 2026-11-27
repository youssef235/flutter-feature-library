import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'store_support_config.dart';
import 'domain/repositories/store_support_repository.dart';
import 'data/repositories/fake_store_support_repository.dart';
import 'presentation/cubit/store_support_cubit.dart';
import 'presentation/screens/store_support_screen.dart';

/// The `store_support` feature module: the store template's support
/// chat with ريهام (design store/so3), ready to drop into any host app.
///
/// Inject [SpringBootStoreSupportRepository] to run against the
/// platform backend; the default [FakeStoreSupportRepository] keeps the
/// feature fully usable offline. A sent message leaves as
/// StoreSupportMessageSent on the bus — never by import (rule 11).
///
/// Mount-time behavior is set through [StoreSupportConfig] (rule 9),
/// never by editing feature code.
final class StoreSupportFeature extends FeatureModule {
  StoreSupportFeature({
    StoreSupportRepository? repository,
    this.config = const StoreSupportConfig(),
    this.userId = 'guest-user',
  }) : _repositoryOverride = repository;

  static const String homeRoute = '/store-support';

  /// The mounted configuration; defaults match module.yaml.
  final StoreSupportConfig config;

  /// The account whose conversation loads; hosts pass the signed-in
  /// user's id.
  /// The signed-in user; updated by [loadFor] so routes built later use it.
  String userId;

  final StoreSupportRepository? _repositoryOverride;
  late final StoreSupportRepository _repository;
  late final StoreSupportCubit _cubit;

  /// The live cubit, available after [init].
  StoreSupportCubit get cubit => _cubit;

  @override
  String get id => 'store_support';

  @override
  String get title => 'Store Support';

  @override
  String get initialRoute => homeRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakeStoreSupportRepository();
    _cubit = StoreSupportCubit(
      repository: _repository,
      eventBus: context.eventBus,
    );
  }

  /// Entry point for hosts: remembers the signed-in user and loads
  /// their conversation.
  void loadFor(String userId) {
    this.userId = userId;
    _cubit.loadFor(userId);
  }

  @override
  Map<String, WidgetBuilder> get routes => {
    homeRoute: (context) => BlocProvider.value(
      value: _cubit,
      child: StoreSupportScreen(config: config),
    ),
  };
}
