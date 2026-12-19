import 'dart:convert';

import 'package:flutter/services.dart';

import 'feature_settings_values.dart';

/// One choice an owner can pick for a setting, with the words to show it.
class FeatureSettingOption {
  const FeatureSettingOption({
    required this.value,
    required this.ar,
    required this.en,
  });

  /// The value the manifest declares and the feature's config parses.
  final String value;
  final String ar;
  final String en;

  String label(String languageCode) => languageCode == 'en' ? en : ar;
}

/// One setting a feature declares in its manifest: the options, the default,
/// and whether the owner may change it.
class FeatureSetting {
  const FeatureSetting({
    required this.key,
    required this.ar,
    required this.en,
    required this.defaultValue,
    required this.customerEditable,
    required this.options,
  });

  final String key;
  final String ar;
  final String en;

  /// What the feature does when the owner chooses nothing.
  final String defaultValue;

  /// False for a setting the platform locks: the dashboard shows it read-only
  /// instead of offering a choice that no build would read.
  final bool customerEditable;

  final List<FeatureSettingOption> options;

  String label(String languageCode) => languageCode == 'en' ? en : ar;

  /// The option [value] names, or null when it is not one of the declared
  /// options (an older app, a hand-edited URL).
  FeatureSettingOption? option(String value) {
    for (final o in options) {
      if (o.value == value) return o;
    }
    return null;
  }
}

/// One installed feature and every setting it declares.
class FeatureSettingsGroup {
  const FeatureSettingsGroup({
    required this.id,
    required this.ar,
    required this.en,
    required this.settings,
  });

  final String id;
  final String ar;
  final String en;
  final List<FeatureSetting> settings;

  String label(String languageCode) => languageCode == 'en' ? en : ar;

  FeatureSetting? setting(String key) {
    for (final s in settings) {
      if (s.key == key) return s;
    }
    return null;
  }
}

/// Every feature's settings, as `assets/features/settings.json` carries them
/// (written by `tools/gen_feature_settings.py` from the manifests and
/// `docs/feature-settings-labels.json`).
///
/// The manifest is still the contract; this is the copy the dashboard draws.
/// A feature the app does not have is filtered out by the page, so the screen
/// can only ever offer settings for features that are really installed.
final class FeatureSettingsCatalog {
  const FeatureSettingsCatalog(this.groups);

  static const FeatureSettingsCatalog empty = FeatureSettingsCatalog([]);

  /// The groups, in the order the file lists them (feature id).
  final List<FeatureSettingsGroup> groups;

  /// Test hook: replaces the asset read.
  static Future<FeatureSettingsCatalog> Function()? loader;

  static const asset = 'assets/features/settings.json';

  static Future<FeatureSettingsCatalog> load() async {
    final hook = loader;
    if (hook != null) return hook();
    return parse(await rootBundle.loadString(asset));
  }

  /// The groups of the features in [installed], in [installed]'s own order: an
  /// app lists its features in the order the owner picked them, and the screen
  /// follows that order rather than the file's.
  List<FeatureSettingsGroup> forFeatures(Iterable<String> installed) {
    final byId = {for (final g in groups) g.id: g};
    final out = <FeatureSettingsGroup>[];
    for (final id in installed) {
      final group = byId[id];
      if (group != null && group.settings.isNotEmpty) out.add(group);
    }
    return out;
  }

  /// [values] with every choice this catalog no longer offers removed: a
  /// feature that is not in the app, a setting the feature no longer declares,
  /// or a value its options no longer list.
  ///
  /// This is the one gate every stored choice passes before a feature reads it.
  /// A setting's typed config (`fromMap`) stays strict, so a bad manifest still
  /// fails the build; at runtime a choice left over from an older manifest
  /// falls back to the default the manifest declares instead of throwing in a
  /// customer's app. A crafted preview URL lands here too and loses the value
  /// it made up.
  FeatureValues sanitize(FeatureValues values) {
    final out = <String, Map<String, String>>{};
    for (final entry in values.all.entries) {
      final group = byId(entry.key);
      if (group == null) continue;
      final kept = <String, String>{};
      for (final e in entry.value.entries) {
        final setting = group.setting(e.key);
        if (setting == null) continue;
        if (setting.option(e.value) == null) continue;
        kept[e.key] = e.value;
      }
      if (kept.isNotEmpty) out[entry.key] = kept;
    }
    return FeatureValues(out);
  }

  FeatureSettingsGroup? byId(String id) {
    for (final g in groups) {
      if (g.id == id) return g;
    }
    return null;
  }

  /// Reads the asset's text. A malformed document is an empty catalog, never a
  /// crash: the settings screen then says so instead of taking the dashboard
  /// down with it.
  static FeatureSettingsCatalog parse(String raw) {
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (_) {
      return empty;
    }
    if (decoded is! Map) return empty;
    final features = decoded['features'];
    if (features is! Map) return empty;
    final groups = <FeatureSettingsGroup>[];
    for (final entry in features.entries) {
      final id = entry.key;
      final body = entry.value;
      if (id is! String || body is! Map) continue;
      final name = body['name'];
      final settings = body['settings'];
      if (name is! Map || settings is! Map) continue;
      final parsed = <FeatureSetting>[];
      for (final s in settings.entries) {
        final key = s.key;
        final spec = s.value;
        if (key is! String || spec is! Map) continue;
        final label = spec['label'];
        final options = spec['options'];
        final defaultValue = spec['default'];
        if (label is! Map || options is! List || defaultValue is! String) {
          continue;
        }
        final values = <FeatureSettingOption>[];
        for (final o in options) {
          if (o is! Map) continue;
          final value = o['value'];
          if (value is! String) continue;
          values.add(
            FeatureSettingOption(
              value: value,
              ar: _text(o['ar']),
              en: _text(o['en']),
            ),
          );
        }
        if (values.isEmpty) continue;
        parsed.add(
          FeatureSetting(
            key: key,
            ar: _text(label['ar']),
            en: _text(label['en']),
            defaultValue: defaultValue,
            customerEditable: spec['customerEditable'] != false,
            options: values,
          ),
        );
      }
      if (parsed.isEmpty) continue;
      groups.add(
        FeatureSettingsGroup(
          id: id,
          ar: _text(name['ar']),
          en: _text(name['en']),
          settings: parsed,
        ),
      );
    }
    groups.sort((a, b) => a.id.compareTo(b.id));
    return FeatureSettingsCatalog(groups);
  }

  static String _text(Object? v) => v is String ? v.trim() : '';
}
