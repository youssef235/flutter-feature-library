import 'preview_shell.dart';

/// The preview embedded in the platform runs as a page of its own in an
/// iframe (`/#/preview-embed/tpl-<template>`), so its light theme never
/// touches the dark platform (the theme tokens are process-wide statics).
///
/// This file is pure Dart: what the embed route accepts, the URL the parent
/// builds, and the only messages the two sides exchange.
class EmbedRoute {
  const EmbedRoute._(this.appId, this.templateId);

  /// Path prefix inside the URL fragment.
  static const String prefix = '/preview-embed/';

  /// The template app id as written in the URL (`tpl-store`).
  final String appId;

  /// The template whose preview is shown, or null when the id is rejected.
  final String? templateId;

  bool get isValid => templateId != null;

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
    final raw = f.substring(prefix.length).split('?').first;
    return EmbedRoute._(raw, templateIdFor(raw));
  }

  /// The URL the parent loads in its iframe, relative to its own origin.
  static String urlFor(String templateId) =>
      '/#$prefix'
      'tpl-$templateId';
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
