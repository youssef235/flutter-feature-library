#!/usr/bin/env python3
"""Validate docs/feature-dependencies.json and render its markdown view.

  python3 tools/check_dependencies.py          validate + check the .md is current
  python3 tools/check_dependencies.py --write  validate + rewrite the .md

The JSON is the machine-readable source. The platform's build validator
reads it; the markdown is generated, never edited by hand.
"""
import glob, json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
JSON = os.path.join(ROOT, 'docs/feature-dependencies.json')
MD = os.path.join(ROOT, 'docs/feature-dependencies.md')


def fail(errors):
    for e in errors:
        print('FAIL:', e)
    sys.exit(1)


def validate(doc):
    errs = []
    feats = doc['features']
    on_disk = {p.split('/')[-2] for p in glob.glob(os.path.join(ROOT, 'features/*/module.yaml'))}
    for fid in sorted(on_disk - set(feats)):
        errs.append(f'feature {fid} has a module.yaml but no entry')
    for fid in sorted(set(feats) - on_disk):
        errs.append(f'entry {fid} has no features/{fid}/module.yaml')
    for fid, f in feats.items():
        refs = [r['id'] for r in f['requires']] + [r['id'] for r in f['suggests']] + f['conflicts']
        for g in f['requires_any']:
            refs += g['one_of']
        for r in refs:
            if r not in feats:
                errs.append(f'{fid} references unknown feature {r}')
        if fid in refs:
            errs.append(f'{fid} references itself')
        for r in f['requires'] + f['suggests']:
            if r['basis'] not in doc['semantics']['basis']:
                errs.append(f'{fid}->{r["id"]} has unknown basis {r["basis"]}')
        if f['group'] not in ('shared', 'restaurant', 'store', 'bookings'):
            errs.append(f'{fid} has unknown group {f["group"]}')
        # customizable keys must exist in the module.yaml
        yml = os.path.join(ROOT, 'features', fid, 'module.yaml')
        if os.path.exists(yml):
            m = re.search(r'configuration:(.*)', open(yml).read(), re.S)
            keys = re.findall(r'^    (\w+):', m.group(1), re.M) if m else []
            if keys != f['customizable']:
                errs.append(f'{fid} customizable {f["customizable"]} differs from module.yaml {keys}')
    # no cycles among hard requirements
    state = {}
    def visit(n, path):
        if state.get(n) == 1:
            errs.append('requirement cycle: ' + ' -> '.join(path + [n]))
            return
        if state.get(n) == 2:
            return
        state[n] = 1
        for r in feats[n]['requires']:
            if r['id'] in feats:
                visit(r['id'], path + [n])
        state[n] = 2
    for n in feats:
        visit(n, [])
    # conflicts must be symmetric-safe: never required by anyone
    for fid, f in feats.items():
        for c in f['conflicts']:
            if any(r['id'] == c for r in f['requires']):
                errs.append(f'{fid} both requires and conflicts with {c}')
    # presets satisfy their own requirements and match the app templates
    for tid, comps in doc['template_presets'].items():
        for c in comps:
            for r in feats.get(c, {'requires': []})['requires']:
                if r['id'] not in comps:
                    errs.append(f'preset {tid}: {c} needs {r["id"]}')
        pp = os.path.join(ROOT, 'docs/presets/%s.json' % tid)
        app = json.load(open(pp, encoding='utf-8'))['components'] if os.path.exists(pp) else None
        if app is None or sorted(app) != sorted(comps):
            errs.append(f'preset {tid} differs from docs/presets/%s.json' % tid + f': {app}')
    # an open template takes any group's features, so it has to be a real preset
    for tid in doc.get('open_templates', []):
        if tid not in doc['template_presets']:
            errs.append(f'open template {tid} has no template_presets entry')
    return errs


def render(doc):
    feats = doc['features']
    out = ['# Feature dependencies', '',
           'Generated from `docs/feature-dependencies.json` by `tools/check_dependencies.py --write`. Do not edit by hand.',
           'The JSON is what the platform build validator reads.', '', '## How to read it', '']
    s = doc['semantics']
    for k in ('requires', 'requires_any', 'suggests', 'conflicts', 'customizable'):
        out.append(f'- **{k}**: {s[k]}')
    out += ['- **on_missing**: ' + s['on_missing'], '', '**basis** says why a requirement exists:']
    for k, v in s['basis'].items():
        out.append(f'- `{k}`: {v}')
    props = [(fid, r) for fid, f in feats.items() for r in f['requires'] if r['basis'] == 'proposal']
    out += ['', f'**{len(props)} requirements are unapproved proposals.**', '']
    out += ['## Template presets', '']
    open_templates = set(doc.get('open_templates', []))
    for t, comps in doc['template_presets'].items():
        mark = ' (open: takes the features of any group)' if t in open_templates else ''
        out.append(f'- **{t}**: ' + ', '.join(comps) + mark)
    for group, title in (('shared', 'Shared'), ('restaurant', 'Restaurant'), ('store', 'Store'), ('bookings', 'Bookings')):
        out += ['', f'## {title}', '']
        for fid, f in feats.items():
            if f['group'] != group:
                continue
            out.append(f'### `{fid}` - {f["label"]}')
            out.append('')
            if f['requires']:
                out.append('Requires:')
                for r in f['requires']:
                    out.append(f'- `{r["id"]}` ({r["basis"]}): {r["why"]}')
            else:
                out.append('Requires: nothing.')
            for g in f['requires_any']:
                out.append(f'- one of {g["one_of"]} ({g["basis"]}): {g["why"]}')
            if f['suggests']:
                out.append('')
                out.append('Suggests:')
                for r in f['suggests']:
                    out.append(f'- `{r["id"]}` ({r["basis"]}): {r["why"]}')
            if f['conflicts']:
                out.append('')
                out.append('Conflicts with: ' + ', '.join(f'`{c}`' for c in f['conflicts']))
            out.append('')
            out.append('Customizable parts: ' + (', '.join(f'`{c}`' for c in f['customizable']) or 'none') + '.')
            if f.get('note'):
                out.append('')
                out.append('Note: ' + f['note'])
            out.append('')
    return '\n'.join(out).rstrip() + '\n'


DART = os.path.join(ROOT, 'app/lib/component_requires.dart')


def render_dart(doc):
    rows = []
    for fid, f in doc['features'].items():
        ids = [r['id'] for r in f['requires']]
        if ids:
            rows.append("  '%s': [%s]," % (fid, ', '.join("'%s'" % i for i in ids)))
    all_ids = ', '.join("'%s'" % i for i in doc['features'])
    return '''// GENERATED by tools/check_dependencies.py --write. Do not edit by hand.
// Every `requires` entry of docs/feature-dependencies.json (code rules and
// product rules approved by the owner), the same set the server enforces.
import 'package:app_core/app_core.dart';

import 'platform_targets.g.dart';

const Map<String, List<String>> componentRequires = {
%s
};

const List<String> _allFeatureIds = [%s];

/// The wizard's catalog for the shared Resolver: every feature, each
/// `requires` entry a mandatory feature requirement that is auto-added.
final Resolver _resolver = Resolver([
  for (final id in _allFeatureIds)
    {
      'id': id,
      'targets': featureTargets[id] ?? outputTargets,
      'requires': [
        for (final r in componentRequires[id] ?? const <String>[])
          {'id': r, 'kind': 'feature', 'autoAdd': true},
      ],
    },
]);

/// The selection cannot be resolved (an unknown or conflicting feature). The
/// wizard shows [message] instead of failing the build later.
class RequirementsUnresolved implements Exception {
  RequirementsUnresolved(this.errors);
  final List<ResolveError> errors;

  String get message => errors.any((e) => e.code == 'TARGET_UNSUPPORTED')
      ? 'مكوّن من هذا الاختيار غير مدعوم على المخرج المطلوب: ${errors.where((e) => e.code == 'TARGET_UNSUPPORTED').map((e) => '${e.feature} (${e.ref})').join('، ')}. '
            'أزله أو اختر مخرجًا آخر.'
      : 'هذا الاختيار لا يمكن بناؤه: ${errors.map((e) => '${e.code} ${e.feature} ${e.ref}'.trim()).join('، ')}. '
      'أزل المكوّن المتعارض أو غير المعروف وجرّب مجددًا.';
}

/// The features [selected] needs but does not contain, transitively, in the
/// order the Resolver found them. Adding them is what the wizard does before
/// a build request. The logic is the shared Resolver, the same package the
/// composer calls. [target] is the output being built ('android', 'web',
/// 'ios' or 'desktop'): a feature that does not support it is rejected
/// (TARGET_UNSUPPORTED). Empty means no output check.
List<String> missingRequirements(
  Iterable<String> selected, {
  String target = '',
}) {
  final chosen = selected.toSet();
  final result = _resolver.resolve({
    'schema_version': resolverSchemaVersion,
    'features': [
      for (final id in chosen) {'id': id, 'settings': <String, Object?>{}},
    ],
    'capabilityChoices': <String, String>{},
    'targets': <String>[if (target.isNotEmpty) target],
    'template': null,
  });
  if (!result.ok) {
    throw RequirementsUnresolved(result.errors);
  }
  return [
    for (final id in result.discovery)
      if (!chosen.contains(id)) id,
  ];
}
''' % ('\n'.join(rows), all_ids)


doc = json.load(open(JSON))
errs = validate(doc)
if errs:
    fail(errs)
text = render(doc)
if '--write' in sys.argv:
    open(MD, 'w').write(text)
    open(DART, 'w').write(render_dart(doc))
    print('wrote', MD, DART)
elif not os.path.exists(MD) or open(MD).read() != text:
    fail(['docs/feature-dependencies.md is out of date: run tools/check_dependencies.py --write'])
if '--write' not in sys.argv and (not os.path.exists(DART) or open(DART).read() != render_dart(doc)):
    fail(['app/lib/component_requires.dart is out of date: run tools/check_dependencies.py --write'])
print('feature dependencies OK:', len(doc['features']), 'features')
