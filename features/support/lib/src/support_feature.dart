import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'support_config.dart';
import 'domain/repositories/support_repository.dart';
import 'data/repositories/fake_support_repository.dart';
import 'presentation/cubit/support_cubit.dart';
import 'presentation/screens/support_screen.dart';

/// The `support` feature module: support chat with the restaurant's
/// agent (design restaurant/ro4), ready to drop into any host app.
///
/// Inject [SpringBootSupportRepository] to run against the platform
/// backend; the default [FakeSupportRepository] keeps the feature fully
/// usable offline.
///
/// Mount-time behavior is set through [SupportConfig] (rule 9), never by
/// editing feature code.
final class SupportFeature extends FeatureModule {
  SupportFeature({
    SupportRepository? repository,
    this.config = const SupportConfig(),
    this.nameOf,
  }) : _repositoryOverride = repository;

  static const String supportRoute = '/support';

  /// The mounted configuration; defaults match module.yaml.
  final SupportConfig config;

  /// The business name the chat header shows. The host reads it from the
  /// catalog it loaded; null or empty shows «الدعم» alone.
  final String Function()? nameOf;

  final SupportRepository? _repositoryOverride;
  late final SupportRepository _repository;
  late final SupportCubit _cubit;

  /// The live cubit, available after [init].
  SupportCubit get cubit => _cubit;

  @override
  String get id => 'support';

  @override
  String get title => 'Support';

  @override
  String get initialRoute => supportRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakeSupportRepository();
    _cubit = SupportCubit(repository: _repository, eventBus: context.eventBus);
  }

  /// Entry point for hosts: remembers the signed-in user and loads their
  /// conversation.
  void loadFor(String userId) => _cubit.loadFor(userId);

  @override
  Map<String, WidgetBuilder> get routes => {
    supportRoute: (context) => BlocProvider.value(
      value: _cubit,
      child: SupportScreen(config: config, nameOf: nameOf),
    ),
  };
}
