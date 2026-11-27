import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'presentation/theme_mode_screen.dart';
import 'theme_mode_config.dart';
import 'theme_mode_events.dart';

/// The `theme_mode` feature: choose light, dark or system appearance.
final class ThemeModeFeature extends FeatureModule {
  ThemeModeFeature({this.config = const ThemeModeConfig()});

  static const String route = '/theme-mode';
  static const String _key = 'theme_mode.choice';

  final ThemeModeConfig config;
  late final EventBus _bus;
  late final KeyValueStore _store;
  late final ValueNotifier<AppearanceMode> _mode;

  /// Current choice, available after [init].
  ValueListenable<AppearanceMode> get mode => _mode;

  @override
  String get id => 'theme_mode';

  @override
  String get title => 'Appearance';

  @override
  String get initialRoute => route;

  @override
  void init(FeatureContext context) {
    _bus = context.eventBus;
    _store = context.storage;
    var initial = config.defaultMode;
    if (config.persistChoice) {
      final saved = _store.read(_key);
      if (saved != null) {
        try {
          initial = AppearanceMode.parse(saved);
        } on ArgumentError {
          initial = config.defaultMode;
        }
      }
    }
    _mode = ValueNotifier(initial);
  }

  /// Host calls this after wiring listeners so the saved choice is applied.
  void announce() => _bus.emit(ThemeModeChanged(_mode.value));

  Future<void> select(AppearanceMode next) async {
    _mode.value = next;
    if (config.persistChoice) await _store.write(_key, next.name);
    _bus.emit(ThemeModeChanged(next));
  }

  @override
  Map<String, WidgetBuilder> get routes => {
    route: (_) => ThemeModeScreen(mode: _mode, onSelect: select),
  };
}
