/// The settings an app's owner chose for the features that app carries, and
/// the two places those choices travel in.
///
/// A setting belongs to one feature and one key: `catalog.calories: hidden`.
/// The owner picks it in the dashboard, the platform stores it on the app
/// (`settings.featureSettings`), and the app gets it one of two ways:
///
///  * a build: `--dart-define=BANNA_FEATURE_SETTINGS=<json>` (the APK pipeline,
///    the same way the colours, the font and the currency already travel);
///  * a preview: `fs=<feature>.<key>:<value>,…` on the embed URL, so the
///    previewed app looks the way the next build will.
///
/// Pure Dart on purpose: the builder app, the preview and the generated app
/// all read the same parser, and none of them needs a widget to do it.
library;

import 'dart:convert';

/// One app's chosen values: feature id → setting key → value.
///
/// Only syntactically valid entries survive, and nothing here decides whether
/// a value is one the feature accepts: that is the feature's own typed config
/// (`fromMap`), which throws on an option it does not know. A setting that
/// arrives for a feature the build does not contain is simply never read.
final class FeatureValues {
  const FeatureValues(this._byFeature);

  /// No choices: every feature runs on the defaults its manifest declares.
  static const FeatureValues empty = FeatureValues({});

  final Map<String, Map<String, String>> _byFeature;

  bool get isEmpty => _byFeature.isEmpty;

  bool get isNotEmpty => _byFeature.isNotEmpty;

  /// Every chosen value, by feature.
  Map<String, Map<String, String>> get all => _byFeature;

  /// What the owner chose for [featureId], or an empty map.
  Map<String, String> of(String featureId) =>
      _byFeature[featureId] ?? const {};

  /// The value of one setting, or null when the owner kept the default.
  String? value(String featureId, String key) => _byFeature[featureId]?[key];

  /// [other]'s choices on top of these: the later word wins.
  FeatureValues merge(FeatureValues other) => FeatureValues({
    for (final e in _byFeature.entries) e.key: {...e.value},
    for (final e in other._byFeature.entries)
      e.key: {...?_byFeature[e.key], ...e.value},
  });

  /// The build define's JSON: `{"catalog":{"calories":"hidden"}}`. An empty
  /// or malformed document is no choices at all, never an exception at start:
  /// a build with a broken define must still open on its defaults.
  static FeatureValues fromJson(String raw) {
    if (raw.trim().isEmpty) return empty;
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (_) {
      return empty;
    }
    if (decoded is! Map) return empty;
    final out = <String, Map<String, String>>{};
    for (final entry in decoded.entries) {
      final feature = entry.key;
      final settings = entry.value;
      if (feature is! String || !_isFeatureId(feature) || settings is! Map) {
        continue;
      }
      final values = <String, String>{};
      for (final s in settings.entries) {
        final key = s.key;
        final value = s.value;
        if (key is! String || !_isFeatureId(key) || value is! String) continue;
        if (!_isValue(value)) continue;
        values[key] = value;
      }
      if (values.isNotEmpty) out[feature] = values;
    }
    return FeatureValues(out);
  }

  /// The preview URL's form: `catalog.calories:hidden,banners.auto_play:on`.
  /// Anything that is not `<feature>.<key>:<value>` is dropped, so a crafted
  /// link cannot smuggle a key of its own into a feature.
  static FeatureValues fromQuery(String raw) {
    final out = <String, Map<String, String>>{};
    for (final part in raw.split(',')) {
      final pair = part.trim();
      if (pair.isEmpty) continue;
      final colon = pair.indexOf(':');
      if (colon <= 0) continue;
      final name = pair.substring(0, colon);
      final value = pair.substring(colon + 1);
      final dot = name.indexOf('.');
      if (dot <= 0) continue;
      final feature = name.substring(0, dot);
      final key = name.substring(dot + 1);
      if (!_isFeatureId(feature) || !_isFeatureId(key)) continue;
      if (!_isValue(value)) continue;
      (out[feature] ??= {})[key] = value;
    }
    return FeatureValues(out);
  }

  /// The same choices as the app's own settings object
  /// (`settings.featureSettings`), read the way the dashboard saves it.
  static FeatureValues fromSettings(Object? saved) {
    if (saved is! Map) return empty;
    final out = <String, Map<String, String>>{};
    for (final entry in saved.entries) {
      final feature = entry.key;
      final settings = entry.value;
      if (feature is! String || !_isFeatureId(feature) || settings is! Map) {
        continue;
      }
      final values = <String, String>{};
      for (final s in settings.entries) {
        final key = s.key;
        final value = s.value;
        if (key is! String || !_isFeatureId(key) || value is! String) continue;
        if (!_isValue(value)) continue;
        values[key] = value;
      }
      if (values.isNotEmpty) out[feature] = values;
    }
    return FeatureValues(out);
  }

  /// The preview URL's form, in a stable order (feature, then key).
  String toQuery() {
    final features = _byFeature.keys.toList()..sort();
    final parts = <String>[];
    for (final feature in features) {
      final keys = _byFeature[feature]!.keys.toList()..sort();
      for (final key in keys) {
        parts.add('$feature.$key:${_byFeature[feature]![key]}');
      }
    }
    return parts.join(',');
  }

  /// The build define's JSON, in a stable order.
  String toJson() => jsonEncode({
    for (final feature in (_byFeature.keys.toList()..sort()))
      feature: {
        for (final key in (_byFeature[feature]!.keys.toList()..sort()))
          key: _byFeature[feature]![key],
      },
  });

  static final RegExp _id = RegExp(r'^[a-z][a-z0-9_]{0,39}$');
  static final RegExp _val = RegExp(r'^[A-Za-z0-9_.+-]{1,40}$');

  static bool _isFeatureId(String s) => _id.hasMatch(s);

  static bool _isValue(String s) => _val.hasMatch(s);

  @override
  bool operator ==(Object other) =>
      other is FeatureValues && other.toQuery() == toQuery();

  @override
  int get hashCode => toQuery().hashCode;

  @override
  String toString() => toQuery();
}
