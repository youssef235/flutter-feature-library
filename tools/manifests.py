#!/usr/bin/env python3
"""Feature manifests: validate them and keep the generated files in sync.

  python3 tools/manifests.py            validate every features/*/feature.manifest.json
                                        against docs/feature.manifest.schema.json and
                                        docs/capabilities.json, then fail if a generated file differs
  python3 tools/manifests.py --write    regenerate the generated files
  python3 tools/manifests.py --root DIR use DIR as the repo root (CI negative scenario)

Source of truth: features/<id>/feature.manifest.json, plus
  docs/capabilities.json                  the capability catalog
  docs/feature-dependencies.base.json     what is not per feature: semantics, template presets, feature order
Generated (never edit by hand):
  features/<id>/module.yaml
  docs/feature-dependencies.json          (docs/feature-dependencies.md and app/lib/component_requires.dart
                                           are then rendered from it by tools/check_dependencies.py)
Standard library only, so it runs in every CI job without installing anything.
"""
import glob, json, os, re, sys

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT = HERE
if '--root' in sys.argv:
    ROOT = os.path.abspath(sys.argv[sys.argv.index('--root') + 1])
SCHEMA = os.path.join(ROOT, 'docs/feature.manifest.schema.json')
CAPS = os.path.join(ROOT, 'docs/capabilities.json')
BASE = os.path.join(ROOT, 'docs/feature-dependencies.base.json')
DOD = os.path.join(ROOT, 'docs/feature-dod-baseline.json')
DEPS = os.path.join(ROOT, 'docs/feature-dependencies.json')


# ---- minimal JSON-schema validator (only the keywords schema.json uses) ----
def _type_ok(v, t):
    if t == 'object': return isinstance(v, dict)
    if t == 'array': return isinstance(v, list)
    if t == 'string': return isinstance(v, str)
    if t == 'boolean': return isinstance(v, bool)
    if t == 'integer': return isinstance(v, int) and not isinstance(v, bool)
    if t == 'number': return isinstance(v, (int, float)) and not isinstance(v, bool)
    raise ValueError('unsupported type ' + t)


def check(v, s, root, path, errs):
    if '$ref' in s:
        node = root
        for part in s['$ref'][2:].split('/'):
            node = node[part]
        return check(v, node, root, path, errs)
    if 'oneOf' in s:
        n = 0
        for sub in s['oneOf']:
            e = []
            check(v, sub, root, path, e)
            n += not e
        if n != 1:
            errs.append(f'{path}: matches {n} of the allowed shapes (need exactly 1)')
        return
    if 'const' in s and v != s['const']:
        errs.append(f'{path}: must be {s["const"]!r}'); return
    if 'enum' in s and v not in s['enum']:
        errs.append(f'{path}: {v!r} is not one of {s["enum"]}'); return
    if 'type' in s and not _type_ok(v, s['type']):
        errs.append(f'{path}: expected {s["type"]}'); return
    if isinstance(v, str):
        if len(v) < s.get('minLength', 0): errs.append(f'{path}: too short')
        if 'pattern' in s and not re.search(s['pattern'], v): errs.append(f'{path}: {v!r} does not match {s["pattern"]}')
    if isinstance(v, (int, float)) and not isinstance(v, bool) and 'minimum' in s and v < s['minimum']:
        errs.append(f'{path}: below {s["minimum"]}')
    if isinstance(v, list):
        if len(v) < s.get('minItems', 0): errs.append(f'{path}: needs at least {s["minItems"]} items')
        for i, x in enumerate(v):
            if 'items' in s: check(x, s['items'], root, f'{path}[{i}]', errs)
    if isinstance(v, dict):
        if len(v) < s.get('minProperties', 0): errs.append(f'{path}: needs at least {s["minProperties"]} entries')
        props = s.get('properties', {})
        for k in s.get('required', []):
            if k not in v: errs.append(f'{path}: missing "{k}"')
        for k, x in v.items():
            if k in props: check(x, props[k], root, f'{path}.{k}', errs)
            elif isinstance(s.get('additionalProperties'), dict): check(x, s['additionalProperties'], root, f'{path}.{k}', errs)
            elif s.get('additionalProperties') is False: errs.append(f'{path}: unknown key "{k}"')


# ---- loading ----
def load_manifests():
    out = {}
    for p in sorted(glob.glob(os.path.join(ROOT, 'features/*/feature.manifest.json'))):
        out[p.split('/')[-2]] = (p, json.load(open(p)))
    return out


# ---- semantic checks across manifests ----
def semantic(ms, caps, base):
    errs = []
    ids = set(ms)
    on_disk = {p.split('/')[-2] for p in glob.glob(os.path.join(ROOT, 'features/*/pubspec.yaml'))}
    for f in sorted(on_disk - ids): errs.append(f'feature {f} has no feature.manifest.json')
    for f in sorted(ids - on_disk): errs.append(f'manifest {f} has no features/{f}/pubspec.yaml')
    if sorted(base['order']) != sorted(ids):
        errs.append('docs/feature-dependencies.base.json "order" must list exactly the manifest ids')
    cat = caps['capabilities']
    concrete = {k for k, c in cat.items() if c['kind'] == 'concrete'}
    providers = {}
    for fid, (_, m) in ms.items():
        if m['id'] != fid: errs.append(f'{fid}: manifest id is {m["id"]}')
        for c in m['provides']:
            providers.setdefault(c, []).append(fid)
            if c not in concrete: errs.append(f'{fid}: provides "{c}" which is not a concrete capability in docs/capabilities.json')
        for c in m['consumes']:
            if c not in cat: errs.append(f'{fid}: consumes unknown capability "{c}"')
        refs = [r['id'] for r in m['requires'] if r['kind'] == 'feature'] + [r['id'] for r in m['optionalWith']]
        refs += [c['id'] for c in m['conflicts'] if c.get('kind', 'feature') == 'feature']
        for g in m['requiresAny']: refs += g['oneOf']
        if m['requiresAny']: errs.append(f'{fid}: requiresAny is not supported by the Resolver yet (docs/contracts/resolver-vectors.json): keep it empty')
        for k in m.get('constraints', []):
            if k['setting'] not in m['settings']: errs.append(f'{fid}: constraint on unknown setting "{k["setting"]}"')
            elif k['equals'] not in m['settings'][k['setting']]['options']: errs.append(f'{fid}: constraint value "{k["equals"]}" is not an option of "{k["setting"]}"')
            if ('requiresFeature' in k) == ('forbidsFeature' in k): errs.append(f'{fid}: a constraint needs exactly one of requiresFeature / forbidsFeature')
            refs += [k[x] for x in ('requiresFeature', 'forbidsFeature') if x in k]
        for r in refs:
            if r not in ids: errs.append(f'{fid}: references unknown feature "{r}"')
            if r == fid: errs.append(f'{fid}: references itself')
        for r in m['requires']:
            if r['kind'] == 'capability' and r['id'] not in cat: errs.append(f'{fid}: requires unknown capability "{r["id"]}"')
        for c in m['compatibleWith']:
            if c not in ids: errs.append(f'{fid}: compatibleWith unknown feature "{c}"')
        cat_s = m['strings'].get('catalog', {}) if m['strings'].get('status') == 'declared' else {}
        for k in cat_s:
            if not k.startswith(fid + '.'): errs.append(f'{fid}: string key "{k}" must start with "{fid}."')
        if m['admin'].get('status') == 'declared':
            a = m['admin']
            refs_s = [c['label']['key'] for c in a['collections']] + [f['label']['key'] for c in a['collections'] for f in c['fields']]
            refs_s += [x['label']['key'] for x in a['actions']] + [x['label']['key'] for x in a['statistics']] + [a['navigation']['label']['key']]
            for k in refs_s:
                if k not in cat_s: errs.append(f'{fid}: admin uses string key "{k}" that is not in strings.catalog')
            cols = {c['id']: {f['key'] for f in c['fields']} for c in a['collections']}
            for c in a['collections']:
                keys = [f['key'] for f in c['fields']]
                if len(keys) != len(set(keys)): errs.append(f'{fid}: admin collection {c["id"]} repeats a field key')
                for f in c['fields']:
                    if f['type'] == 'reference' and 'refCollection' not in f: errs.append(f'{fid}: admin field {c["id"]}.{f["key"]} is a reference without refCollection')
                    if f['type'] == 'enum' and not f.get('options'): errs.append(f'{fid}: admin field {c["id"]}.{f["key"]} is an enum without options')
            for lv in a['listViews']:
                if lv['collection'] not in cols: errs.append(f'{fid}: listView on unknown collection {lv["collection"]}')
                else:
                    for k in lv['columns'] + lv.get('search', []) + lv.get('filters', []):
                        if k not in cols[lv['collection']]: errs.append(f'{fid}: listView {lv["collection"]} uses unknown field {k}')
            for fm in a['forms']:
                if fm['collection'] not in cols: errs.append(f'{fid}: form on unknown collection {fm["collection"]}')
                else:
                    for k in fm['fields']:
                        if k not in cols[fm['collection']]: errs.append(f'{fid}: form {fm["collection"]} uses unknown field {k}')
            perms = set(a['permissions'])
            for ac in a['actions']:
                if ac['collection'] not in cols: errs.append(f'{fid}: action {ac["id"]} on unknown collection')
                if ac['permission'] not in perms: errs.append(f'{fid}: action {ac["id"]} uses undeclared permission {ac["permission"]}')
                for src, dst in ac.get('transitions', {}).items():
                    opts = [f for c in a['collections'] if c['id'] == ac['collection'] for f in c['fields'] if f['key'] == ac.get('field')]
                    allowed = set(opts[0].get('options', [])) if opts else set()
                    for s_ in [src] + dst:
                        if s_ not in allowed: errs.append(f'{fid}: action {ac["id"]} transition uses "{s_}" which is not an option of {ac.get("field")}')
            for st in a['statistics']:
                if st['collection'] not in cols: errs.append(f'{fid}: statistic {st["id"]} on unknown collection')
                elif st['aggregate'] != 'count' and st.get('field') not in cols[st['collection']]: errs.append(f'{fid}: statistic {st["id"]} needs a field of the collection')
            if a['navigation'].get('onlyIfFeature') and a['navigation']['onlyIfFeature'] not in ids:
                errs.append(f'{fid}: admin navigation onlyIfFeature is unknown')
    for c, who in providers.items():
        if len(who) > 1: errs.append(f'capability "{c}" has several providers {who} (ambiguous)')
    for c, info in cat.items():
        if info['kind'] == 'concrete' and c not in providers: errs.append(f'capability "{c}" is in the catalog but no manifest provides it')
        for r in info.get('realizedBy', []):
            if r not in concrete: errs.append(f'capability "{c}" realizedBy unknown concrete capability "{r}"')
        if info['kind'] == 'abstract' and not info.get('realizedBy'): errs.append(f'abstract capability "{c}" needs realizedBy')
    for fid, (_, m) in ms.items():
        for c in m['consumes']:
            if c in concrete and c not in providers: errs.append(f'{fid}: consumes "{c}" but no manifest provides it')
    # Definition of Done: admin block and string keys (full coverage) for every feature outside the baseline
    exempt = set(json.load(open(DOD))['exempt']) if os.path.exists(DOD) else set()
    for fid in sorted(exempt - ids): errs.append(f'docs/feature-dod-baseline.json lists unknown feature "{fid}"')
    for fid, (_, m) in ms.items():
        ok = m['admin'].get('status') == 'declared' and m['strings'].get('status') == 'declared' and m['strings'].get('coverage') == 'full'
        if not ok and fid not in exempt:
            errs.append(f'{fid}: fails the Definition of Done (admin declared, strings declared with coverage full) and is not in the baseline')
        if ok and fid in exempt:
            errs.append(f'{fid}: meets the Definition of Done, remove it from docs/feature-dod-baseline.json')
    return errs


# ---- generators ----
def yq(s):
    return s if re.fullmatch(r'[A-Za-z_][A-Za-z0-9_]*', s) and s not in ('true', 'false', 'null', 'yes', 'no', 'on', 'off') else "'" + s.replace("'", "''") + "'"


def yaml_list(items, indent):
    if not items: return ' []'
    return '\n' + '\n'.join(' ' * indent + '- ' + yq(i) for i in items)


def render_yaml(m):
    L = ['# GENERATED from feature.manifest.json by tools/manifests.py --write. Do not edit by hand.',
         '# Module manifest - the machine-readable contract the platform\'s composition engine resolves builds from.',
         'module:', f'  id: {m["id"]}', f'  name: {m["name"]}', f'  version: {m["version"]}', '  schemaVersion: 1',
         f'  category: {m["category"]}', '']
    L.append('  dependencies:' + yaml_list(m['dependencies'], 4)); L.append('')
    L.append('  compatible_with:' + yaml_list(m['compatibleWith'], 4)); L.append('')
    L.append('  conflicts:' + yaml_list([c['id'] for c in m['conflicts']], 4)); L.append('')
    L.append('  provides:' + yaml_list(m['provides'], 4)); L.append('')
    L.append('  requires:' + yaml_list(m['consumes'], 4)); L.append('')
    L.append('  files:' + yaml_list(m['files'], 4)); L.append('')
    L.append('  # Declared configuration contract (standing rule 9).')
    L.append('  configuration:' + ('' if m['settings'] else ' {}'))
    for k, s in m['settings'].items():
        L.append(f'    {k}:')
        L.append('      options: [' + ', '.join(yq(o) for o in s['options']) + ']')
        L.append(f'      default: {yq(s["default"])}')
    return '\n'.join(L) + '\n'


def render_deps(ms, base):
    feats = {}
    for fid in base['order']:
        m = ms[fid][1]
        e = {'label': m['label'], 'group': m['group'],
             'requires': [{'id': r['id'], 'basis': r['basis'], 'why': r['why']} for r in m['requires'] if r['kind'] == 'feature'],
             'requires_any': [{'one_of': g['oneOf'], 'basis': g['basis'], 'why': g['why']} for g in m['requiresAny']],
             'suggests': [dict(r) for r in m['optionalWith']],
             'conflicts': [c['id'] for c in m['conflicts']],
             'customizable': list(m['settings'])}
        if 'note' in m: e['note'] = m['note']
        feats[fid] = e
    doc = {'schema': base['schema'], 'updated': base['updated'], 'semantics': base['semantics'],
           'features': feats, 'template_presets': base['template_presets'],
           'open_templates': base.get('open_templates', [])}
    return json.dumps(doc, indent=1, ensure_ascii=False)


def main():
    schema = json.load(open(SCHEMA)); caps = json.load(open(CAPS)); base = json.load(open(BASE))
    ms = load_manifests()
    errs = []
    if not ms: errs.append('no feature.manifest.json found')
    for fid, (p, m) in ms.items():
        e = []
        check(m, schema, schema, fid, e)
        errs += e
    cap_errs = []
    for cid, c in caps['capabilities'].items():
        if c.get('kind') not in ('concrete', 'abstract', 'dashboard') or not c.get('description'):
            cap_errs.append(f'capability "{cid}" needs kind concrete|abstract|dashboard and a description')
    errs += cap_errs
    if not errs:
        errs += semantic(ms, caps, base)
    if errs:
        for e in errs: print('FAIL:', e)
        sys.exit(1)
    want = {os.path.join(os.path.dirname(p), 'module.yaml'): render_yaml(m) for p, m in ms.values()}
    want[DEPS] = render_deps(ms, base)
    if '--write' in sys.argv:
        for p, t in want.items(): open(p, 'w').write(t)
        print('wrote', len(want), 'generated files')
        return
    bad = [os.path.relpath(p, ROOT) for p, t in want.items() if not os.path.exists(p) or open(p).read() != t]
    if bad:
        for b in bad: print('FAIL: generated file differs from its manifest (run tools/manifests.py --write):', b)
        sys.exit(1)
    declared = sum(1 for _, m in ms.values() if m['admin'].get('status') == 'declared')
    sfull = sum(1 for _, m in ms.values() if m['strings'].get('coverage') == 'full')
    print(f'manifests OK: {len(ms)} manifests, {len(caps["capabilities"])} capabilities, admin declared in {declared}, strings full in {sfull}, generated files in sync')


main()
