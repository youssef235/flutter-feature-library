import 'package:app_core/app_core.dart';
import 'package:feature_theme_mode/feature_theme_mode.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  FeatureContext ctx(KeyValueStore s, EventBus b) =>
      FeatureContext(eventBus: b, storage: s);

  test('defaults to light, matching module.yaml', () {
    final f = ThemeModeFeature()
      ..init(ctx(InMemoryKeyValueStore(), EventBus()));
    expect(f.mode.value, AppearanceMode.light);
  });

  test('select emits a versioned event and persists', () async {
    final store = InMemoryKeyValueStore();
    final bus = EventBus();
    final f = ThemeModeFeature()..init(ctx(store, bus));
    final seen = <ThemeModeChanged>[];
    bus.on<ThemeModeChanged>().listen(seen.add);
    await f.select(AppearanceMode.dark);
    await Future<void>.delayed(Duration.zero);
    expect(seen.single.mode, AppearanceMode.dark);
    expect(seen.single.schemaVersion, 1);
    final g = ThemeModeFeature()..init(ctx(store, EventBus()));
    expect(g.mode.value, AppearanceMode.dark);
  });

  test('persist disabled ignores the saved choice', () async {
    final store = InMemoryKeyValueStore();
    final f = ThemeModeFeature(
      config: ThemeModeConfig.fromMap({'persist_choice': 'disabled'}),
    )..init(ctx(store, EventBus()));
    await f.select(AppearanceMode.dark);
    expect(store.read('theme_mode.choice'), isNull);
  });

  test('config rejects unknown modes', () {
    expect(
      () => ThemeModeConfig.fromMap({'default_mode': 'blue'}),
      throwsArgumentError,
    );
  });
}
