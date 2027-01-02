import 'dart:convert';

import 'package:app_core/app_core.dart';

import '../feature_settings_values.dart';
import '../presets/presets.dart';
import 'preview_shell.dart';

/// The preview embedded in the platform runs as a page of its own in an
/// iframe (`/#/preview-embed/tpl-<template>`), so its light theme never
/// touches the dark platform (the theme tokens are process-wide statics).
///
/// This file is pure Dart: what the embed route accepts, the URL the parent
/// builds, and the only messages the two sides exchange.
class EmbedRoute {
  const EmbedRoute._(
    this.appId,
    this.templateId,
    this.features,
    this.look,
    this.ownerAppId, {
    this.authPreview = false,
  });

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

  /// The app's own look from `?m=&p=&s=&c=&b=` (mode and four `RRGGBB`
  /// colors). Empty when the URL carries none: the template's look is shown.
  final Map<String, String> look;

  /// `?screen=login`: the preview starts on the app's own sign-in screens
  /// instead of signing a preview customer in, so an owner can see the login
  /// and «نسيت كلمة المرور» their customers get before they build. It is a
  /// preview-only switch: a generated app never reads it, and it never touches
  /// the owner's platform session.
  final bool authPreview;

  /// The owner's own app from `?a=<appId>`. The preview then signs in as a
  /// customer of THAT app, so it shows the app's real store name, catalog
  /// and theme instead of the template's sample data. Null for a plain
  /// template preview (the wizard, before the app exists).
  final String? ownerAppId;

  bool get isValid => templateId != null;

  /// The key the platform stores its own sign-in under, in this origin's
  /// local storage. Read only by a preview that runs with no page around it.
  static const String sessionKey = 'flutter.feature_auth.session.v1';

  /// The bearer token inside a stored platform session, or null when the
  /// value is missing or is not a session. The platform stores it as JSON,
  /// sometimes as a JSON string of JSON, so both shapes are read.
  static String? tokenFromSessionJson(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    Object? value;
    try {
      value = jsonDecode(raw);
      if (value is String) value = jsonDecode(value);
    } catch (_) {
      return null;
    }
    if (value is! Map) return null;
    final token = value['token'];
    return token is String && token.isNotEmpty ? token : null;
  }

  /// Whether the preview must wait for the page that frames it before it can
  /// start. An embedded preview of an owner app gets its session from that
  /// page; the same preview opened on its own (no page around it) has no one
  /// to ask, so it signs in from this origin's own session instead of
  /// failing with "no connection".
  static bool waitsForParent({
    required bool framed,
    required bool hasOwnerApp,
  }) => framed && hasOwnerApp;

  static final RegExp _featureId = RegExp(r'^[a-z][a-z0-9_]{0,39}$');

  /// An owner app id: the backend's ids are uuids, and this also accepts a
  /// plain id. Anything else is dropped, so a crafted URL cannot name a
  /// path or an empty app.
  static final RegExp _appId = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_-]{7,63}$');

  /// The currency codes a preview URL may carry. The list itself lives in
  /// [AppCurrency]; this only rejects anything that is not one of them, so a
  /// crafted URL cannot name a currency the app cannot render.
  static final Set<String> _currencies = {
    for (final currency in AppCurrency.all) currency.code,
  };

  /// `look` keys and the settings keys they come from.
  static const lookKeys = <String, String>{
    'f': 'fontFamily',
    'r': 'radiusScale',
    'm': 'themeMode',
    'cur': 'currency',
    'lang': 'language',
    'p': 'primaryColor',
    's': 'secondaryColor',
    'c': 'cardColor',
    'b': 'backgroundColor',
    'n': 'name',
    // Not a look key: the owner's per-feature settings, `catalog.calories:hidden,…`
    // (see FeatureValues). It rides in the same map because it reaches the
    // preview the same way, before any feature is built.
    'fs': 'featureSettings',
  };

  /// The look of an app, from its saved settings. Only known keys with a
  /// plain `RRGGBB` (or light/dark) survive.
  static Map<String, String> lookOf(
    Map<String, dynamic> settings, {
    String? name,
  }) {
    final out = <String, String>{};
    final n0 = name == null ? null : cleanName(name);
    if (n0 != null) out['n'] = n0;
    final featureSettings = FeatureValues.fromSettings(settings['featureSettings']);
    if (featureSettings.isNotEmpty) out['fs'] = featureSettings.toQuery();
    for (final e in lookKeys.entries) {
      if (e.key == 'fs') continue;
      final raw = settings[e.value];
      if (raw is! String) continue;
      final v = raw.trim().replaceFirst('#', '');
      if (e.key == 'n') {
        continue;
      } else if (e.key == 'm') {
        if (v == 'light' || v == 'dark') out['m'] = v;
      } else if (e.key == 'cur') {
        if (_currencies.contains(v.toUpperCase())) {
          out['cur'] = v.toUpperCase();
        }
      } else if (e.key == 'lang') {
        final language = AppLanguage.byCode(v);
        if (language.code.toLowerCase() == v.toLowerCase()) {
          out['lang'] = language.code;
        }
      } else if (RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(v)) {
        out[e.key] = v.toUpperCase();
      }
    }
    return out;
  }

  /// The app's name as the preview shows it: trimmed, no control characters,
  /// at most 40 characters. Null when nothing is left.
  static String? cleanName(String raw) {
    final n = raw.replaceAll(RegExp(r'[\u0000-\u001F\u007F]'), ' ').trim();
    if (n.isEmpty) return null;
    return n.length > 40 ? n.substring(0, 40).trim() : n;
  }

  /// [raw] ids reduced to the ones the template [templateId] really has, in
  /// order and without repeats. Null when nothing valid is left. Used for
  /// both directions (the parent building the URL, the iframe reading it).
  static List<String>? validFeatures(
    String templateId,
    Iterable<String> raw, {
    bool ownApp = false,
  }) {
    final preset = Presets.byId(templateId);
    if (preset == null) return null;
    // The template's own components and the platform basics every template
    // may use (the wizard offers both, so the preview must accept both), plus
    // the optional features an owner may add to any template. Without that
    // last group the preview silently dropped a feature the app really has,
    // so an owner who added banners saw no strip and no error.
    final allowed = {
      ...preset.components,
      ...coreFeatures,
      ...anyTemplateFeatures,
    };
    // An open template (the empty app) has no fixed component list: the owner
    // picks any feature, so the preview has to take the ones the app really
    // has. What it shows is still decided by the composition closure, and an
    // id nothing provides has no routes to draw.
    final open = preset.openComponents;
    // A real app (`?a=<appId>`) may be composed from more than one family: a
    // store catalog and a menu and bookings in the same app. Its preview has
    // to take every feature the app really has, whatever the template's own
    // component list says, or an app the owner built shows him less than he
    // picked. Measured live: a blank app with three families picked opened
    // fine once its features were kept, and the dashboard offered no preview
    // at all while they were dropped.
    final anyOwned = open || ownApp;
    final out = <String>[];
    for (final id in raw) {
      if (_featureId.hasMatch(id) &&
          (anyOwned || allowed.contains(id)) &&
          !out.contains(id)) {
        out.add(id);
      }
    }
    return out.isEmpty ? null : out;
  }

  /// Optional features the wizard offers on every template. An app that has
  /// one keeps it in the preview whatever its template's own components are.
  static const List<String> anyTemplateFeatures = ['banners'];

  /// The platform basics every template may use (same list as
  /// AppTemplate.core, kept equal by a test).
  static const List<String> coreFeatures = [
    'auth',
    'profile',
    'settings',
    'notifications',
    'theme_mode',
  ];

  /// The route names the preview must NOT offer for an app whose
  /// composition is [composition]: the screens of every feature outside it.
  /// The caller computes [composition] with `compositionClosure` (the
  /// selection, sign-in, and what the selection needs), the same set the
  /// source export and the APK are built from, so the preview shows what the
  /// app will contain and nothing else. This file stays free of the closure
  /// itself on purpose: the shell is shared with the generated app, which
  /// may not reach the builder's dependency data (D9).
  /// [routesByFeature] is host data (feature id -> its route names); it holds
  /// every feature the platform can show, so a feature of another template, or
  /// a basic like settings that was not picked, is hidden too.
  static Set<String> hiddenRoutes({
    required List<String> composition,
    required Map<String, Iterable<String>> routesByFeature,
  }) {
    final keep = composition.toSet();
    final keepRoutes = <String>{for (final id in keep) ...?routesByFeature[id]};
    return {
      for (final e in routesByFeature.entries)
        if (!keep.contains(e.key))
          for (final r in e.value)
            if (!keepRoutes.contains(r)) r,
    };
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
    String? ownerAppId;
    var authPreview = false;
    var look = <String, String>{};
    if (templateId != null && q >= 0) {
      try {
        final query = Uri.splitQueryString(rest.substring(q + 1));
        final a = query['a']?.trim();
        if (a != null && _appId.hasMatch(a)) ownerAppId = a;
        authPreview = query['screen']?.trim() == 'login';
        final list = query['f'];
        if (list != null) {
          features = validFeatures(
            templateId,
            list.split(',').take(60),
            ownApp: ownerAppId != null,
          );
        }
        for (final k in lookKeys.keys) {
          if (k == 'fs') {
            final raw = query[k];
            if (raw == null) continue;
            final values = FeatureValues.fromQuery(raw);
            if (values.isNotEmpty) look['fs'] = values.toQuery();
            continue;
          }
          if (k == 'n') {
            final n = query[k] == null ? null : cleanName(query[k]!);
            if (n != null) look[k] = n;
            continue;
          }
          final v = query[k]?.trim().replaceFirst('#', '');
          if (v == null) continue;
          if (k == 'm') {
            if (v == 'light' || v == 'dark') look[k] = v;
          } else if (k == 'cur') {
            if (_currencies.contains(v.toUpperCase())) {
              look[k] = v.toUpperCase();
            }
          } else if (k == 'lang') {
            final language = AppLanguage.byCode(v);
            if (language.code.toLowerCase() == v.toLowerCase()) {
              look[k] = language.code;
            }
          } else if (RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(v)) {
            look[k] = v.toUpperCase();
          }
        }
      } on FormatException {
        features = null;
        look = <String, String>{};
      }
    }
    return EmbedRoute._(
      raw,
      templateId,
      features,
      look,
      ownerAppId,
      authPreview: authPreview,
    );
  }

  /// The same preview address, carrying the app's look.
  ///
  /// The server hands out the address of the preview it serves. That address
  /// is the embed route with the app's id and its features and no look, so the
  /// browser button opened it in the template's own design (a dark #111418
  /// header and Arabic) while the iframe beside it showed the app's colors:
  /// the look travels in the fragment's query, and the served address had
  /// none. This adds the look keys the address is missing and writes nothing
  /// over a key the server already chose.
  static String withLook(String url, Map<String, String> look) {
    if (look.isEmpty) return url;
    final hash = url.indexOf('#');
    if (hash < 0) return url;
    final fragment = url.substring(hash + 1);
    // Anything that is not the embed route keeps its address exactly: a
    // dashboard link (`#/apps/<id>/overview`) must never grow a query.
    if (!fragment.startsWith(prefix)) return url;
    final q = fragment.indexOf('?');
    final path = q < 0 ? fragment : fragment.substring(0, q);
    final query = q < 0 ? '' : fragment.substring(q + 1);
    final present = <String>{};
    if (query.isNotEmpty) {
      for (final part in query.split('&')) {
        final eq = part.indexOf('=');
        final key = eq < 0 ? part : part.substring(0, eq);
        if (key.isNotEmpty) present.add(key);
      }
    }
    final added = <String>[
      for (final k in lookKeys.keys)
        if (look[k] != null && !present.contains(k))
          '$k=${k == 'n' ? Uri.encodeQueryComponent(look[k]!) : look[k]}',
    ];
    if (added.isEmpty) return url;
    // What the server wrote first, what it was missing after it.
    final merged = [if (query.isNotEmpty) query, ...added].join('&');
    return '${url.substring(0, hash)}#$path?$merged';
  }

  /// The URL for one app: its features and its own look.
  static String urlForLook(
    String templateId, {
    List<String>? features,
    Map<String, String> look = const {},
    String? appId,
    bool authPreview = false,
  }) {
    final app = appId != null && _appId.hasMatch(appId) ? appId : null;
    final valid = features == null
        ? null
        : validFeatures(templateId, features, ownApp: app != null);
    final parts = <String>[
      if (app != null) 'a=$app',
      if (valid != null) 'f=${valid.join(',')}',
      for (final k in lookKeys.keys)
        if (look[k] != null)
          '$k=${k == 'n' ? Uri.encodeQueryComponent(look[k]!) : look[k]}',
      // The app's own sign-in screens instead of a signed-in preview
      // customer: the owner's way to see the login his customers get.
      if (authPreview) 'screen=login',
    ];
    return '/#$prefix'
        'tpl-$templateId'
        '${parts.isEmpty ? '' : '?${parts.join('&')}'}';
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

  /// The preview asks the page for the app's session, as soon as it
  /// boots. The page answers with [session], never with its own token.
  static const String hello = 'hello';
  static const String session = 'session';

  /// The page could not get the app's session, so it sends the preview the
  /// reason. The preview shows that and stops waiting: it never falls back
  /// to the template's data.
  static const String sessionFailed = 'session_failed';

  /// The preview's owner pressed the empty store's button: take the page to
  /// the dashboard's products screen for that app. Only a preview of the
  /// owner's own app sends it, and only the page around it acts on it.
  static const String openProducts = 'open_products';
  static const Set<String> allowedEvents = {
    ready,
    failed,
    hello,
    openProducts,
  };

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

  /// The app session the page hands its preview: the customer token the
  /// backend issued for the app, never the owner's own token. Null when the
  /// message is not one.
  static ({String token, String? userId, String? appId})? sessionOf(
    Object? data,
  ) {
    if (data is! Map) return null;
    if (data['type'] != type) return null;
    if (data['event'] != session) return null;
    final token = data['token'];
    if (token is! String || token.isEmpty || token.length > 4096) {
      return null;
    }
    String? str(Object? v) =>
        v is String && v.isNotEmpty && v.length <= 128 ? v : null;
    return (
      token: token,
      userId: str(data['userId']),
      appId: str(data['appId']),
    );
  }

  /// The message a page sends its preview when it has no session for the
  /// app, with the reason it shows.
  static Map<String, Object?> sessionFailedMessage(String reason) => {
    'type': type,
    'event': sessionFailed,
    'reason': reason.length > 120 ? reason.substring(0, 120) : reason,
  };

  /// The reason in a [sessionFailed] message, or null when the message is
  /// not one.
  static String? sessionFailedReasonOf(Object? data) {
    if (data is! Map) return null;
    if (data['type'] != type) return null;
    if (data['event'] != sessionFailed) return null;
    final r = data['reason'];
    return r is String && r.isNotEmpty && r.length <= 120 ? r : null;
  }

  /// The message a page sends its preview with [session].
  static Map<String, Object?> sessionMessage({
    required String token,
    String? userId,
    String? appId,
  }) => {
    'type': type,
    'event': session,
    'token': token,
    'userId': ?userId,
    'appId': ?appId,
  };
}
