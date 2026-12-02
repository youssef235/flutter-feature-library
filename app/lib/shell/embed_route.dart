import '../presets/presets.dart';
import 'preview_shell.dart';

/// The preview embedded in the platform runs as a page of its own in an
/// iframe (`/#/preview-embed/tpl-<template>`), so its light theme never
/// touches the dark platform (the theme tokens are process-wide statics).
///
/// This file is pure Dart: what the embed route accepts, the URL the parent
/// builds, and the only messages the two sides exchange.
class EmbedRoute {
  const EmbedRoute._(this.appId, this.templateId, this.features);

  /// Path prefix inside the URL fragment.
  static const String prefix = '/preview-embed/';

  /// The template app id as written in the URL (`tpl-store`).
  final String appId;

  /// The template whose preview is shown, or null when the id is rejected.
  final String? templateId;

  /// The features the owner selected, from `?f=a,b` after the template id.
  /// Null when the URL carries none (or none valid): the whole template is
  /// shown. Only ids of the template's own components are kept.
  final List<String>? features;

  bool get isValid => templateId != null;

  static final RegExp _featureId = RegExp(r'^[a-z][a-z0-9_]{0,39}$');

  /// [raw] ids reduced to the ones the template [templateId] really has, in
  /// order and without repeats. Null when nothing valid is left. Used for
  /// both directions (the parent building the URL, the iframe reading it).
  static List<String>? validFeatures(String templateId, Iterable<String> raw) {
    final allowed = Presets.byId(templateId)?.components.toSet();
    if (allowed == null) return null;
    final out = <String>[];
    for (final id in raw) {
      if (_featureId.hasMatch(id) &&
          allowed.contains(id) &&
          !out.contains(id)) {
        out.add(id);
      }
    }
    return out.isEmpty ? null : out;
  }

  /// Features that follow another one: when the key feature is a component of
  /// the template and was not selected, these are hidden too.
  static const Map<String, List<String>> dependents = {
    'auth': ['profile'],
  };

  /// The route names of the features of [templateId] that are NOT in
  /// [selected]: the screens the preview must not offer. [routesByFeature]
  /// is host data (feature id -> its route names); features outside the
  /// template's own components (auth, profile, settings...) are never hidden.
  static Set<String> hiddenRoutes({
    required String templateId,
    required List<String> selected,
    required Map<String, Iterable<String>> routesByFeature,
  }) {
    final components = Presets.byId(templateId)?.components ?? const <String>[];
    final out = <String>{};
    for (final id in components) {
      if (selected.contains(id)) continue;
      out.addAll(routesByFeature[id] ?? const <String>[]);
      // A feature that only makes sense with this one goes with it: the
      // profile ("حسابي") needs the sign-in feature (auth).
      for (final dep in dependents[id] ?? const <String>[]) {
        out.addAll(routesByFeature[dep] ?? const <String>[]);
      }
    }
    return out;
  }

  /// Only `tpl-<id>` of a template that has a preview is accepted. Anything
  /// else (an owner app id, a path trick, an unknown template) is rejected.
  static String? templateIdFor(String appId) {
    final m = RegExp(r'^tpl-([a-z0-9]+)$').firstMatch(appId);
    if (m == null) return null;
    final id = m.group(1)!;
    return previewTabs.containsKey(id) ? id : null;
  }

  /// The embed route of [uri] (its fragment), or null when [uri] is not an
  /// embed URL at all.
  static EmbedRoute? parse(Uri uri) {
    final f = uri.fragment;
    if (!f.startsWith(prefix)) return null;
    final rest = f.substring(prefix.length);
    final q = rest.indexOf('?');
    final raw = q < 0 ? rest : rest.substring(0, q);
    final templateId = templateIdFor(raw);
    List<String>? features;
    if (templateId != null && q >= 0) {
      try {
        final list = Uri.splitQueryString(rest.substring(q + 1))['f'];
        if (list != null) {
          features = validFeatures(templateId, list.split(',').take(60));
        }
      } on FormatException {
        features = null;
      }
    }
    return EmbedRoute._(raw, templateId, features);
  }

  /// The URL the parent loads in its iframe, relative to its own origin.
  static String urlFor(String templateId, {List<String>? features}) {
    final valid = features == null ? null : validFeatures(templateId, features);
    return '/#$prefix'
        'tpl-$templateId'
        '${valid == null ? '' : '?f=${valid.join(',')}'}';
  }
}

/// What the embedded preview tells its parent. No token, no user data:
/// only that it is ready or failed.
abstract final class EmbedMessage {
  static const String type = 'binaa-preview';
  static const String ready = 'ready';
  static const String failed = 'failed';
  static const Set<String> allowedEvents = {ready, failed};

  /// The event of a received message, or null when it must be ignored:
  /// wrong origin, wrong shape, wrong type or an event outside the list.
  static String? accept({
    required String origin,
    required String ownOrigin,
    required Object? data,
  }) {
    if (origin != ownOrigin) return null;
    if (data is! Map) return null;
    if (data['type'] != type) return null;
    final event = data['event'];
    if (event is! String || !allowedEvents.contains(event)) return null;
    return event;
  }
}
