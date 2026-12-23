// بَنّاء's service worker.
//
// Why this file exists at all: Flutter's generated worker caches the shell and
// answers a navigation from that cache, so for a window after every deploy a
// browser could boot yesterday's index.html against today's hashed bundle, and
// the result on screen was a white canvas with no error. That is the "white
// page after signing in" shape we chased on 20 Dec 2026.
//
// On 21 Dec 2026 the same shape came back from this file: the cache name is
// `banna-<version>` and the version comes from `?v=` in index.html, which comes
// from `window.__BUILD`. The live index.html had no stamp, so every browser
// registered `?v=dev`, the cache name never changed between deploys, and the
// cache-first branch below answered with files from the previous build. A
// visitor who had been on the site before a deploy got a bundle that did not
// boot; a first-time visitor was fine. Clearing site data fixed it by hand.
//
// Four rules now, and the fourth is the one that makes the failure impossible
// rather than unlikely:
//   1. install: take over at once (skipWaiting), never wait for every tab to
//      close.
//   2. activate: claim the open tabs and throw away every other بَنّاء cache,
//      so two builds are never both live.
//   3. fetch: EVERY same-origin GET goes to the network first. The cache is
//      only what answers when the network does not. Nothing on this site works
//      offline (it is an API-backed app), so a cached first answer buys nothing
//      and can only ever be the stale one.
//   4. the cache name never decides what a visitor sees. Even with a constant
//      name, a stale cache cannot be served first, and `activate` deletes the
//      caches whose name is not the current build's — including `banna-dev`.

const VERSION = new URL(self.location.href).searchParams.get('v') || 'dev';
const CACHE = 'banna-' + VERSION;

const SHELL = ['/', '/index.html', '/flutter_bootstrap.js', '/manifest.json'];

function isShell(url) {
  const p = url.pathname;
  return (
    p === '/' ||
    p.endsWith('/index.html') ||
    p.endsWith('/flutter_bootstrap.js') ||
    /\/main\.dart(\.[0-9a-f]+)?\.js$/.test(p)
  );
}

self.addEventListener('install', (event) => {
  event.waitUntil(
    (async () => {
      const cache = await caches.open(CACHE);
      await Promise.all(
        SHELL.map((u) =>
          cache.add(new Request(u, { cache: 'reload' })).catch(() => {}),
        ),
      );
      await self.skipWaiting();
    })(),
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      // Every بَنّاء cache that is not this build's goes, whatever it is
      // called. A browser that still carries `banna-dev` from before the stamp
      // existed is cleaned here, without the visitor doing anything.
      const keys = await caches.keys();
      await Promise.all(
        keys
          .filter((k) => k.startsWith('banna-') && k !== CACHE)
          .map((k) => caches.delete(k)),
      );
      // A visitor who was here before 21 Dec 2026 still carries Flutter's
      // generated `flutter_service_worker.js`. That is a DIFFERENT registration
      // at a different script URL, so registering this file never replaced it,
      // and while it controls a tab it answers a navigation with the previous
      // build's index.html (stale-while-revalidate): the dead screen we chased
      // on 23 Dec. Deleting the caches is not enough, the registration itself
      // has to go, or it can take the next navigation back.
      try {
        const regs = await navigator.serviceWorker.getRegistrations();
        await Promise.all(
          regs
            .filter((r) => {
              const reg = r.active || r.waiting || r.installing;
              const url = (reg && reg.scriptURL) || '';
              // No URL means the worker is not attached yet: not foreign, and
              // not ours to remove.
              return !!url && url.indexOf('/service_worker.js') === -1;
            })
            .map((r) => r.unregister()),
        );
      } catch (e) {
        // getRegistrations is not in every engine; the caches above still went.
      }
      await self.clients.claim();
    })(),
  );
});

self.addEventListener('fetch', (event) => {
  const req = event.request;
  if (req.method !== 'GET') return;

  let url;
  try {
    url = new URL(req.url);
  } catch (e) {
    return;
  }
  if (url.origin !== self.location.origin) return;

  // The shell bypasses the HTTP cache as well: a navigation must see today's
  // index.html, not the one the browser kept.
  const options = req.mode === 'navigate' || isShell(url) ? { cache: 'no-store' } : undefined;

  event.respondWith(
    (async () => {
      try {
        const fresh = await fetch(req, options);
        if (fresh && fresh.ok && fresh.type === 'basic') {
          const cache = await caches.open(CACHE);
          cache.put(req, fresh.clone()).catch(() => {});
        }
        return fresh;
      } catch (e) {
        // Network gone: the cache is the only thing left, and a slightly old
        // page beats no page.
        const cached = await caches.match(req);
        if (cached) return cached;
        if (req.mode === 'navigate') {
          const index = await caches.match('/index.html');
          if (index) return index;
        }
        throw e;
      }
    })(),
  );
});
