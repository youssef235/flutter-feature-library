import assert from "node:assert/strict";
import { handleCm } from "./cm_builds.js";

const env = { CODEMAGIC_API_TOKEN: "tok-SECRET-123456", CODEMAGIC_APP_ID: "cmapp1", BACKEND_BASE: "https://be.test",
  ALLOWED_ORIGINS: "https://site.test", API_BASE_URL: "https://api.test", MAX_BUILDS_PER_MONTH: "2" };
const APP = { id: "app1", name: "مطعم الأمل", template: "restaurant", settings: { template: "restaurant", features: ["auth", "catalog"], themeMode: "dark" } };
let calls = [];
let cmBuild = { status: "finished", labels: ["app:app1", "platform:android"], artefacts: [{ name: "android-app.apk", url: "https://api.codemagic.io/artifacts/u/v/android-app.apk" }] };
const fakeFetch = async (url, init = {}) => {
  calls.push({ url, init });
  const R = (s, b) => new Response(JSON.stringify(b), { status: s });
  if (url.startsWith("https://be.test/api/v1/apps/u1")) {
    const a = init.headers?.Authorization;
    if (a !== "Bearer user-token-abcdef") return R(401, {});
    return R(200, [APP]);
  }
  if (url.endsWith("/api/v3/apps/cmapp1/builds") && init.method === "POST") return R(200, { buildId: "b12345678901" });
  if (url.includes("/api/v3/builds/b12345678901")) return R(200, { build: cmBuild });
  if (url.endsWith("/public-url")) return R(200, { url: "https://api.codemagic.io/artifacts/.signed", expiresAt: "x" });
  return R(404, {});
};
const T = 1_800_000_000_000;
const req = (method, path, body, auth = "Bearer user-token-abcdef", origin = "https://site.test") =>
  new Request("https://x.test" + path, { method, body: body ? JSON.stringify(body) : undefined,
    headers: { Authorization: auth, Origin: origin, "Content-Type": "application/json" } });
const run = (r, now = T) => handleCm(r, env, { fetch: fakeFetch, now: () => now });
const body = async (r) => r.json();

// origin + auth + config
assert.equal((await run(req("POST", "/cm/builds", {}, "Bearer user-token-abcdef", "https://evil.test"))).status, 403);
assert.equal((await run(req("POST", "/cm/builds", { userId: "u1", appId: "app1", platform: "android" }, ""))).status, 401);
assert.equal((await handleCm(req("POST", "/cm/builds", {}), { ...env, CODEMAGIC_API_TOKEN: "" }, { fetch: fakeFetch })).status, 503);
assert.equal((await run(req("POST", "/cm/builds", { userId: "u1", appId: "app1", platform: "windows" }))).status, 400);
assert.equal((await run(req("POST", "/cm/builds", { userId: "u1; rm", appId: "app1", platform: "ios" }))).status, 400);
// wrong token: the backend refuses, we build nothing
calls = [];
assert.equal((await run(req("POST", "/cm/builds", { userId: "u1", appId: "app1", platform: "android" }, "Bearer other-token-abcdef"))).status, 401);
assert.ok(!calls.some((c) => c.url.includes("codemagic")), "no Codemagic call for a rejected user");
// someone else's app
assert.equal((await run(req("POST", "/cm/builds", { userId: "u1", appId: "nope", platform: "android" }))).status, 404);
// start: blueprint comes from the backend, not the request
calls = [];
let r = await run(req("POST", "/cm/builds", { userId: "u1", appId: "app1", platform: "android", template: "evil", features: ["x"] }));
assert.equal(r.status, 202);
assert.equal((await body(r)).buildId, "b12345678901");
const start = calls.find((c) => c.url.endsWith("/builds") && c.init.method === "POST" && c.url.includes("codemagic"));
const sent = JSON.parse(start.init.body);
assert.equal(sent.workflowId, "android-apk-app");
assert.equal(sent.branch, "main");
assert.equal(sent.environment.variables.BANNA_TEMPLATE, "restaurant");
assert.equal(sent.environment.variables.BANNA_FEATURES, "auth,catalog");
assert.equal(sent.environment.variables.BANNA_APP_NAME, "مطعم الأمل");
assert.equal(start.init.headers["x-auth-token"], "tok-SECRET-123456");
assert.ok(!JSON.stringify(sent).includes("SECRET"), "token not in the payload");
// busy: second build for the same user while one runs
assert.equal((await run(req("POST", "/cm/builds", { userId: "u1", appId: "app1", platform: "ios" }), T + 1000)).status, 409);
// status: done, and the secret never appears in any response
r = await run(req("GET", "/cm/builds/b12345678901?userId=u1&appId=app1"));
let txt = await r.text();
assert.equal(r.status, 200);
assert.equal(JSON.parse(txt).state, "done");
assert.ok(!txt.includes("SECRET"));
// another app's build is not visible through this app
cmBuild = { ...cmBuild, labels: ["app:other", "platform:android"] };
assert.equal((await run(req("GET", "/cm/builds/b12345678901?userId=u1&appId=app1"))).status, 404);
cmBuild = { status: "finished", labels: ["app:app1", "platform:android"], artefacts: [{ name: "android-app.apk", url: "https://api.codemagic.io/artifacts/u/v/android-app.apk" }] };
// download: short-lived public url for the apk only
r = await run(req("GET", "/cm/builds/b12345678901/download?userId=u1&appId=app1"));
const dl = await body(r);
assert.equal(r.status, 200);
assert.equal(dl.url, "https://api.codemagic.io/artifacts/.signed");
assert.equal(dl.fileName, "android-app.apk");
assert.equal(dl.expiresAt, Math.floor(T / 1000) + 600);
// not ready
cmBuild = { ...cmBuild, status: "building" };
assert.equal((await run(req("GET", "/cm/builds/b12345678901/download?userId=u1&appId=app1"))).status, 409);
// failed state, and the guard releases (a new build can start after the busy window)
cmBuild = { ...cmBuild, status: "failed" };
r = await run(req("GET", "/cm/builds/b12345678901?userId=u1&appId=app1"));
assert.equal((await body(r)).state, "failed");
assert.equal((await run(req("POST", "/cm/builds", { userId: "u1", appId: "app1", platform: "ios" }), T + 2000)).status, 202);
// monthly cap (2 per month in this test)
assert.equal((await run(req("POST", "/cm/builds", { userId: "u1", appId: "app1", platform: "ios" }), T + 50 * 60 * 1000)).status, 429);
console.log("cm reference tests OK");
