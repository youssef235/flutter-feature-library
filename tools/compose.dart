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
//        [--print]      print the resolved ids and write nothing
//
// Core features that every generated app needs (auth, profile) are always
// added. The logic is plain functions so tests can call them directly.
import 'dart:convert';
import 'dart:io';

import '../core/lib/src/resolver/resolver.dart';

const beginMarker = '# BEGIN FEATURES';
const endMarker = '# END FEATURES';

/// Features every composed app gets, whatever was selected.
const alwaysComposed = <String>['auth', 'profile'];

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
  Map<String, dynamic> factories,
) {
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
    'targets': <String>[],
    'template': null,
  });
  if (!result.ok) {
    final e = result.errors.first;
    throw ComposeException(switch (e.code) {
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
    need.addAll(
      ((connectors[c] as Map<String, dynamic>)['packages'] as List<dynamic>)
          .cast<String>(),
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
  return [
    ...lines.sublist(0, b + 1),
    ...block.trimRight().split('\n'),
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
    ..writeln('// ignore_for_file: unused_local_variable')
    ..writeln("import 'package:app_core/app_core.dart';");
  for (final id in ids) {
    final pkg = (known[id] as Map<String, dynamic>)['package'];
    b.writeln("import 'package:$pkg/$pkg.dart';");
  }
  b
    ..writeln()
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
  String arg(String name, dynamic v) {
    if (v is String) return '$name: env.$v';
    final m = v as Map<String, dynamic>;
    final only = m['only_if'] as String?;
    if (only != null && !selected.contains(only)) return '';
    return "$name: '${m['literal']}'";
  }

  for (final id in ids) {
    final f = known[id] as Map<String, dynamic>;
    final args = <String>[];
    (f['args'] as Map<String, dynamic>).forEach((k, v) {
      final a = arg(k, v);
      if (a.isNotEmpty) args.add(a);
    });
    final repo = f['repository'] as String?;
    if (repo != null) {
      final rargs = <String>['apiClient: api'];
      (f['repository_args'] as Map<String, dynamic>).forEach((k, v) {
        final a = arg(k, v);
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

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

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
    final ids = resolveFeatures(features, deps, factories);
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
    stdout.writeln('composed ${ids.length} features: ${ids.join(',')}');
  } on ComposeException catch (e) {
    stderr.writeln(e);
    exit(2);
  }
}
