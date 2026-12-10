var __defProp = Object.defineProperty;
var __name = (target, value) => __defProp(target, "name", { value, configurable: true });

// _worker.js
var DEFAULT_API_BASE = "https://binaa-api-proxy.ynader2017.workers.dev";
var DEFAULT_APP_ID = "tpl-store";
var session = { token: null, userId: null, expiresAt: 0 };
function jwtExpiry(token) {
  try {
    const payload = token.split(".")[1];
    const json = JSON.parse(atob(payload.replace(/-/g, "+").replace(/_/g, "/")));
    return typeof json.exp === "number" ? json.exp * 1e3 : Date.now() + 6e4;
  } catch {
    return Date.now() + 6e4;
  }
}
__name(jwtExpiry, "jwtExpiry");
async function appSession(apiBase, appId) {
  const now = Date.now();
  if (session.token && session.expiresAt - 6e4 > now)
    return session;
  const response = await fetch(`${apiBase}/api/v1/app-auth/${encodeURIComponent(appId)}/preview`, {
    method: "POST",
    headers: { "Content-Type": "application/json", Accept: "application/json" },
    body: "{}"
  });
  if (!response.ok)
    throw new Error(`app-auth failed with ${response.status}`);
  const body = await response.json();
  session = { token: body.token, userId: body.userId, expiresAt: jwtExpiry(body.token) };
  return session;
}
__name(appSession, "appSession");
function targetPath(pathname, userId) {
  const rest = pathname.slice("/api".length);
  if (rest === "/store-cart/me" || rest.startsWith("/store-cart/me/")) {
    return `/api/v1/store-cart/${encodeURIComponent(userId)}${rest.slice("/store-cart/me".length)}`;
  }
  return `/api/v1${rest}`;
}
__name(targetPath, "targetPath");
async function proxy(request, env, url) {
  const apiBase = (env.BANNA_API_BASE_URL || DEFAULT_API_BASE).replace(/\/+$/, "");
  const appId = env.BANNA_APP_ID || DEFAULT_APP_ID;
  try {
    const { token, userId } = await appSession(apiBase, appId);
    const body = request.method === "GET" || request.method === "HEAD" ? void 0 : await request.text();
    const upstream = await fetch(`${apiBase}${targetPath(url.pathname, userId)}${url.search}`, {
      method: request.method,
      headers: {
        Accept: "application/json",
        "Content-Type": "application/json",
        Authorization: `Bearer ${token}`
      },
      body
    });
    return new Response(await upstream.text(), {
      status: upstream.status,
      headers: {
        "Content-Type": upstream.headers.get("Content-Type") || "application/json; charset=utf-8",
        "Cache-Control": "no-store"
      }
    });
  } catch (error) {
    return new Response(JSON.stringify({ message: "\u0627\u0644\u062E\u062F\u0645\u0629 \u063A\u064A\u0631 \u0645\u062A\u0627\u062D\u0629 \u062D\u0627\u0644\u064A\u0627\u064B" }), {
      status: 502,
      headers: { "Content-Type": "application/json; charset=utf-8", "Cache-Control": "no-store" }
    });
  }
}
__name(proxy, "proxy");
var worker_default = {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname === "/api" || url.pathname.startsWith("/api/")) {
      return proxy(request, env, url);
    }
    return env.ASSETS.fetch(request);
  }
};
export {
  worker_default as default
};
//# sourceMappingURL=bundledWorker-0.21730995538911912.mjs.map
