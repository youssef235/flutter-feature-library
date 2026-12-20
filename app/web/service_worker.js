// بَنّاء's service worker.
//
// Why this file exists at all: Flutter's generated worker caches the shell and
// answers a navigation from that cache, so for a window after every deploy a
// browser could boot yesterday's index.html against today's hashed bundle, and
// the result on screen was a white canvas with no error. That is the "white
// page after signing in" shape we chased on 20 Dec 2026.
//
// Three rules fix it:
//   1. install: take over at once (skipWaiting), never wait for every tab to
//      close.
//   2. activate: claim the open tabs and throw away every other بَنّاء cache,
//      so two builds are never both live.
//   3. fetch: the shell (a navigation, index.html, the bootstrap, the engine
//      entrypoint) always goes to the network first; the cache is only what
//      answers when the network does not. Everything else keeps its
//      content-hashed name, so it can come from the cache without risk.
//
// The cache name carries the build, so a new deploy starts from an empty cache
// instead of inheriting the old one.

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
      const keys = await caches.keys();
      await Promise.all(
        keys
          .filter((k) => k.startsWith('banna-') && k !== CACHE)
          .map((k) => caches.delete(k)),
      );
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

  const networkFirst = req.mode === 'navigate' || isShell(url);

  if (networkFirst) {
    event.respondWith(
      (async () => {
        try {
          const fresh = await fetch(req, { cache: 'no-store' });
          if (fresh && fresh.ok) {
            const cache = await caches.open(CACHE);
            cache.put(req, fresh.clone()).catch(() => {});
          }
          return fresh;
        } catch (e) {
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
    return;
  }

  event.respondWith(
    (async () => {
      const cached = await caches.match(req);
      if (cached) return cached;
      const fresh = await fetch(req);
      if (fresh && fresh.ok && fresh.type === 'basic') {
        const cache = await caches.open(CACHE);
        cache.put(req, fresh.clone()).catch(() => {});
      }
      return fresh;
    })(),
  );
});
