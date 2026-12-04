// REFERENCE implementation of the Codemagic cloud-build logic (runnable spec, tested with mocks).
// The real home is the Spring backend (see docs/codemagic-cloud-builds.md); this file shows the exact
// Codemagic calls, state mapping and guards the Java side must reproduce. Not deployed anywhere.
// CODEMAGIC_API_TOKEN is a secret: read from the environment, never returned, never logged.
//
// Routes (all need the user's normal platform bearer token in Authorization):
//   POST /cm/builds                     body {userId, appId, platform: "android"|"ios"} -> {buildId}
//   GET  /cm/builds/:id?userId=&appId=  -> {state, step, platform}
//   GET  /cm/builds/:id/download?userId=&appId= -> {url, fileName, expiresAt, signed:false|true}
// The app (template, components, name) is read from the platform backend with the caller's own
// token, so nobody can build an app that is not theirs and the browser cannot choose the blueprint.
//
// env: CODEMAGIC_API_TOKEN (secret), CODEMAGIC_APP_ID, BACKEND_BASE (host only), ALLOWED_ORIGINS
//      (comma list), API_BASE_URL (what the built app talks to), MAX_BUILDS_PER_MONTH (default 60),
//      BUILDS_KV (optional KV binding for the concurrency + monthly guard).

const CM = "https://api.codemagic.io";
const WORKFLOWS = { android: "android-apk-app", ios: "ios-app-unsigned" };
const FILE = { android: /\.apk$/i, ios: /\.zip$/i };
const ID_RE = /^[A-Za-z0-9_-]{1,64}$/;
const BUILD_RE = /^[A-Za-z0-9]{8,64}$/;
const memory = { active: new Map(), month: new Map() };

function cors(env, req) {
  const origin = req.headers.get("Origin");
  const ok = (env.ALLOWED_ORIGINS || "").split(",").map((s) => s.trim()).filter(Boolean);
  const h = { "Content-Type": "application/json; charset=utf-8", "Cache-Control": "no-store" };
  if (origin && ok.includes(origin)) {
    h["Access-Control-Allow-Origin"] = origin;
    h["Vary"] = "Origin";
    h["Access-Control-Allow-Headers"] = "Authorization, Content-Type";
    h["Access-Control-Allow-Methods"] = "GET, POST, OPTIONS";
  }
  return { h, originOk: !origin || ok.includes(origin) };
}

const json = (status, body, h) => new Response(JSON.stringify(body), { status, headers: h });

async function guardGet(env, key) {
  if (env.BUILDS_KV) return env.BUILDS_KV.get(key);
  return memory.active.get(key) ?? memory.month.get(key) ?? null;
}
async function guardPut(env, key, value, ttl) {
  if (env.BUILDS_KV) return env.BUILDS_KV.put(key, value, ttl ? { expirationTtl: ttl } : undefined);
  (key.startsWith("active:") ? memory.active : memory.month).set(key, value);
}

async function cm(env, f, path, init = {}) {
  const r = await f(CM + path, {
    ...init,
    headers: { "x-auth-token": env.CODEMAGIC_API_TOKEN, "Content-Type": "application/json", ...(init.headers || {}) },
  });
  let body = null;
  try { body = await r.json(); } catch { /* empty */ }
  return { status: r.status, body };
}

// The app, read from the backend with the CALLER's token (ownership is the backend's decision).
async function loadApp(env, f, auth, userId, appId) {
  const r = await f(`${env.BACKEND_BASE}/api/v1/apps/${encodeURIComponent(userId)}`, { headers: { Authorization: auth } });
  if (r.status === 401 || r.status === 403) return { error: "unauthorized", status: 401 };
  if (!r.ok) return { error: "backend", status: 502 };
  const list = await r.json().catch(() => null);
  if (!Array.isArray(list)) return { error: "backend", status: 502 };
  const app = list.find((a) => a && a.id === appId);
  return app ? { app } : { error: "not_found", status: 404 };
}

export function stateOf(raw) {
  const b = raw?.build ?? raw ?? {};
  const s = String(b.status ?? "").toLowerCase();
  if (["finished", "success", "succeeded"].includes(s)) return "done";
  if (["failed", "canceled", "cancelled", "timeout", "warning", "skipped"].includes(s)) return s === "warning" ? "done" : "failed";
  if (["queued", "preparing", "fetching", "building", "testing", "publishing", "finishing", "starting"].includes(s)) return "running";
  return s ? "running" : "unknown";
}

export async function handleCm(request, env, deps = {}) {
  const f = deps.fetch || fetch;
  const now = deps.now ? deps.now() : Date.now();
  const { h, originOk } = cors(env, request);
  if (!originOk) return json(403, { error: "origin" }, h);
  if (request.method === "OPTIONS") return new Response(null, { status: 204, headers: h });
  if (!env.CODEMAGIC_API_TOKEN || !env.CODEMAGIC_APP_ID || !env.BACKEND_BASE) return json(503, { error: "not_configured" }, h);
  const auth = request.headers.get("Authorization") || "";
  if (!/^Bearer \S{10,}$/.test(auth)) return json(401, { error: "unauthorized" }, h);
  const url = new URL(request.url);
  const parts = url.pathname.split("/").filter(Boolean); // cm, builds, [id, [download]]

  if (request.method === "POST" && parts.length === 2) {
    let body;
    try { body = await request.json(); } catch { return json(400, { error: "bad_json" }, h); }
    const { userId, appId, platform } = body || {};
    if (!ID_RE.test(String(userId)) || !ID_RE.test(String(appId)) || !WORKFLOWS[platform]) return json(400, { error: "bad_input" }, h);
    const got = await loadApp(env, f, auth, userId, appId);
    if (got.error) return json(got.status, { error: got.error }, h);
    const app = got.app;
    const st = app.settings || {};
    const template = String(st.template || app.template || "");
    const features = Array.isArray(st.features) ? st.features : Array.isArray(app.features) ? app.features : [];
    // concurrency: one running cloud build per user; monthly cap protects the free minutes
    const active = await guardGet(env, `active:${userId}`);
    if (active) {
      const [, ts] = active.split(":");
      if (now - Number(ts) < 40 * 60 * 1000) return json(409, { error: "busy" }, h);
    }
    const month = new Date(now).toISOString().slice(0, 7);
    const used = Number((await guardGet(env, `month:${month}`)) || 0);
    const cap = Number(env.MAX_BUILDS_PER_MONTH || 60);
    if (used >= cap) return json(429, { error: "monthly_limit" }, h);
    const vars = {
      BANNA_APP_ID: String(app.id), BANNA_APP_NAME: String(app.name), BANNA_TEMPLATE: template,
      BANNA_FEATURES: features.join(","), BANNA_THEME_MODE: String(st.themeMode || "light"),
      BANNA_PRIMARY: String(st.primaryColor || ""), BANNA_SECONDARY: String(st.secondaryColor || ""),
      API_BASE_URL: env.API_BASE_URL || env.BACKEND_BASE,
    };
    const r = await cm(env, f, `/api/v3/apps/${encodeURIComponent(env.CODEMAGIC_APP_ID)}/builds`, {
      method: "POST",
      body: JSON.stringify({ workflowId: WORKFLOWS[platform], branch: "main", labels: [`app:${app.id}`, `platform:${platform}`], environment: { variables: vars } }),
    });
    const buildId = r.body?.buildId ?? r.body?.build?._id ?? r.body?.build?.id ?? r.body?.id;
    if (r.status >= 300 || !buildId) return json(502, { error: "codemagic" }, h);
    await guardPut(env, `active:${userId}`, `${buildId}:${now}`, 40 * 60);
    await guardPut(env, `month:${month}`, String(used + 1), 40 * 24 * 3600);
    return json(202, { buildId: String(buildId), platform }, h);
  }

  if (request.method === "GET" && parts.length >= 3 && parts[1] === "builds") {
    const buildId = parts[2];
    const userId = url.searchParams.get("userId") || "";
    const appId = url.searchParams.get("appId") || "";
    if (!BUILD_RE.test(buildId) || !ID_RE.test(userId) || !ID_RE.test(appId)) return json(400, { error: "bad_input" }, h);
    const got = await loadApp(env, f, auth, userId, appId);
    if (got.error) return json(got.status, { error: got.error }, h);
    const r = await cm(env, f, `/api/v3/builds/${encodeURIComponent(buildId)}`);
    if (r.status >= 300) return json(502, { error: "codemagic" }, h);
    const b = r.body?.build ?? r.body ?? {};
    const labels = Array.isArray(b.labels) ? b.labels : [];
    // The build must belong to this app (label set when it was started).
    if (!labels.includes(`app:${appId}`)) return json(404, { error: "not_found" }, h);
    const platform = labels.includes("platform:ios") ? "ios" : "android";
    const state = stateOf(r.body);
    if (parts.length === 3) {
      if (state === "done" || state === "failed") {
        const a = await guardGet(env, `active:${userId}`);
        if (a && a.startsWith(buildId)) await guardPut(env, `active:${userId}`, "", 1);
      }
      return json(200, { state, step: b.currentStep ?? b.status ?? "", platform }, h);
    }
    if (parts.length === 4 && parts[3] === "download") {
      if (state !== "done") return json(409, { error: "not_ready" }, h);
      const arts = b.artefacts ?? b.artifacts ?? [];
      const art = arts.find((x) => FILE[platform].test(String(x?.name ?? x?.filename ?? "")));
      const furl = art?.url;
      const m = typeof furl === "string" ? furl.match(/^https:\/\/api\.codemagic\.io\/artifacts\/(.+)$/) : null;
      if (!art || !m) return json(404, { error: "no_artifact" }, h);
      const expires = Math.floor(now / 1000) + 600;
      const p = await cm(env, f, `/artifacts/${m[1]}/public-url`, { method: "POST", body: JSON.stringify({ expiresAt: expires }) });
      const link = p.body?.url;
      if (p.status >= 300 || typeof link !== "string" || !link.startsWith("https://")) return json(502, { error: "codemagic" }, h);
      return json(200, { url: link, fileName: String(art.name ?? art.filename), expiresAt: expires, signed: false }, h);
    }
  }
  return json(404, { error: "not_found" }, h);
}
