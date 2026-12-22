import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The platform's list of dashboard pages (`app/assets/dashboard/sections.json`)
/// is generated from the features' own `admin` blocks. It went stale once and
/// two declared pages — «دفعات العربون» and «الروشتات» — never reached the
/// owner's dashboard. This test keeps the asset and the manifests in step.
void main() {
  test('the dashboard sections asset matches every feature manifest', () {
    final asset = File('assets/dashboard/sections.json').readAsStringSync();
    final decoded = jsonDecode(asset) as Map<String, dynamic>;
    final features = (decoded['features'] as Map).cast<String, dynamic>();

    final expected = <String, List<String>>{};
    final dir = Directory('../features');
    expect(dir.existsSync(), isTrue, reason: 'features/ must be beside app/');
    for (final entry in dir.listSync().whereType<Directory>()) {
      final name = entry.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
      final manifest = File('${entry.path}/feature.manifest.json');
      if (!manifest.existsSync()) continue;
      final json =
          jsonDecode(manifest.readAsStringSync()) as Map<String, dynamic>;
      final admin = (json['admin'] as Map?)?.cast<String, dynamic>();
      if (admin == null || admin['status'] != 'declared') continue;
      final ids = <String>[
        for (final c in (admin['collections'] as List? ?? const []))
          if (c is Map && c['id'] is String && c['label'] is Map)
            '$name.${c['id']}',
      ];
      if (ids.isNotEmpty) expected[name] = ids;
    }

    expect(expected, isNotEmpty);
    for (final feature in expected.keys) {
      final pages = (features[feature] as List? ?? const [])
          .map((p) => (p as Map)['id'] as String)
          .toList();
      expect(
        pages,
        expected[feature],
        reason:
            '$feature declares dashboard pages the platform cannot show: '
            'run tools/gen_dashboard_sections.py',
      );
    }
    for (final feature in features.keys) {
      expect(
        expected.containsKey(feature),
        isTrue,
        reason: '$feature is in the asset but declares no admin pages',
      );
    }
  });
}
