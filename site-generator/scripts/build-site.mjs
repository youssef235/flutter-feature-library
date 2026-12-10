#!/usr/bin/env node
/**
 * Build one site from one manifest.
 *
 *   node scripts/build-site.mjs --manifest manifests/tpl-store.json --out dist/tpl-store
 *
 * The manifest is the platform's (`docs/contracts/site-manifest.md`): schema
 * version, app id, the selected components with the catalog's entries, the
 * effective theme, the palette, the site domain, the API root and the hash the
 * server computed. This script, in order: validates that manifest, verifies its
 * hash, assembles a Next app that contains only the routes the selected
 * components own, hands that app the manifest, runs the production build, writes
 * `binaa-manifest.json` at the root of the output, and copies the output where
 * you asked for it.
 *
 * No step needs a person, and no step needs the app's API to be awake: with no
 * API answer the build goes out with no baked catalogue and every page fills
 * itself from the API in the browser.
 */

import { createHash } from 'node:crypto';
import { cp, mkdir, readFile, rm, symlink, writeFile, readdir } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const HEX = /^#[0-9a-fA-F]{6}$/;

function fail(message) {
  console.error(`build-site: ${message}`);
  process.exit(1);
}

function parseArgs(argv) {
  const args = { work: '.site-build', catalog: 'live', keepWork: false, basePath: '' };
  for (let i = 0; i < argv.length; i += 1) {
    const flag = argv[i];
    const value = () => {
      const next = argv[i + 1];
      if (next === undefined || next.startsWith('--')) fail(`${flag} needs a value`);
      i += 1;
      return next;
    };
    if (flag === '--manifest') args.manifest = value();
    else if (flag === '--out') args.out = value();
    else if (flag === '--work') args.work = value();
    else if (flag === '--catalog') args.catalog = value();
    else if (flag === '--base-path') args.basePath = value();
    else if (flag === '--keep-work') args.keepWork = true;
    else if (flag === '--json') args.json = true;
    else fail(`unknown argument ${flag}`);
  }
  if (!args.manifest) fail('--manifest is required');
  if (!args.out) fail('--out is required');
  if (!['live', 'fixture', 'none'].includes(args.catalog)) fail('--catalog is live, fixture or none');
  return args;
}

/** Stable JSON: keys sorted at every level, arrays in order. The hash's rule. */
function canonical(value) {
  if (Array.isArray(value)) return `[${value.map(canonical).join(',')}]`;
  if (value && typeof value === 'object') {
    return `{${Object.keys(value)
      .sort()
      .map((key) => `${JSON.stringify(key)}:${canonical(value[key])}`)
      .join(',')}}`;
  }
  return JSON.stringify(value);
}

const sha256 = (value) => createHash('sha256').update(canonical(value)).digest('hex');

async function main() {
  const args = parseArgs(process.argv.slice(2));
  const manifestPath = path.resolve(root, args.manifest);
  if (!existsSync(manifestPath)) fail(`manifest not found: ${args.manifest}`);

  const raw = JSON.parse(await readFile(manifestPath, 'utf8'));
  const catalogue = JSON.parse(await readFile(path.join(root, 'manifests', 'site-components.json'), 'utf8'));
  const template = typeof raw.template === 'string' && raw.template !== '' ? raw.template : 'store';
  const templateComponents = catalogue.templates?.[template];
  if (!templateComponents) {
    fail(`manifest.template is "${template}"; this generator knows ${Object.keys(catalogue.templates ?? {}).join(', ')}`);
  }
  // A site's component ids are the ones its own template carries, plus the
  // shared components any app may select on top of its preset. An app may also
  // select a feature from another group (the QA app is a store that books), so
  // every group's ids are known; the app's own template wins on a clash.
  const known = new Map();
  for (const entry of templateComponents) known.set(entry.id, { ...entry, group: template });
  for (const [group, entries] of Object.entries(catalogue.templates ?? {})) {
    if (group === template) continue;
    for (const entry of entries) {
      if (!known.has(entry.id)) known.set(entry.id, { ...entry, group });
    }
  }
  for (const id of catalogue.shared ?? []) {
    if (!known.has(id)) {
      const extra = (catalogue.sharedComponents ?? []).find((entry) => entry.id === id) ?? {};
      known.set(id, { id, built: extra.built ?? false, requires: extra.requires ?? ['auth'], routes: extra.routes ?? [], owns: extra.owns ?? [] });
    }
  }

  // --- validation: everything the build depends on, checked before it starts
  if (raw.schemaVersion !== 1) fail(`manifest.schemaVersion is ${JSON.stringify(raw.schemaVersion)}, this generator reads 1`);
  if (typeof raw.appId !== 'string' || raw.appId.trim() === '') fail('manifest.appId must be a non-empty string');
  if (!Array.isArray(raw.components)) fail('manifest.components must be an array');
  const apiBaseUrl = raw.api?.baseUrl;
  if (typeof apiBaseUrl !== 'string' || !/^https?:\/\//.test(apiBaseUrl)) {
    fail('manifest.api.baseUrl must be an http(s) URL: the site calls the app through it');
  }
  const palette = raw.palette;
  if (!palette || typeof palette !== 'object') fail('manifest.palette must be an object with background, text and accent');
  for (const key of ['background', 'text', 'accent']) {
    if (!HEX.test(String(palette[key] ?? ''))) fail(`manifest.palette.${key} must be a #rrggbb colour, got ${JSON.stringify(palette[key])}`);
  }
  if (raw.site?.domain !== undefined && raw.site?.domain !== null && typeof raw.site.domain !== 'string') {
    fail('manifest.site.domain must be a string or null');
  }

  const components = raw.components.map((entry) => {
    const id = typeof entry === 'string' ? entry : entry?.id;
    if (typeof id !== 'string' || id === '') fail('every component entry needs an id');
    const entryKnown = known.get(id);
    if (!entryKnown) {
      fail(`unknown component "${id}" for template "${template}"; that template's catalog is ${[...known.keys()].join(', ')}`);
    }
    return {
      id,
      label: entry?.label ?? entryKnown.label,
      group: entry?.group ?? entryKnown.group,
      requires: entry?.requires ?? entryKnown.requires ?? [],
      suggests: entry?.suggests ?? entryKnown.suggests ?? [],
      customizable: entry?.customizable ?? entryKnown.customizable ?? [],
    };
  });

  // A component with no website surface is not a missing page: the catalogue
  // records why (a route no app token may use, a feature that is not part of a
  // site), and the build skips it and says so. Failing loudly is for a component
  // that should have a page and does not.
  const offWebsite = components.filter((entry) => known.get(entry.id)?.website === false);
  const skipped = offWebsite.map((entry) => ({
    id: entry.id,
    reason: known.get(entry.id)?.reason ?? 'no website surface',
  }));
  const components_kept = components.filter((entry) => !offWebsite.includes(entry));
  const unbuilt = components_kept.filter((entry) => known.get(entry.id)?.built === false);
  if (unbuilt.length > 0) {
    fail(
      `the manifest selects ${unbuilt.map((entry) => entry.id).join(', ')}, which ${unbuilt.length === 1 ? 'is' : 'are'} in the catalog but not built by this generator yet. Refusing to build a site that would be missing ${unbuilt.length === 1 ? 'that feature' : 'those features'}.`,
    );
  }

  const ids = new Set(components_kept.map((entry) => entry.id));
  for (const component of components_kept) {
    for (const required of component.requires) {
      if (!ids.has(required)) fail(`component "${component.id}" requires "${required}", which the manifest does not select`);
    }
  }

  // --- the hash the site will serve, and whether we can prove we built from it
  const { manifestHash, ...withoutHash } = raw;
  const computedHash = `sha256:${sha256(withoutHash)}`;
  const hashVerified = typeof manifestHash === 'string' ? manifestHash === computedHash : null;
  const hash = typeof manifestHash === 'string' ? manifestHash : computedHash;

  // --- the manifest this app is handed: the platform's, plus where its routes sit
  const manifest = {
    ...withoutHash,
    components: components_kept,
    palette: {
      name: palette.name ?? 'site',
      background: palette.background,
      text: palette.text,
      accent: palette.accent,
      source: palette.source ?? 'default',
    },
    site: {
      domain: raw.site?.domain ?? null,
      verified: raw.site?.verified === true,
      ...(raw.site?.reason ? { reason: raw.site.reason } : {}),
      basePath: args.basePath === '/' ? '' : args.basePath.replace(/\/+$/, ''),
      designs: false,
    },
    api: {
      baseUrl: apiBaseUrl,
      appConfig: raw.api?.appConfig ?? '/app-config/{appId}',
    },
  };

  // --- does this app serve an anonymous session? A template app does; a real
  // app does not, and then a build cannot read the catalogue at all. The build
  // still succeeds: no catalogue is baked and every page fills at runtime.
  let catalogMode = args.catalog;
  if (catalogMode === 'live') {
    const v1 = apiBaseUrl.replace(/\/+$/, '');
    const root = /\/api\/v1$/.test(v1) ? v1 : `${v1}/api/v1`;
    let anon = false;
    try {
      const probe = await fetch(`${root}/app-auth/${encodeURIComponent(manifest.appId)}/preview`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
        body: '{}',
      });
      anon = probe.ok;
    } catch {
      anon = false;
    }
    if (!anon) {
      catalogMode = 'none';
      console.log('build-site: this app serves no anonymous session; no catalogue baked, pages fill at runtime');
    }
  }

  // --- routes: only what the selected components own
  const routes = [];
  const absent = [];
  for (const entry of known.values()) {
    if (ids.has(entry.id)) routes.push(...entry.routes.map((route) => ({ route, component: entry.id })));
  }
  // "Absent" is about this app's own template: the pages a visitor of this kind
  // of app would look for and not find.
  for (const entry of templateComponents) {
    if (!ids.has(entry.id)) absent.push(...(entry.owns ?? []).map((url) => ({ url, component: entry.id })));
  }
  // With no catalogue at build time there is nothing to prerender a detail page
  // from, so those two routes are left to the runtime pages the worker serves.
  const built = catalogMode === 'none' ? routes.filter((entry) => !entry.route.includes('[')) : routes;
  const hasHome = built.some((entry) => entry.route === 'page.tsx');

  // --- stage a Next app
  const work = path.resolve(root, args.work);
  const out = path.resolve(root, args.out);
  await rm(work, { recursive: true, force: true });
  await mkdir(path.join(work, 'src', 'app'), { recursive: true });

  for (const dir of ['features', 'design', 'lib', 'components', 'data']) {
    const from = path.join(root, 'src', dir);
    if (existsSync(from)) await cp(from, path.join(work, 'src', dir), { recursive: true });
  }
  await cp(path.join(root, 'src', 'app', 'globals.css'), path.join(work, 'src', 'app', 'globals.css'));
  await writeFile(
    path.join(work, 'src', 'lib', 'site-manifest.generated.json'),
    `${JSON.stringify(manifest, null, 2)}\n`,
  );

  const templateDir = existsSync(path.join(root, 'site-template', template, 'app'))
    ? path.join(root, 'site-template', template, 'app')
    : path.join(root, 'site-template', 'app');
  for (const always of ['layout.tsx', 'not-found.tsx', 'not-found.module.css']) {
    // The chrome files are the site's, not one template's: a template's own
    // directory only carries the pages that differ.
    const from = existsSync(path.join(templateDir, always))
      ? path.join(templateDir, always)
      : path.join(root, 'site-template', 'app', always);
    await cp(from, path.join(work, 'src', 'app', always));
  }
  for (const { route } of built) {
    const target = path.join(work, 'src', 'app', route);
    await mkdir(path.dirname(target), { recursive: true });
    // A template's own directory holds the pages that differ; everything else
    // (sign-in, account, the not-found page) is the site's, shared by all.
    const from = existsSync(path.join(templateDir, route))
      ? path.join(templateDir, route)
      : path.join(root, 'site-template', 'app', route);
    if (!existsSync(from)) fail(`component route ${route} has no page in site-template`);
    await cp(from, target);
  }
  if (!hasHome) {
    await cp(path.join(templateDir, '_home-without-catalog.tsx'), path.join(work, 'src', 'app', 'page.tsx'));
  }

  await cp(path.join(root, 'tsconfig.json'), path.join(work, 'tsconfig.json'));
  // One prerender worker: the API caps concurrent site requests per app, and a
  // build that rendered every page at once would be the thing that hit the cap.
  await writeFile(
    path.join(work, 'next.config.mjs'),
    `/** @type {import('next').NextConfig} */
const nextConfig = {
  output: 'export',
  trailingSlash: true,
  images: { unoptimized: true },
  experimental: { cpus: 1, workerThreads: false },
};

export default nextConfig;
`,
  );
  const pkg = JSON.parse(await readFile(path.join(root, 'package.json'), 'utf8'));
  pkg.name = `site-${manifest.appId}`;
  delete pkg.scripts.typecheck;
  await writeFile(path.join(work, 'package.json'), `${JSON.stringify(pkg, null, 2)}\n`);
  await symlink(path.join(root, 'node_modules'), path.join(work, 'node_modules'), 'dir');

  // --- the site's worker: this site's app id and API root, baked in
  await mkdir(path.join(work, 'public'), { recursive: true });
  // The faces ship with the site: no build and no visitor ever reaches Google.
  await cp(path.join(root, 'public', 'fonts'), path.join(work, 'public', 'fonts'), { recursive: true });
  const worker = await readFile(path.join(root, 'public', '_worker.js'), 'utf8');
  const withApp = worker
    .replace(/const DEFAULT_API_BASE = '[^']*';/, `const DEFAULT_API_BASE = '${apiBaseUrl}';`)
    .replace(/const DEFAULT_APP_ID = '[^']*';/, `const DEFAULT_APP_ID = '${manifest.appId}';`);
  if (!withApp.includes('const DEFAULT_APP_ID =') || !withApp.includes('const DEFAULT_API_BASE =')) {
    fail('could not bake the app id and API root into public/_worker.js');
  }
  await writeFile(path.join(work, 'public', '_worker.js'), withApp);

  // --- build
  const nextBin = path.join(root, 'node_modules', '.bin', 'next');
  if (!existsSync(nextBin)) fail('next is not installed in this repo; run npm install first');
  const env = {
    ...process.env,
    BANNA_CATALOG: catalogMode,
    BANNA_APP_ID: manifest.appId,
    BANNA_API_BASE_URL: apiBaseUrl,
    NEXT_TELEMETRY_DISABLED: '1',
  };
  console.log(`build-site: ${manifest.appId} -> ${routes.length} route files, catalog=${args.catalog}, hash ${hash.slice(0, 19)}…`);
  const build = spawnSync(nextBin, ['build'], { cwd: work, env, stdio: 'inherit' });
  if (build.status !== 0) fail(`next build failed with status ${build.status}; the staged app is at ${args.work}`);

  const builtOut = path.join(work, 'out');
  if (!existsSync(builtOut)) fail('next build produced no out/ directory');

  // --- binaa-manifest.json, at the root of the site, written at build time
  const builtAt = new Date().toISOString();
  await writeFile(
    path.join(builtOut, 'binaa-manifest.json'),
    `${JSON.stringify({ hash, builtAt, appId: manifest.appId }, null, 2)}\n`,
  );

  await rm(out, { recursive: true, force: true });
  await mkdir(path.dirname(out), { recursive: true });
  await cp(builtOut, out, { recursive: true });

  async function countHtml(dir) {
    let total = 0;
    for (const entry of await readdir(dir, { withFileTypes: true })) {
      const full = path.join(dir, entry.name);
      if (entry.isDirectory()) total += await countHtml(full);
      else if (entry.name.endsWith('.html')) total += 1;
    }
    return total;
  }
  const htmlPages = await countHtml(out);

  const summary = {
    appId: manifest.appId,
    hash,
    hashVerified,
    builtAt,
    out: path.relative(root, out) || '.',
    palette: manifest.palette.name,
    components: manifest.components.map((entry) => entry.id),
    routeFiles: built.map((entry) => entry.route),
    runtimeOnlyRoutes: routes.filter((entry) => !built.includes(entry)).map((entry) => entry.route),
    absentRoutes: absent,
    skippedComponents: skipped,
    htmlPages,
    catalog: catalogMode,
  };

  if (!args.keepWork) await rm(work, { recursive: true, force: true });

  if (args.json) {
    console.log(JSON.stringify(summary, null, 2));
    return;
  }
  console.log('');
  console.log(`site       ${manifest.appId}  palette ${summary.palette}  catalog ${catalogMode}`);
  console.log(`components ${summary.components.join(', ') || '(none)'}`);
  console.log(`routes     ${summary.routeFiles.join(', ') || '(home only)'}`);
  if (skipped.length > 0) {
    console.log(`skipped    ${skipped.map((entry) => `${entry.id} (${entry.reason})`).join(', ')} - no website surface, nothing built for ${skipped.length === 1 ? 'it' : 'them'}`);
  }
  if (summary.runtimeOnlyRoutes.length > 0) {
    console.log(`runtime    ${summary.runtimeOnlyRoutes.join(', ')} (no prerender: no catalogue at build time)`);
  }
  console.log(`absent     ${absent.map((entry) => `${entry.url} (${entry.component})`).join(', ') || '(nothing)'}`);
  console.log(`hash       ${hash}${hashVerified === null ? '  (computed here: the manifest carried none)' : hashVerified ? '  (verified against the manifest)' : '  (DOES NOT MATCH the manifest it was given)'}`);
  console.log(`builtAt    ${builtAt}`);
  console.log(`output     ${summary.out}  (${htmlPages} html pages)`);
}

main().catch((error) => fail(error.stack ?? String(error)));
