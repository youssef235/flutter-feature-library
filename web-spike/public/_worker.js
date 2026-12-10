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

/**
 * The visitor's own session, kept in one httpOnly cookie.
 *
 * Signing in exchanges the visitor's email and password for an app token; the
 * token lives in the cookie and never in the page. Every `/api/*` call uses it
 * when it is there, so the cart, the profile and the addresses are that
 * person's. With no cookie the site falls back to the app's preview session,
 * which is what lets a visitor browse before signing in.
 */
const SESSION_COOKIE = 'banna_app_session';
const SESSION_MAX_AGE = 60 * 60 * 24 * 30;

function readSession(request) {
  const header = request.headers.get('Cookie') || '';
  const found = header
    .split(';')
    .map((part) => part.trim())
    .find((part) => part.startsWith(`${SESSION_COOKIE}=`));
  if (!found) return null;
  try {
    const raw = decodeURIComponent(found.slice(SESSION_COOKIE.length + 1));
    const parsed = JSON.parse(atob(raw.replace(/-/g, '+').replace(/_/g, '/')));
    return parsed && parsed.token ? parsed : null;
  } catch {
    return null;
  }
}

function sessionCookie(session) {
  if (!session) {
    return `${SESSION_COOKIE}=; Path=/; HttpOnly; Secure; SameSite=Lax; Max-Age=0`;
  }
  const raw = btoa(JSON.stringify(session)).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
  return `${SESSION_COOKIE}=${encodeURIComponent(raw)}; Path=/; HttpOnly; Secure; SameSite=Lax; Max-Age=${SESSION_MAX_AGE}`;
}

/** What the page is allowed to know about the session: never the token. */
function sessionView(session) {
  if (!session) return { signedIn: false, userId: null, email: null, displayName: null };
  return {
    signedIn: true,
    userId: session.userId ?? null,
    email: session.email ?? null,
    displayName: session.displayName ?? null,
  };
}

/** POST /api/app-auth/login and /register: the app answers, we keep the token. */
async function authenticate(request, env, url) {
  const apiBase = (env.BANNA_API_BASE_URL || DEFAULT_API_BASE).replace(/\/+$/, '');
  const appId = env.BANNA_APP_ID || DEFAULT_APP_ID;
  const action = url.pathname.endsWith('/register') ? 'register' : 'login';
  try {
    const upstream = await fetch(`${v1(apiBase)}/app-auth/${encodeURIComponent(appId)}/${action}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
      body: await request.text(),
    });
    const body = await upstream.text();
    if (!upstream.ok) {
      return new Response(body, {
        status: upstream.status,
        headers: { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store' },
      });
    }
    const answer = JSON.parse(body);
    const session = {
      token: answer.token,
      userId: answer.userId,
      email: answer.email ?? null,
      displayName: answer.displayName ?? null,
    };
    return new Response(JSON.stringify(sessionView(session)), {
      status: 200,
      headers: {
        'Content-Type': 'application/json; charset=utf-8',
        'Cache-Control': 'no-store',
        'Set-Cookie': sessionCookie(session),
      },
    });
  } catch {
    return new Response(JSON.stringify({ message: 'الخدمة غير متاحة حالياً' }), {
      status: 502,
      headers: { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store' },
    });
  }
}

async function proxy(request, env, url) {
  const apiBase = (env.BANNA_API_BASE_URL || DEFAULT_API_BASE).replace(/\/+$/, '');
  const appId = env.BANNA_APP_ID || DEFAULT_APP_ID;

  try {
    const own = readSession(request);
    const { token, userId } = own ?? (await appSession(apiBase, appId));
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
    if (url.pathname === '/api/session') {
      return new Response(JSON.stringify(sessionView(readSession(request))), {
        status: 200,
        headers: { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store' },
      });
    }
    if (url.pathname === '/api/app-auth/login' || url.pathname === '/api/app-auth/register') {
      return authenticate(request, env, url);
    }
    if (url.pathname === '/api/app-auth/logout') {
      return new Response(JSON.stringify({ ok: true }), {
        status: 200,
        headers: {
          'Content-Type': 'application/json; charset=utf-8',
          'Cache-Control': 'no-store',
          'Set-Cookie': sessionCookie(null),
        },
      });
    }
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
