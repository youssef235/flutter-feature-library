// Composes a generated app's feature set (D8, FE-5).
//
// Reads docs/feature-dependencies.json (requires, auto_add) and the data-only
// factory table docs/feature-factories.json, then writes:
//   * the feature package block of app/pubspec.yaml between the markers
//     `# BEGIN FEATURES` and `# END FEATURES`;
//   * app/lib/generated/registry.g.dart (one factory per composed feature).
//
// Usage (from the repo root):
//   dart run tools/compose.dart --features store_catalog,store_cart,...
//        [--pubspec app/pubspec.yaml] [--registry app/lib/generated/registry.g.dart]
//        [--connectors app/lib/connectors/connectors.g.dart]
//        [--template restaurant]  fail when the features do not fit the template
//        [--target web]  output being built (android, ios, web, desktop); a
//                        feature that does not support it fails
//                        (TARGET_UNSUPPORTED). Without it no output check runs.
//        [--print]      print the resolved ids and write nothing
//        [--allow-mixed]  keep going when the features come from more than one
//                        template's group. Off by default: a template's app
//                        never grows another template's screens on its own.
//
// Core features that every generated app needs (auth) are always
// added. The profile is optional: it is composed only when selected. The logic is plain functions so tests can call them directly.
import 'dart:convert';
import 'dart:io';

import '../core/lib/src/resolver/resolver.dart';

const beginMarker = '# BEGIN FEATURES';
const endMarker = '# END FEATURES';

/// Features every composed app gets, whatever was selected.
const alwaysComposed = <String>['auth'];

class ComposeException implements Exception {
  ComposeException(this.message);
  final String message;
  @override
  String toString() => 'compose: $message';
}

/// Splits the comma separated `features` input: spaces around each id are
/// trimmed and empty entries are dropped. Nothing else is changed, so a typo
/// still reaches [resolveFeatures] and fails there.
List<String> parseFeatureList(String raw) => [
  for (final e in raw.split(','))
    if (e.trim().isNotEmpty) e.trim(),
];

/// The composed ids: [selected] plus [alwaysComposed] plus every `requires`
/// (auto_add), ordered so a feature comes after what it requires. Throws for
/// an id that has no factory.
List<String> resolveFeatures(
  Iterable<String> selected,
  Map<String, dynamic> dependencies,
  Map<String, dynamic> factories, {
  String target = '',
  Map<String, dynamic>? platformTargets,
}) {
  final deps = dependencies['features'] as Map<String, dynamic>;
  final known = factories['features'] as Map<String, dynamic>;
  final wanted = <String>{
    ...alwaysComposed,
    ...selected.where((e) => e.isNotEmpty),
  };
  // The set comes from the shared Resolver (the same package the wizard
  // calls). Every `requires` of the dependency data is a mandatory,
  // auto-added feature requirement.
  final resolver = Resolver([
    for (final e in deps.entries)
      {
        'id': e.key,
        if (platformTargets != null && platformTargets[e.key] != null)
          'targets': platformTargets[e.key],
        'requires': [
          for (final r in (e.value as Map<String, dynamic>)['requires'] as List)
            {
              'id': (r as Map<String, dynamic>)['id'],
              'kind': 'feature',
              'autoAdd': true,
            },
        ],
      },
  ]);
  final result = resolver.resolve({
    'schema_version': resolverSchemaVersion,
    'features': [
      for (final id in (wanted.toList()..sort())) {'id': id, 'settings': {}},
    ],
    'capabilityChoices': <String, String>{},
    'targets': <String>[if (target.isNotEmpty) target],
    'template': null,
  });
  if (!result.ok) {
    final e = result.errors.first;
    throw ComposeException(switch (e.code) {
      'TARGET_UNSUPPORTED' =>
        'feature "${e.feature}" does not support the "${e.ref}" output',
      'UNKNOWN_FEATURE' => 'unknown feature "${e.feature}"',
      'CYCLE' => 'dependency cycle at "${e.feature}"',
      _ => e.toString(),
    });
  }
  final inSet = {for (final f in result.features) f.id};
  for (final id in inSet) {
    if (!known.containsKey(id)) {
      throw ComposeException(
        'feature "$id" has no entry in feature-factories.json',
      );
    }
  }
  // Order: a feature comes after what it requires (ties by id), as before.
  final ordered = <String>[];
  void visit(String id) {
    if (ordered.contains(id)) return;
    for (final r in (deps[id] as Map<String, dynamic>)['requires'] as List) {
      visit((r as Map<String, dynamic>)['id'] as String);
    }
    ordered.add(id);
  }

  for (final id in (wanted.toList()..sort())) {
    visit(id);
  }
  return ordered;
}

/// The parts of [connector] whose packages are all in [ids], in table order,
/// or null when the connector is not split into parts.
List<Map<String, dynamic>>? selectedParts(
  Map<String, dynamic> connector,
  List<String> ids,
) {
  final parts = connector['parts'] as List<dynamic>?;
  if (parts == null) return null;
  return [
    for (final p in parts.cast<Map<String, dynamic>>())
      if ((p['requires'] as List<dynamic>).every(ids.contains)) p,
  ];
}

/// The connectors mounted for [ids] (all their `requires` composed).
List<String> connectorsFor(List<String> ids, Map<String, dynamic> factories) {
  final connectors = factories['connectors'] as Map<String, dynamic>;
  return [
    for (final e in connectors.entries)
      if (((e.value as Map<String, dynamic>)['requires'] as List<dynamic>)
          .every(ids.contains))
        e.key,
  ];
}

/// Feature ids whose packages must resolve: the composed [ids] plus every
/// package a mounted connector imports (feature order of the table).
List<String> packageIds(List<String> ids, Map<String, dynamic> factories) {
  final known = (factories['features'] as Map<String, dynamic>).keys;
  final connectors = factories['connectors'] as Map<String, dynamic>;
  final need = <String>{...ids};
  for (final c in connectorsFor(ids, factories)) {
    final conn = connectors[c] as Map<String, dynamic>;
    final parts = selectedParts(conn, ids);
    if (parts != null) {
      // A connector split into parts brings only the packages of the parts
      // whose packages are composed: nothing outside [ids].
      for (final p in parts) {
        need.addAll((p['requires'] as List<dynamic>).cast<String>());
      }
      continue;
    }
    need.addAll((conn['packages'] as List<dynamic>).cast<String>());
    // Packages a connector wires only when that feature is composed.
    need.addAll(
      ((conn['packages_if_composed'] as List<dynamic>?) ?? const [])
          .cast<String>()
          .where(ids.contains),
    );
  }
  return [
    for (final id in known)
      if (need.contains(id)) id,
  ];
}

/// The pubspec dependency lines for [ids] and the packages its connectors
/// import.
String renderPubspecBlock(List<String> ids, Map<String, dynamic> factories) {
  final known = factories['features'] as Map<String, dynamic>;
  final b = StringBuffer();
  for (final id in packageIds(ids, factories)) {
    final f = known[id] as Map<String, dynamic>;
    b.writeln('  ${f['package']}:');
    b.writeln('    path: ${f['path']}');
  }
  return b.toString();
}

/// [pubspec] with the text between the markers replaced by [block].
String applyPubspec(String pubspec, String block) {
  final lines = pubspec.split('\n');
  final b = lines.indexWhere((l) => l.trim() == beginMarker);
  final e = lines.indexWhere((l) => l.trim() == endMarker);
  if (b < 0 || e < 0 || e < b) {
    throw ComposeException(
      'pubspec is missing the $beginMarker / $endMarker markers',
    );
  }
  // A package the pubspec already declares outside the markers (a feature the
  // host imports by hand, like booking_payment) must not be written again: two
  // YAML keys with the same name make the whole pubspec unparseable, and every
  // composed build that included that feature died at `flutter pub get`.
  final outside = [
    ...lines.sublist(0, b),
    ...lines.sublist(e),
  ].join('\n');
  final kept = <String>[];
  final blockLines = block.trimRight().split('\n');
  for (var i = 0; i < blockLines.length; i++) {
    final key = RegExp(r'^  ([A-Za-z0-9_]+):\s*$').firstMatch(blockLines[i]);
    if (key != null && outside.contains('  ${key.group(1)}:')) {
      i++; // skip this entry's `path:` line too
      continue;
    }
    kept.add(blockLines[i]);
  }
  return [
    ...lines.sublist(0, b + 1),
    ...kept,
    ...lines.sublist(e),
  ].join('\n');
}

String _cap(String s) => s[0].toUpperCase() + s.substring(1);

String _camel(String id) {
  final parts = id.split('_');
  return parts.first + parts.skip(1).map(_cap).join();
}

/// The Dart source of registry.g.dart for [ids].
String renderRegistry(List<String> ids, Map<String, dynamic> factories) {
  final known = factories['features'] as Map<String, dynamic>;
  final selected = ids.toSet();
  final b = StringBuffer()
    ..writeln('// GENERATED by tools/compose.dart. Do not edit.')
    ..writeln('// ignore_for_file: unused_local_variable, unused_import')
    ..writeln("import 'package:app_core/app_core.dart';")
    ..writeln("import 'package:flutter/widgets.dart';");
  for (final id in ids) {
    final pkg = (known[id] as Map<String, dynamic>)['package'];
    b.writeln("import 'package:$pkg/$pkg.dart';");
  }
  b
    ..writeln()
    ..writeln("import '../host/generated_config.dart';")
    ..writeln("import '../host/registry_env.dart';")
    ..writeln()
    ..writeln('/// The feature ids this registry builds, in order.')
    ..writeln('const composedFeatureIds = <String>[')
    ..writeAll(ids.map((e) => "  '$e',\n"))
    ..writeln('];')
    ..writeln()
    ..writeln('/// Builds and initialises every composed feature.')
    ..writeln('List<FeatureModule> buildRegistry(RegistryEnv env) {')
    ..writeln('  final api = env.apiClient;')
    ..writeln('  return <FeatureModule>[');
  String arg(String name, dynamic v, String featureId) {
    if (v is String) return '$name: env.$v';
    final m = v as Map<String, dynamic>;
    // A typed config built from the app's own settings (the dashboard's
    // feature settings screen). The feature's `fromMap` parses and validates
    // them, so a value the feature does not know stops the build instead of
    // being ignored. `defaults` are the values the host would otherwise pass
    // by hand; `defaults_dart` is the same as Dart code when a default is only
    // known at run time (theme_mode's build default). `without` drops the
    // defaults when another feature is composed.
    // A config that keeps what the host already built and takes the owner's
    // settings on top (`withSettings`). Used where the host's config carries
    // something no setting does: auth's own app name.
    if (m.containsKey('settings_with')) {
      final base = m['base'] as String;
      return "config: $base.withSettings(GeneratedConfig.settingsFor('$featureId'))";
    }
    if (m.containsKey('settings_config')) {
      final cls = m['settings_config'] as String;
      final without = m['without'] as String?;
      final literal = m['defaults'] as Map<String, dynamic>?;
      final code = m['defaults_dart'] as String?;
      final useDefaults = without == null || !selected.contains(without);
      String defaults = '';
      if (useDefaults && literal != null && literal.isNotEmpty) {
        defaults =
            ", const {${literal.entries.map((e) => "'${e.key}': '${e.value}'").join(', ')}}";
      } else if (useDefaults && code != null && code.isNotEmpty) {
        defaults = ', $code';
      }
      return "config: $cls.fromMap(GeneratedConfig.settingsFor('$featureId'$defaults))";
    }
    // A fixed expression the host passes only when another feature is absent:
    // settings hides its notifications switch in an app composed without the
    // notifications feature.
    if (m.containsKey('expression')) {
      final without = m['without'] as String?;
      if (without != null && selected.contains(without)) return '';
      return '$name: ${m['expression']}';
    }
    // An env field typed Object? in RegistryEnv, cast where the feature
    // that owns the type is composed.
    if (m.containsKey('cast')) return '$name: env.${m['env']} as ${m['cast']}';
    final only = m['only_if'] as String?;
    if (only != null && !selected.contains(only)) return '';
    return "$name: '${m['literal']}'";
  }

  for (final id in ids) {
    final f = known[id] as Map<String, dynamic>;
    final args = <String>[];
    (f['args'] as Map<String, dynamic>).forEach((k, v) {
      final a = arg(k, v, id);
      if (a.isNotEmpty) args.add(a);
    });
    final repo = f['repository'] as String?;
    if (repo != null) {
      final rargs = <String>['apiClient: api'];
      (f['repository_args'] as Map<String, dynamic>).forEach((k, v) {
        final a = arg(k, v, id);
        if (a.isNotEmpty) rargs.add(a);
      });
      args.add('repository: api == null ? null : $repo(${rargs.join(', ')})');
    }
    b.writeln('    ${f['class']}(${args.join(', ')})..init(env.context),');
  }
  b
    ..writeln('  ];')
    ..writeln('}');
  return b.toString();
}

/// The reason [ids] do not fit [template], or null when they do. A template
/// owns the feature groups of its preset's components; core and shared
/// features fit every template. Mixing the groups of two templates, or using
/// another template's group, is a mismatch (never a silent wrong-kind app).
///
/// A template listed in `open_templates` is the exception: the empty app owns
/// no group, so it takes the features of any group. Its preset list is only
/// what the wizard starts from, never a limit on what it may hold.
String? templateMismatch(
  List<String> ids,
  String template,
  Map<String, dynamic> dependencies,
) {
  final presets = dependencies['template_presets'] as Map<String, dynamic>;
  final feats = dependencies['features'] as Map<String, dynamic>;
  if (!presets.containsKey(template)) {
    return 'unknown template "$template" (known: ${(presets.keys.toList()..sort()).join(', ')})';
  }
  final open = (dependencies['open_templates'] as List<dynamic>? ?? const [])
      .cast<String>();
  if (open.contains(template)) return null;
  String groupOf(String id) =>
      (feats[id] as Map<String, dynamic>)['group'] as String;
  final own = {
    for (final id in (presets[template] as List<dynamic>).cast<String>())
      groupOf(id),
  }..remove('shared');
  final bad = [
    for (final id in ids)
      if (groupOf(id) != 'shared' && !own.contains(groupOf(id))) id,
  ];
  if (bad.isEmpty) return null;
  return 'features ${bad.join(', ')} do not belong to template "$template" '
      '(its groups: ${own.join(', ')}). A build uses the features of its own '
      'template only.';
}

/// The Dart source of connectors.g.dart for [ids]: the data connectors whose
/// `requires` are all composed (the host-built ones are left out). Same text
/// as tools/gen_connectors.py gives for a set that mounts every connector, so
/// a build never imports the packages of a connector it does not mount.
String renderConnectors(List<String> ids, Map<String, dynamic> factories) {
  final table = factories['connectors'] as Map<String, dynamic>;
  final rows = <Map<String, dynamic>>[
    for (final name in (table.keys.toList()..sort()))
      if ((table[name] as Map<String, dynamic>)['host'] != true &&
          ((table[name] as Map<String, dynamic>)['requires'] as List<dynamic>)
              .every(ids.contains))
        table[name] as Map<String, dynamic>,
  ];
  // A connector split into parts is built from the parts [ids] carry. When
  // all of them are carried it is the plain connector class (the text equals
  // tools/gen_connectors.py); otherwise the composed class with only those
  // parts, so a package that is not composed is not imported.
  final partial = <Map<String, dynamic>, List<Map<String, dynamic>>>{};
  for (final c in rows) {
    final sel = selectedParts(c, ids);
    if (sel != null && sel.length < (c['parts'] as List<dynamic>).length) {
      partial[c] = sel;
    }
  }
  final files = {
    for (final c in rows)
      if (partial.containsKey(c)) ...{
        c['composed_file'] as String,
        for (final p in partial[c]!) p['file'] as String,
      } else
        c['file'] as String,
  }.toList()..sort();
  final b = StringBuffer()
    ..writeln(
      '// GENERATED by tools/gen_connectors.py from docs/feature-factories.json. Do not edit.',
    )
    ..writeln("import 'connector.dart';");
  for (final f in files) {
    b.writeln("import '$f';");
  }
  b
    ..writeln()
    ..writeln(
      '/// The connectors of the data table that the host does not build itself.',
    )
    ..writeln('List<Connector> buildDataConnectors(ConnectorEnv env) => [');
  for (final c in rows) {
    final sel = partial[c];
    b.writeln('  ${sel == null ? c['class'] : c['composed_class']}(');
    for (final a in (c['args'] as List<dynamic>).cast<String>()) {
      b.writeln('    $a: env.$a,');
    }
    if (sel != null) {
      b.writeln('    parts: [');
      for (final p in sel) {
        b.writeln('      const ${p['class']}(),');
      }
      b.writeln('    ],');
    }
    b.writeln('  ),');
  }
  b.writeln('];');
  return b.toString();
}

/// The Dart source of core_choice.g.dart: the core connector the generated
/// host mounts. [PlainCoreConnector] (auth only) with the wiring of exactly
/// the composed profile, settings and theme_mode mixed in, so the export
/// imports no code of a feature the user did not pick. With all three
/// composed it is the full [CoreConnector].
String renderCoreChoice(List<String> ids) {
  final withProfile = ids.contains('profile');
  final withSettings = ids.contains('settings');
  final withTheme = ids.contains('theme_mode');
  if (withProfile && withSettings && withTheme) {
    return '// GENERATED by tools/compose.dart. Do not edit.\n'
        "import 'core_connector.dart';\n"
        '\n'
        '/// The core connector this app mounts.\n'
        'typedef AppCoreConnector = CoreConnector;\n'
        '\n'
        '/// True when the profile feature is composed into this app.\n'
        'const bool coreHasProfile = true;\n';
  }
  final mixins = <String>[
    if (withProfile) 'ProfileWiring',
    if (withSettings) 'SettingsWiring',
    if (withTheme) 'ThemeModeWiring',
  ];
  final b = StringBuffer()
    ..writeln('// GENERATED by tools/compose.dart. Do not edit.')
    ..writeln("import 'core_connector_base.dart';");
  if (withProfile) b.writeln("import 'profile_wiring.dart';");
  if (withSettings) b.writeln("import 'settings_wiring.dart';");
  if (withTheme) b.writeln("import 'theme_mode_wiring.dart';");
  b
    ..writeln()
    ..writeln('/// The core connector this app mounts: the wiring of the')
    ..writeln('/// composed features only.')
    ..writeln(
      'final class AppCoreConnector extends PlainCoreConnector'
      '${mixins.isEmpty ? '' : ' with ${mixins.join(', ')}'} {',
    )
    ..writeln('  AppCoreConnector({')
    ..writeln('    required super.eventBus,')
    ..writeln('    required super.features,')
    ..writeln('    required super.apiClient,')
    ..writeln('    required super.navigator,')
    ..writeln('    required super.onSessionStarted,')
    ..writeln('    required super.onSessionEnding,')
    ..writeln('    required super.onSessionEnded,')
    ..writeln('    required super.onSettingsApplied,')
    ..writeln('    required super.onLightChanged,')
    ..writeln('    super.embedded,')
    ..writeln('  });')
    ..writeln('}')
    ..writeln()
    ..writeln('/// True when the profile feature is composed into this app.')
    ..writeln('const bool coreHasProfile = $withProfile;');
  return b.toString();
}

/// The Dart source of host/feature_hooks.g.dart: what the generated host
/// does with settings, notifications and theme_mode, written only for the
/// ones composed. The host imports no feature package of its own; without
/// them every hook is a no-op.
String renderHostHooks(List<String> ids) {
  final theme = ids.contains('theme_mode');
  final settings = ids.contains('settings');
  final notes = ids.contains('notifications');
  final profile = ids.contains('profile');
  // The restaurant menu's cart entry points need both features: the catalog
  // draws the slots, the cart draws what goes in them.
  final menuCart = ids.contains('cart') && ids.contains('catalog');
  // The pharmacy's way into the prescription: the order card draws the button
  // and the host owns the navigator, so the hook is generated here. Without it
  // a generated pharmacy app lists its orders and offers no way to send the
  // prescription, which is the template's whole point.
  final rx = ids.contains('prescription');
  final storeRx = ids.contains('store_orders') && rx;
  final b = StringBuffer()
    ..writeln('// GENERATED by tools/compose.dart. Do not edit.')
    ..writeln('// ignore_for_file: unused_import')
    ..writeln("import 'package:app_core/app_core.dart';")
    ..writeln("import 'package:flutter/widgets.dart';");
  if (theme) b.writeln("import 'package:feature_theme_mode/feature_theme_mode.dart';");
  if (settings) b.writeln("import 'package:feature_settings/feature_settings.dart';");
  if (notes) b.writeln("import 'package:feature_notifications/feature_notifications.dart';");
  if (profile) b.writeln("import 'package:feature_profile/feature_profile.dart';");
  if (menuCart) {
    b.writeln("import 'package:feature_cart/feature_cart.dart';");
    b.writeln("import 'package:feature_catalog/feature_catalog.dart';");
  }
  if (rx) {
    b.writeln("import 'package:feature_prescription/feature_prescription.dart';");
    b.writeln("import '../../prescription_picker.dart';");
  }
  if (storeRx) {
    b.writeln("import 'package:feature_store_orders/feature_store_orders.dart';");
  }
  b
    ..writeln()
    ..writeln('/// The registry argument of theme_mode (null when it is not composed).')
    ..writeln('Object? themeModeConfigFor({required bool dark}) =>')
    ..writeln(theme
        ? '    ThemeModeConfig(defaultMode: dark ? AppearanceMode.dark : AppearanceMode.light);'
        : '    null;')
    ..writeln()
    ..writeln('/// True when the theme_mode feature owns the light/dark choice.')
    ..writeln('bool hasThemeMode(List<FeatureModule> features) =>')
    ..writeln(theme
        ? '    features.whereType<ThemeModeFeature>().isNotEmpty;'
        : '    false;')
    ..writeln()
    ..writeln('/// Applies the saved appearance choice (theme_mode only).')
    ..writeln('void announceThemeMode(List<FeatureModule> features) {')
    ..writeln(theme
        ? '  features.whereType<ThemeModeFeature>().firstOrNull?.announce();'
        : '')
    ..writeln('}')
    ..writeln()
    ..writeln()
    ..writeln('/// The push device registrar the notifications feature provides.')
    ..writeln('/// Null when the app is composed without it, so the push service')
    ..writeln('/// reports notConfigured instead of a feature type the build lacks.')
    ..writeln('PushDeviceRegistrar? pushRegistrarFor(HttpApiClient api) =>')
    ..writeln(notes
        ? '    SpringBootNotificationsRepository(apiClient: api);'
        : '    null;')
    ..writeln('/// The account tab route the profile feature owns (null without it).')
    ..writeln('String? profileRouteId() =>')
    ..writeln(profile ? '    ProfileFeature.profileRoute;' : '    null;')
    ..writeln()
    ..writeln('/// Hands the profile screen its footer rows, when it is composed.')
    ..writeln(
      'void setProfileFooter(Widget Function(BuildContext context)? builder) {',
    )
    ..writeln(profile ? '  ProfileFeature.footerBuilder = builder;' : '')
    ..writeln('}')
    ..writeln()
    ..writeln('/// The restaurant menu cart entry points: the pinned bar over the')
    ..writeln('/// menu and the header button with its count. The catalog feature')
    ..writeln('/// owns the slots and never imports the cart, so the host supplies')
    ..writeln('/// both. A no-op unless cart and catalog are both composed, so a')
    ..writeln('/// build never ships a cart screen that nothing opens.')
    ..writeln('void wireMenuCart(')
    ..writeln('  List<FeatureModule> features, {')
    ..writeln('  required void Function(String route) open,')
    ..writeln('}) {')
    ..writeln(menuCart
        ? '  final catalog = features.whereType<CatalogFeature>().firstOrNull;'
        : '')
    ..writeln(menuCart
        ? '  final cart = features.whereType<CartFeature>().firstOrNull;'
        : '')
    ..writeln(menuCart ? '  if (catalog == null || cart == null) return;' : '')
    ..writeln(menuCart
        ? '  catalog.cartBarBuilder = (context) => MenuCartBar('
        : '')
    ..writeln(menuCart
        ? '    cubit: cart.cubit, onOpen: () => open(CartFeature.cartRoute));'
        : '')
    ..writeln(menuCart
        ? '  catalog.headerActionBuilder = (context) => MenuCartIcon('
        : '')
    ..writeln(menuCart
        ? '    cubit: cart.cubit, onOpen: () => open(CartFeature.cartRoute));'
        : '')
    ..writeln('}')
    ..writeln('/// The order card\'s «ارفع صورة الروشتة» button: the orders screen')
    ..writeln('/// draws it and the host owns the navigator, so the host wires it.')
    ..writeln('/// A no-op unless orders and prescription are both composed.')
    ..writeln('void wireStorePrescription(')
    ..writeln('  List<FeatureModule> features, {')
    ..writeln('  required NavigatorState? Function() navigator,')
    ..writeln('}) {')
    ..writeln(rx
        ? '  // The feature carries no picker plugin: the app hands it the phone\'s.'
        : '')
    ..writeln(rx ? '  PrescriptionFeature.pickerOverride = pickPrescriptionPhoto;' : '')
    ..writeln(storeRx
        ? '  final orders = features.whereType<StoreOrdersFeature>().firstOrNull;'
        : '')
    ..writeln(storeRx ? '  if (orders == null) return;' : '')
    ..writeln(storeRx
        ? '  orders.onPrescriptionTap = (order) => navigator()?.pushNamed('
        : '')
    ..writeln(storeRx ? '    PrescriptionUploadScreen.route,' : '')
    ..writeln(storeRx ? '    arguments: PrescriptionUploadArgs(' : '')
    ..writeln(storeRx ? '      userId: orders.userId,' : '')
    ..writeln(storeRx ? '      number: order.number,' : '')
    ..writeln(storeRx ? '      alreadySent: order.hasPrescription,' : '')
    ..writeln(storeRx ? '    ),' : '')
    ..writeln(storeRx ? '  );' : '')
    ..writeln('}')
    ..writeln('/// Loads the per-user data of settings and notifications.')
    ..writeln('void loadSessionFeatures(List<FeatureModule> features, String uid) {')
    ..writeln(settings
        ? '  features.whereType<SettingsFeature>().firstOrNull?.loadFor(uid);'
        : '')
    ..writeln(notes
        ? '  features.whereType<NotificationsFeature>().firstOrNull?.loadFor(uid);'
        : '')
    ..writeln('}');
  return b.toString();
}

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

/// Feature ids the platform hides from every build. Kept in step with
/// app/lib/platform_flags.dart (darkModeEnabled = false hides theme_mode,
/// adminFeatureEnabled = false hides admin: the dashboard is the only admin
/// surface, so a generated app never carries the in-app admin feature).
const Set<String> hiddenFeatures = {'theme_mode', 'admin'};

void main(List<String> argv) {
  String? opt(String name, [String? fallback]) {
    final i = argv.indexOf('--$name');
    return i >= 0 && i + 1 < argv.length ? argv[i + 1] : fallback;
  }

  try {
    final features = parseFeatureList(opt('features') ?? '');
    if (features.isEmpty) {
      throw ComposeException(
        'features is empty: a composed build needs at least one feature id '
        '(an app of only auth and profile is not a store)',
      );
    }
    final deps = _json('docs/feature-dependencies.json');
    final factories = _json('docs/feature-factories.json');
    final target = opt('target') ?? '';
    final platformTargets = target.isEmpty
        ? null
        : (_json('docs/platform-targets.json')['features']
              as Map<String, dynamic>);
    // Hidden features (app/lib/platform_flags.dart): composed nowhere, so they
    // reach neither the preview, the APK nor the exported source. They are
    // dropped before resolution, because a hidden feature may have no factory
    // entry at all (admin) and resolving it first would fail the build for an
    // app that was created before the flag went off.
    final asked = features
        .where((id) => !hiddenFeatures.contains(id))
        .toList(growable: false);
    final resolved = resolveFeatures(
      asked,
      deps,
      factories,
      target: target,
      platformTargets: platformTargets,
    );
    final ids = resolved.where((id) => !hiddenFeatures.contains(id)).toList();
    final template = opt('template');
    if (template != null) {
      final presets = deps['template_presets'] as Map<String, dynamic>;
      if (!presets.containsKey(template)) {
        // An unknown template is a typo, never a mixed build.
        throw ComposeException(
          'unknown template "$template" '
          '(known: ${(presets.keys.toList()..sort()).join(', ')})',
        );
      }
      final bad = templateMismatch(ids, template, deps);
      if (bad != null) {
        // Mixing features of two templates is opt-in, one build at a time:
        // a template's own app must never quietly grow another template's
        // screens. With --allow-mixed the mismatch is reported and the build
        // goes on; without it the build stops as it always has.
        if (!argv.contains('--allow-mixed')) throw ComposeException(bad);
        stderr.writeln('mixed build: $bad');
      }
    }
    if (argv.contains('--print')) {
      stdout.writeln(ids.join(','));
      return;
    }
    final pubspecPath = opt('pubspec', 'app/pubspec.yaml')!;
    final registryPath = opt('registry', 'app/lib/generated/registry.g.dart')!;
    File(pubspecPath).writeAsStringSync(
      applyPubspec(
        File(pubspecPath).readAsStringSync(),
        renderPubspecBlock(ids, factories),
      ),
    );
    File(registryPath)
      ..createSync(recursive: true)
      ..writeAsStringSync(renderRegistry(ids, factories));
    // connectors.g.dart: only the connectors this composition mounts. With a
    // custom --registry (tests) it is written only when --connectors is given.
    final connectorsPath = opt(
      'connectors',
      opt('registry') == null && opt('pubspec') == null
          ? 'app/lib/connectors/connectors.g.dart'
          : null,
    );
    if (connectorsPath != null) {
      File(connectorsPath)
        ..createSync(recursive: true)
        ..writeAsStringSync(renderConnectors(ids, factories));
      File(
        connectorsPath.replaceFirst('connectors.g.dart', 'core_choice.g.dart'),
      )..writeAsStringSync(renderCoreChoice(ids));
      File(
        connectorsPath.replaceFirst(
          'connectors/connectors.g.dart',
          'host/feature_hooks.g.dart',
        ),
      )
        ..createSync(recursive: true)
        ..writeAsStringSync(renderHostHooks(ids));
    }
    stdout.writeln('composed ${ids.length} features: ${ids.join(',')}');
  } on ComposeException catch (e) {
    stderr.writeln(e);
    exit(2);
  }
}
