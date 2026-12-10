import 'dart:convert';

import 'package:flutter/services.dart';

/// One dashboard page an app can have: a collection its own feature declares
/// in that feature's `admin` block, with the Arabic name the feature ships.
class DashboardPage {
  const DashboardPage({
    required this.id,
    required this.collection,
    required this.label,
  });

  final String id;
  final String collection;
  final String label;

  /// The page's id without its feature prefix, for keys and logs.
  String get shortId => id.split('.').last;
}

/// The dashboard pages of an app, read from `assets/dashboard/sections.json`
/// (written by `tools/gen_dashboard_sections.py`). Only the pages of the
/// features the app actually has come back, in the app's own feature order.
abstract final class DashboardPages {
  /// Test hook: replaces the asset read.
  static Future<List<DashboardPage>> Function(List<String> features)? loader;

  static const asset = 'assets/dashboard/sections.json';

  static Future<List<DashboardPage>> forFeatures(
    List<String> features,
  ) async {
    final hook = loader;
    if (hook != null) return hook(features);
    final raw = await rootBundle.loadString(asset);
    return parse(raw, features);
  }

  /// Pages of [features] from the asset's text.
  static List<DashboardPage> parse(String raw, List<String> features) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return const [];
    final all = decoded['features'];
    if (all is! Map) return const [];
    final out = <DashboardPage>[];
    for (final feature in features) {
      final pages = all[feature];
      if (pages is! List) continue;
      for (final page in pages) {
        if (page is! Map) continue;
        final id = page['id'];
        final collection = page['collection'];
        final label = page['label'];
        if (id is! String || collection is! String || label is! String) {
          continue;
        }
        out.add(
          DashboardPage(id: id, collection: collection, label: label),
        );
      }
    }
    // Pages that are not a feature's own: the website is per-app, so every app
    // has it and no manifest declares it.
    final platform = decoded['platform'];
    if (platform is List) {
      for (final page in platform) {
        if (page is! Map) continue;
        final id = page['id'];
        final collection = page['collection'];
        final label = page['label'];
        if (id is! String || collection is! String || label is! String) {
          continue;
        }
        out.add(DashboardPage(id: id, collection: collection, label: label));
      }
    }
    return out;
  }
}
