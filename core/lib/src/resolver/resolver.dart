// The Resolver (PLATFORM_VISION Section 4, rules 1-8). Pure Dart: no Flutter,
// no I/O, so the wizard, tools/compose.dart and the tests all call this one
// implementation. Contract: docs/contracts/resolver-vectors.json (frozen with
// blueprint schema_version 1). Nothing here may branch on a template name:
// the template is carried in the blueprint and never read.

/// The closed list of error codes.
const resolverErrorCodes = <String>[
  'UNKNOWN_FEATURE',
  'MISSING_REQUIREMENT',
  'CONFLICT',
  'CYCLE',
  'AMBIGUOUS_PROVIDER',
  'SETTING_INVALID',
  'SETTING_CONSTRAINT',
  'TARGET_UNSUPPORTED',
  'SCHEMA_TOO_NEW',
  'SCHEMA_INVALID',
];

const resolverSchemaVersion = 1;
const _allTargets = ['android', 'ios', 'web', 'desktop'];

class ResolveError {
  const ResolveError(this.code, this.feature, [this.ref = '']);
  final String code;
  final String feature;
  final String ref;

  Map<String, String> toJson() => {
    'code': code,
    'feature': feature,
    'ref': ref,
  };

  @override
  String toString() => '$code($feature, $ref)';
}

class ResolvedFeature {
  const ResolvedFeature(this.id, this.reason, this.settings);
  final String id;

  /// `chosen`, `required_by:<id>` or `capability:<cap>`.
  final String reason;
  final Map<String, String> settings;
}

class ResolveResult {
  const ResolveResult.ok(this.features, [this.discovery = const []])
    : errors = const [];
  const ResolveResult.fail(this.errors)
    : features = const [],
      discovery = const [];

  final List<ResolvedFeature> features;

  /// Ids in the order the Resolver found them (chosen ids sorted, then each
  /// added id as it was discovered). Not part of the contract: for UI text.
  final List<String> discovery;
  final List<ResolveError> errors;

  bool get ok => errors.isEmpty;

  List<ResolvedFeature> get added => [
    for (final f in features)
      if (f.reason != 'chosen') f,
  ];

  /// The shape the vectors compare (messages are never part of it).
  Map<String, Object?> toJson() => {
    'ok': ok,
    'features': [
      for (final f in features)
        {'id': f.id, 'reason': f.reason, 'settings': f.settings},
    ],
    'added': [
      for (final f in added) {'id': f.id, 'reason': f.reason},
    ],
    'errors': [for (final e in errors) e.toJson()],
    'warnings': const <Object?>[],
  };
}

class _Req {
  _Req(this.id, this.isCapability, this.autoAdd);
  final String id;
  final bool isCapability;
  final bool autoAdd;
}

class _Rule {
  _Rule(this.setting, this.equals, this.requires, this.forbids);
  final String setting;
  final Object? equals;
  final String? requires;
  final String? forbids;
}

class _Setting {
  _Setting(this.options, this.def);
  final List<Object?> options;
  final Object? def;
}

class _Feature {
  _Feature(
    this.id,
    this.requires,
    this.conflicts,
    this.provides,
    this.settings,
    this.constraints,
    this.targets,
  );
  final String id;
  final List<_Req> requires;
  final List<(String, bool)> conflicts; // (id, isCapability)
  final List<String> provides;
  final Map<String, _Setting> settings;
  final List<_Rule> constraints;
  final List<String> targets;
}

/// A catalog of features (their manifests) and the one entry point,
/// [resolve].
class Resolver {
  /// [manifests]: decoded feature manifests (or the minimal catalog entries
  /// of the vectors): id, requires, conflicts, provides, settings, optional
  /// constraints, targets (absent = every target).
  Resolver(Iterable<Map<String, dynamic>> manifests) {
    for (final m in manifests) {
      final id = m['id'] as String;
      _cat[id] = _Feature(
        id,
        [
          for (final r in (m['requires'] as List? ?? const []))
            _Req(
              (r as Map)['id'] as String,
              r['kind'] == 'capability',
              r['autoAdd'] == true,
            ),
        ],
        [
          for (final c in (m['conflicts'] as List? ?? const []))
            ((c as Map)['id'] as String, c['kind'] == 'capability'),
        ],
        [for (final p in (m['provides'] as List? ?? const [])) p as String],
        {
          for (final e in ((m['settings'] as Map?) ?? const {}).entries)
            e.key as String: _Setting(
              List<Object?>.from((e.value as Map)['options'] as List),
              (e.value as Map)['default'],
            ),
        },
        [
          for (final c in (m['constraints'] as List? ?? const []))
            _Rule(
              (c as Map)['setting'] as String,
              c['equals'],
              c['requiresFeature'] as String?,
              c['forbidsFeature'] as String?,
            ),
        ],
        m['targets'] == null
            ? _allTargets
            : [for (final t in (m['targets'] as List)) t as String],
      );
    }
  }

  final Map<String, _Feature> _cat = {};

  static int _cmp(ResolveError a, ResolveError b) {
    final c = a.code.compareTo(b.code);
    if (c != 0) return c;
    final f = a.feature.compareTo(b.feature);
    return f != 0 ? f : a.ref.compareTo(b.ref);
  }

  static ResolveResult _fail(Iterable<ResolveError> errs) {
    final seen = <String>{};
    final out = <ResolveError>[
      for (final e in errs)
        if (seen.add('${e.code}\u0000${e.feature}\u0000${e.ref}')) e,
    ]..sort(_cmp);
    return ResolveResult.fail(out);
  }

  /// Resolves a decoded blueprint (JSON value, any shape: a wrong shape is
  /// reported as SCHEMA_INVALID, never thrown).
  ResolveResult resolve(Object? blueprint) {
    if (blueprint is! Map) {
      return _fail([const ResolveError('SCHEMA_INVALID', '', '')]);
    }
    final bp = blueprint;
    final sv = bp['schema_version'];
    if (sv is int && sv > resolverSchemaVersion) {
      return _fail([ResolveError('SCHEMA_TOO_NEW', '', '$sv')]);
    }
    final errs = <ResolveError>[];
    void bad(String key) => errs.add(ResolveError('SCHEMA_INVALID', '', key));
    for (final k in bp.keys) {
      final v = bp[k];
      switch (k) {
        case 'template':
          if (v != null && v is! Map) bad('template');
        case 'schema_version':
          if (v is! int) bad(k as String);
        case 'features':
          if (v is! List) {
            bad('features');
          } else if (v.any(
            (f) =>
                f is! Map ||
                f['id'] is! String ||
                (f['settings'] != null && f['settings'] is! Map),
          )) {
            bad('features');
          }
        case 'capabilityChoices':
          if (v is! Map || v.values.any((e) => e is! String)) {
            bad('capabilityChoices');
          }
        case 'targets':
          if (v is! List || v.any((e) => e is! String)) bad('targets');
        default:
          bad(k.toString());
      }
    }
    for (final k in const [
      'schema_version',
      'features',
      'capabilityChoices',
      'targets',
      'template',
    ]) {
      if (!bp.containsKey(k)) bad(k);
    }
    if (errs.isNotEmpty) return _fail(errs);

    final chosen = <String, Map>{};
    for (final f in bp['features'] as List) {
      final id = (f as Map)['id'] as String;
      if (!_cat.containsKey(id)) {
        errs.add(ResolveError('UNKNOWN_FEATURE', id));
      } else {
        chosen[id] = (f['settings'] as Map?) ?? const {};
      }
    }
    final choices = Map<String, String>.from(bp['capabilityChoices'] as Map);
    for (final cap in (choices.keys.toList()..sort())) {
      if (!_cat.containsKey(choices[cap])) {
        errs.add(ResolveError('UNKNOWN_FEATURE', choices[cap]!, cap));
      }
    }
    if (errs.isNotEmpty) return _fail(errs);
    final targets = [for (final t in bp['targets'] as List) t as String];

    // Rules 1, 2, 4: requirements, breadth-first from the sorted chosen ids.
    final reason = <String, String>{for (final id in chosen.keys) id: 'chosen'};
    final queue = reason.keys.toList()..sort();
    for (var qi = 0; qi < queue.length; qi++) {
      final cur = queue[qi];
      for (final r in _cat[cur]!.requires) {
        if (!r.isCapability) {
          if (reason.containsKey(r.id)) continue;
          if (r.autoAdd && _cat.containsKey(r.id)) {
            reason[r.id] = 'required_by:$cur';
            queue.add(r.id);
          } else {
            errs.add(ResolveError('MISSING_REQUIREMENT', cur, r.id));
          }
        } else {
          final cap = r.id;
          if (reason.keys.any((i) => _cat[i]!.provides.contains(cap))) {
            continue;
          }
          var pick = choices[cap];
          final provs = [
            for (final i in _cat.keys)
              if (_cat[i]!.provides.contains(cap)) i,
          ]..sort();
          if (pick != null && !provs.contains(pick)) {
            errs.add(ResolveError('MISSING_REQUIREMENT', cur, cap));
            continue;
          }
          if (pick == null) {
            if (provs.length > 1) {
              errs.add(ResolveError('AMBIGUOUS_PROVIDER', cur, cap));
              continue;
            }
            if (provs.isEmpty) {
              errs.add(ResolveError('MISSING_REQUIREMENT', cur, cap));
              continue;
            }
            pick = provs.first;
          }
          if (r.autoAdd) {
            reason[pick] = 'capability:$cap';
            queue.add(pick);
          } else {
            errs.add(ResolveError('MISSING_REQUIREMENT', cur, cap));
          }
        }
      }
    }
    final fin = reason.keys.toList()..sort();

    // Rule 4: cycles over feature requirements inside the final set.
    final edges = <String, List<String>>{
      for (final i in fin)
        i: [
          for (final r in _cat[i]!.requires)
            if (!r.isCapability && reason.containsKey(r.id)) r.id,
        ]..sort(),
    };
    Set<String> reach(String a) {
      final seen = <String>{};
      final st = [...edges[a]!];
      while (st.isNotEmpty) {
        final x = st.removeLast();
        if (seen.add(x)) st.addAll(edges[x]!);
      }
      return seen;
    }

    final rc = {for (final i in fin) i: reach(i)};
    final done = <String>{};
    for (final i in fin) {
      if (rc[i]!.contains(i) && !done.contains(i)) {
        final comp = <String>{
          for (final j in fin)
            if (rc[i]!.contains(j) && rc[j]!.contains(i)) j,
          i,
        }.toList()..sort();
        done.addAll(comp);
        for (final m in comp) {
          errs.add(ResolveError('CYCLE', m, comp.first));
        }
      }
    }

    // Rule 3: conflicts.
    for (final i in fin) {
      for (final (cid, isCap) in _cat[i]!.conflicts) {
        if (!isCap && reason.containsKey(cid) && cid != i) {
          errs.add(ResolveError('CONFLICT', i, cid));
        }
        if (isCap &&
            fin.any((j) => j != i && _cat[j]!.provides.contains(cid))) {
          errs.add(ResolveError('CONFLICT', i, cid));
        }
      }
    }

    // Rule 5: settings and cross-feature constraints.
    final values = <String, Map<String, String>>{};
    for (final i in fin) {
      final schema = _cat[i]!.settings;
      final given = chosen[i] ?? const {};
      final vals = <String, String>{
        for (final e in schema.entries) e.key: '${e.value.def}',
      };
      for (final k in (given.keys.map((e) => '$e').toList()..sort())) {
        final v = given[k];
        if (!schema.containsKey(k) || !schema[k]!.options.contains(v)) {
          errs.add(ResolveError('SETTING_INVALID', i, k));
        } else {
          vals[k] = v as String;
        }
      }
      values[i] = vals;
    }
    for (final i in fin) {
      for (final c in _cat[i]!.constraints) {
        if (values[i]![c.setting] != c.equals) continue;
        if (c.requires != null && !reason.containsKey(c.requires)) {
          errs.add(ResolveError('SETTING_CONSTRAINT', i, c.requires!));
        }
        if (c.forbids != null && reason.containsKey(c.forbids)) {
          errs.add(ResolveError('SETTING_CONSTRAINT', i, c.forbids!));
        }
      }
    }

    // Rule 6: targets (an empty blueprint list means no check).
    for (final i in fin) {
      for (final t in (targets.toList()..sort())) {
        if (!_cat[i]!.targets.contains(t)) {
          errs.add(ResolveError('TARGET_UNSUPPORTED', i, t));
        }
      }
    }
    if (errs.isNotEmpty) return _fail(errs);

    // Rule 7: sorted by id, with a reason for every feature.
    return ResolveResult.ok([
      for (final i in fin)
        ResolvedFeature(i, reason[i]!, {
          for (final k in (values[i]!.keys.toList()..sort())) k: values[i]![k]!,
        }),
    ], queue);
  }
}
