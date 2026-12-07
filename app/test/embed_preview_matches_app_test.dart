import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/build_config.dart';
import 'package:banna_app/shell/embed_route.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

/// The preview shows the app the owner built, not the template: its own
/// features, its own name, and the colours saved on it.
void main() {
  test('the preview carries the app\'s colours, name and features', () async {
    final store = AppsStore.memory(api: MemoryAppsApi());
    store.bindUser('u1');
    await Future<void>.delayed(const Duration(milliseconds: 30));
    final app = await store.create(
      name: 'متجر ورد',
      template: AppTemplate.store,
      components: AppTemplate.store.components,
    );
    await store.setTheme(
      app.id,
      themeMode: 'light',
      primaryColor: '#0D9488',
      secondaryColor: '#115E59',
      cardColor: '#FFF1E6',
      backgroundColor: '#FAF7F2',
    );
    final saved = store.byId(app.id)!;

    // What the page framing the preview hands it.
    final look = EmbedRoute.lookOf(saved.settings, name: saved.name);
    expect(look['m'], 'light');
    expect(look['p'], '0D9488');
    expect(look['s'], '115E59');
    expect(look['c'], 'FFF1E6');
    expect(look['b'], 'FAF7F2');
    expect(look['n'], 'متجر ورد');

    // The URL the platform builds for the iframe, read back by the preview.
    final url = EmbedRoute.urlForLook(
      'store',
      features: saved.components,
      look: look,
      appId: saved.id,
    );
    final embed = EmbedRoute.parse(Uri.parse('https://app.test$url'));
    expect(embed, isNotNull);
    expect(embed!.ownerAppId, saved.id);
    expect(embed.features!.toSet(), saved.components.toSet());
    expect(embed.look['p'], '0D9488');

    // The tokens the preview paints with are the app's, not the template's.
    addTearDown(MidnightThemeConfig.reset);
    BuildConfig.applyEmbedLook(embed.look);
    expect(Midnight.accent, const Color(0xFF0D9488));
    expect(Midnight.glass, const Color(0xFFFFF1E6));
    expect(Midnight.bg, const Color(0xFFFAF7F2));
    expect(MidnightThemeConfig.light, isTrue);

    store.dispose();
  });
}
