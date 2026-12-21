// Does www.benaa.site actually boot?
//
// A 200 on main.dart.js proves nothing. On 21 Dec 2026 every file answered 200,
// main.dart.js was the full 5.6 MB, and the page sat on the splash: a service
// worker cache had answered with the previous build's files. The only honest
// check is a real browser in a clean context, waiting for the app to draw.
//
// Run by .github/workflows/live-boot-check.yml after every push to main.
//
//   node tools/live_boot_check.mjs [site]
//
// Exit 0: the shell is stamped and the app drew a screen.
// Exit 1: it did not, with the screenshot and the console errors printed.

import { chromium } from 'playwright';
import { writeFileSync } from 'node:fs';

const SITE = process.argv[2] || 'https://www.benaa.site/';
const SHOT = process.env.SHOT_PATH || 'live-boot-failure.png';

const problems = [];
const notes = [];

function fail(message) {
  problems.push(message);
}

const browser = await chromium.launch();
const context = await browser.newContext({
  // Nothing from an earlier run: the point is what a visitor gets today.
  viewport: { width: 1280, height: 900 },
  locale: 'ar-EG',
});
const page = await context.newPage();
const consoleErrors = [];
page.on('console', (m) => {
  if (m.type() === 'error') consoleErrors.push(m.text().slice(0, 400));
});
page.on('pageerror', (e) => consoleErrors.push(`pageerror: ${String(e).slice(0, 400)}`));

try {
  // 1. The shell must name the build, or at least carry the fallback that does.
  const index = await (await context.request.get(new URL('/index.html', SITE).href)).text();
  if (!index.includes("navigator.serviceWorker.register('/service_worker.js")) {
    fail('index.html does not register our service worker');
  }
  const stamped = /__BUILD='[^']+'/.test(index);
  const fallback = index.includes("r.headers.get('etag')");
  if (!stamped && !fallback) {
    fail('index.html carries neither window.__BUILD nor the ETag fallback: the service worker cache name cannot follow the build');
  }
  notes.push(stamped ? 'shell is stamped with a build id' : 'shell has no build stamp, using the ETag fallback');

  // 2. version.txt is what tools/deploy_pages.sh writes. Cloudflare's own build
  //    does not write it yet, so this is a note, not a failure, until the deploy
  //    path changes.
  const versionRes = await context.request.get(new URL('/version.txt', SITE).href);
  const versionBody = (await versionRes.text()).slice(0, 200);
  const expected = (process.env.EXPECT_COMMIT || '').slice(0, 7);
  const liveVersion = versionBody.trim();
  if (liveVersion.startsWith('<!DOCTYPE html') || liveVersion.startsWith('<html')) {
    notes.push('version.txt is the SPA fallback: this deploy did not come from tools/deploy_pages.sh (known open item)');
  } else if (expected && !liveVersion.startsWith(expected)) {
    // 21 Dec 2026: the live version.txt said 9d769fe, a commit from six days
    // earlier, while the bundle being served was today's. A version file that
    // does not follow the deploy is worse than none: it names the wrong build.
    notes.push(`version.txt is STALE: it says ${liveVersion.slice(0, 20)}, the deploy under test is ${expected}`);
  } else {
    notes.push(`version.txt says ${liveVersion.slice(0, 40)}`);
  }

  // 3. Boot it for real.
  await page.goto(SITE, { waitUntil: 'load', timeout: 60000 });
  // Flutter's canvas host reports as hidden to Playwright's visibility check
  // (it has no text), so wait for it to exist and measure it ourselves.
  await page.waitForSelector('flt-glass-pane', { state: 'attached', timeout: 45000 });
  await page.waitForTimeout(2500);

  const size = await page.evaluate(() => {
    const view = document.querySelector('flutter-view') || document.querySelector('flt-glass-pane');
    if (!view) return { w: 0, h: 0 };
    const r = view.getBoundingClientRect();
    return { w: Math.round(r.width), h: Math.round(r.height) };
  });
  if (size.w < 100 || size.h < 100) fail(`the Flutter view is ${size.w}x${size.h}, so nothing was drawn`);

  // Flutter web keeps its accessibility tree off until its own placeholder is
  // clicked. That click is the difference between "the engine started" (the
  // broken page on 21 Dec got this far) and "a screen was drawn".
  const placeholder = await page.evaluate(() => {
    const el = document.querySelector('flt-semantics-placeholder');
    if (!el) return 'no placeholder';
    el.click();
    return el.getAttribute('aria-label') || 'clicked';
  });
  await page.waitForTimeout(2500);

  const ax = await page.accessibility.snapshot({ interestingOnly: true }).catch(() => null);
  const names = [];
  (function walk(node) {
    if (!node) return;
    if (node.name && String(node.name).trim()) names.push(String(node.name).trim());
    for (const child of node.children || []) walk(child);
  })(ax);
  const text = (await page.evaluate(() => document.body.innerText || '')).trim();
  const route = await page.evaluate(() => location.hash);

  if (!route || route === '#') fail('the app never routed: the address has no #/screen after boot');
  if (names.length < 6 || text.length < 40) {
    fail(`the app drew nothing readable: ${names.length} named accessibility nodes, ${text.length} characters of text (route ${route || 'none'})`);
  }
  notes.push(`booted: view ${size.w}x${size.h}, route ${route}, ${names.length} named nodes, first: ${names.slice(0, 3).join(' | ')}`);
  notes.push(`accessibility placeholder: ${placeholder}`);
} catch (e) {
  fail(`boot threw: ${String(e).slice(0, 500)}`);
}

if (problems.length) {
  await page.screenshot({ path: SHOT, fullPage: true }).catch(() => {});
  console.log('## Live boot check: FAILED');
  for (const p of problems) console.log(`- ${p}`);
  for (const n of notes) console.log(`- note: ${n}`);
  if (consoleErrors.length) {
    console.log('### console errors');
    for (const c of consoleErrors.slice(0, 15)) console.log(`- ${c}`);
  }
  console.log(`screenshot: ${SHOT}`);
  await browser.close();
  process.exit(1);
}

console.log('## Live boot check: OK');
for (const n of notes) console.log(`- ${n}`);
await browser.close();
