import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'admin_config.dart';
import 'data/repositories/fake_admin_repository.dart';
import 'domain/entities/admin_collection.dart';
import 'domain/repositories/admin_repository.dart';
import 'presentation/screens/admin_collections_screen.dart';

/// The `admin` feature module: content dashboard for a generated app.
///
/// Inject a backend repository to manage live content; the default
/// [FakeAdminRepository] keeps the feature usable offline. Hosts call
/// [openApp] with the app whose content is managed.
final class AdminFeature extends FeatureModule {
  AdminFeature({
    AdminRepository? repository,
    this.config = const AdminConfig(),
    this.pickImage,
    this.appId = '',
  }) : _repositoryOverride = repository;

  static const String homeRoute = '/admin';

  final AdminConfig config;

  /// Optional file chooser; without it the form only offers URL entry.
  final AdminImagePicker? pickImage;

  /// The app whose content is managed; set with [openApp].
  String appId;

  final AdminRepository? _repositoryOverride;
  late final AdminRepository _repository;

  @override
  String get id => 'admin';

  @override
  String get title => 'Admin Dashboard';

  @override
  String get initialRoute => homeRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakeAdminRepository();
  }

  /// Entry point for hosts: choose which app's content is managed.
  void openApp(String appId) => this.appId = appId;

  @override
  Map<String, WidgetBuilder> get routes => {
    homeRoute: (context) => AdminCollectionsScreen(
      appId: appId,
      repository: _repository,
      config: config,
      pickImage: pickImage,
    ),
  };
}
