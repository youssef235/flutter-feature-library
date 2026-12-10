/**
 * The site's only server-side piece: a same-origin door to the app's API.
 *
 * The platform API answers only the origins it knows, so the browser never
 * calls it directly. This worker does what the app does — opens one app
 * session through `/api/v1/app-auth/{appId}` and sends its token as a bearer —
 * and hands the browser the same JSON the app receives. The token stays on the
 * server; the page never holds it.
 *
 * Everything that is not `/api/*` is the exported site itself.
 */

const DEFAULT_API_BASE = 'https://binaa-api-proxy.ynader2017.workers.dev';
const DEFAULT_APP_ID = 'tpl-store';

let session = { token: null, expiresAt: 0 };

function jwtExpiry(token) {
  try {
    const payload = token.split('.')[1];
    const json = JSON.parse(atob(payload.replace(/-/g, '+').replace(/_/g, '/')));
    return typeof json.exp === 'number' ? json.exp * 1000 : Date.now() + 60_000;
  } catch {
    return Date.now() + 60_000;
  }
}

async function appToken(apiBase, appId) {
  const now = Date.now();
  if (session.token && session.expiresAt - 60_000 > now) return session.token;

  const response = await fetch(`${apiBase}/api/v1/app-auth/${encodeURIComponent(appId)}/preview`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
    body: '{}',
  });
  if (!response.ok) throw new Error(`app-auth failed with ${response.status}`);

  const body = await response.json();
  session = { token: body.token, expiresAt: jwtExpiry(body.token) };
  return session.token;
}

async function proxy(request, env, url) {
  const apiBase = (env.BANNA_API_BASE_URL || DEFAULT_API_BASE).replace(/\/+$/, '');
  const appId = env.BANNA_APP_ID || DEFAULT_APP_ID;
  const target = `${apiBase}/api/v1${url.pathname.slice('/api'.length)}${url.search}`;

  try {
    const token = await appToken(apiBase, appId);
    const upstream = await fetch(target, {
      method: 'GET',
      headers: { Accept: 'application/json', Authorization: `Bearer ${token}` },
    });
    const body = await upstream.text();
    return new Response(body, {
      status: upstream.status,
      headers: {
        'Content-Type': upstream.headers.get('Content-Type') || 'application/json; charset=utf-8',
        'Cache-Control': 'no-store',
      },
    });
  } catch (error) {
    return new Response(JSON.stringify({ message: 'الخدمة غير متاحة حالياً' }), {
      status: 502,
      headers: { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store' },
    });
  }
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname === '/api' || url.pathname.startsWith('/api/')) {
      return proxy(request, env, url);
    }
    return env.ASSETS.fetch(request);
  },
};
