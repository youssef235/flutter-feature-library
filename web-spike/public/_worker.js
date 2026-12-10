/**
 * The site's only server-side piece: a same-origin door to the app's API.
 *
 * The platform API answers only the origins it knows, so the browser never
 * calls it directly. This worker does what the app does — opens one app
 * session through `/api/v1/app-auth/{appId}` and sends its token as a bearer —
 * and hands the browser the same JSON the app receives. The token and the app
 * user's id stay on the server; the page never holds either.
 *
 * `/api/store-cart/me/...` is rewritten to the signed-in app user's own cart,
 * so the browser asks for "my cart" and never names a user id.
 *
 * Everything that is not `/api/*` is the exported site itself.
 */

const DEFAULT_API_BASE = 'https://binaa-api-proxy.ynader2017.workers.dev';
const DEFAULT_APP_ID = 'tpl-store';

/** The manifest's API root, always ending at /api/v1. */
function v1(base) {
  const trimmed = String(base).replace(/\/+$/, '');
  return /\/api\/v1$/.test(trimmed) ? trimmed : `${trimmed}/api/v1`;
}

let session = { token: null, userId: null, expiresAt: 0 };

function jwtExpiry(token) {
  try {
    const payload = token.split('.')[1];
    const json = JSON.parse(atob(payload.replace(/-/g, '+').replace(/_/g, '/')));
    return typeof json.exp === 'number' ? json.exp * 1000 : Date.now() + 60_000;
  } catch {
    return Date.now() + 60_000;
  }
}

async function appSession(apiBase, appId) {
  const now = Date.now();
  if (session.token && session.expiresAt - 60_000 > now) return session;

  const response = await fetch(`${v1(apiBase)}/app-auth/${encodeURIComponent(appId)}/preview`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
    body: '{}',
  });
  if (!response.ok) throw new Error(`app-auth failed with ${response.status}`);

  const body = await response.json();
  session = { token: body.token, userId: body.userId, expiresAt: jwtExpiry(body.token) };
  return session;
}

function targetPath(pathname, userId) {
  const rest = pathname.slice('/api'.length);
  if (rest === '/store-cart/me' || rest.startsWith('/store-cart/me/')) {
    return `/store-cart/${encodeURIComponent(userId)}${rest.slice('/store-cart/me'.length)}`;
  }
  if (rest === '/addresses/me' || rest.startsWith('/addresses/me/')) {
    return `/addresses/${encodeURIComponent(userId)}${rest.slice('/addresses/me'.length)}`;
  }
  if (rest === '/payments/me' || rest.startsWith('/payments/me/')) {
    return `/payments/${encodeURIComponent(userId)}${rest.slice('/payments/me'.length)}`;
  }
  return rest;
}

async function proxy(request, env, url) {
  const apiBase = (env.BANNA_API_BASE_URL || DEFAULT_API_BASE).replace(/\/+$/, '');
  const appId = env.BANNA_APP_ID || DEFAULT_APP_ID;

  try {
    const { token, userId } = await appSession(apiBase, appId);
    const body = request.method === 'GET' || request.method === 'HEAD' ? undefined : await request.text();

    const upstream = await fetch(`${v1(apiBase)}${targetPath(url.pathname, userId)}${url.search}`, {
      method: request.method,
      headers: {
        Accept: 'application/json',
        'Content-Type': 'application/json',
        Authorization: `Bearer ${token}`,
      },
      body,
    });

    return new Response(await upstream.text(), {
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

/**
 * Pages the build could not have written: a product or a category added after
 * the last build. The site is static, so those addresses have no file; they are
 * served the runtime page, which reads the id from the address and asks the
 * API. Nothing is rebuilt and nothing is redeployed.
 */
const RUNTIME_PAGES = [
  { match: /^\/product\/[^/]+\/?$/, asset: '/product/view/' },
  { match: /^\/category\/[^/]+\/?$/, asset: '/category/view/' },
];

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname === '/api' || url.pathname.startsWith('/api/')) {
      return proxy(request, env, url);
    }
    const response = await env.ASSETS.fetch(request);
    if (response.status === 404) {
      const runtime = RUNTIME_PAGES.find((page) => page.match.test(url.pathname));
      if (runtime) {
        return env.ASSETS.fetch(new Request(new URL(runtime.asset, url.origin), request));
      }
    }
    return response;
  },
};
