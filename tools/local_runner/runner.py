#!/usr/bin/env python3
"""Local build runner: builds an app APK on THIS computer when the platform site asks.

  python tools/local_runner/runner.py [--port 8787] [--origin https://extra.example]

Listens on 127.0.0.1 only. Accepts browser requests only from the platform origin(s).
Endpoints:
  GET  /health            -> {"ok":true,"busy":bool,"version":1}
  POST /build             -> {"jobId":...}  body: {appId, appName, blueprint:{template, features[],
                             themeMode, primaryColor, secondaryColor}}
  GET  /jobs/<id>         -> {"state":queued|exporting|building|done|failed, "step", "log":[..], ...}
  GET  /apk/<id>          -> the APK file
Nothing from a request reaches a shell: every field is validated, then passed as an argument
list or written to a JSON file. One build at a time. No secrets are stored or needed.
Set BANNA_RUNNER_FAKE_BUILD=1 to skip Flutter (tests of the HTTP side only).
"""
import argparse, json, os, re, shutil, subprocess, sys, threading, time, uuid, zipfile
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEFAULT_ORIGINS = ["https://app-builder-demo.pages.dev"]
API_BASE = os.environ.get("BANNA_API_BASE", "https://binaa-api-proxy.ynader2017.workers.dev")
WORK = os.environ.get("BANNA_RUNNER_WORK", os.path.join(os.path.expanduser("~"), "banna-runner"))
JOBS = {}
LOCK = threading.Lock()
ORIGINS = list(DEFAULT_ORIGINS)

ID_RE = re.compile(r"^[A-Za-z0-9_-]{1,64}$")
TPL_RE = re.compile(r"^[a-z0-9_-]{1,40}$")
FEAT_RE = re.compile(r"^[a-z0-9_]{1,40}$")
COLOR_RE = re.compile(r"^#[0-9A-Fa-f]{6}$")


def validate(body):
    """Returns (clean dict, None) or (None, Arabic-safe error text)."""
    if not isinstance(body, dict):
        return None, "bad body"
    app_id, name, bp = body.get("appId"), body.get("appName"), body.get("blueprint")
    if not isinstance(app_id, str) or not ID_RE.match(app_id):
        return None, "bad appId"
    if not isinstance(name, str) or not (1 <= len(name) <= 60) or any(ord(c) < 32 for c in name):
        return None, "bad appName"
    if not isinstance(bp, dict):
        return None, "bad blueprint"
    tpl = bp.get("template")
    if not isinstance(tpl, str) or not TPL_RE.match(tpl):
        return None, "bad template"
    feats = bp.get("features", [])
    if not isinstance(feats, list) or len(feats) > 60 or not all(isinstance(f, str) and FEAT_RE.match(f) for f in feats):
        return None, "bad features"
    mode = bp.get("themeMode", "light")
    if mode not in ("light", "dark"):
        return None, "bad themeMode"
    out = {"appId": app_id, "appName": name, "template": tpl, "features": feats, "themeMode": mode}
    for k in ("primaryColor", "secondaryColor", "cardColor", "backgroundColor"):
        v = bp.get(k, "")
        if v and not (isinstance(v, str) and COLOR_RE.match(v)):
            return None, "bad " + k
        out[k] = v or ""
    return out, None


def log(job, line):
    job["log"].append(line.rstrip()[:300])
    del job["log"][:-60]


def run(job, cmd, cwd, env=None):
    """Runs a command (argument list, no shell), streams the last lines into the job log."""
    log(job, "$ " + " ".join(os.path.basename(cmd[0:1][0]) if i == 0 else c for i, c in enumerate(cmd))[:200])
    p = subprocess.Popen(cmd, cwd=cwd, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace")
    for line in p.stdout:
        log(job, line)
    if p.wait() != 0:
        raise RuntimeError("%s failed (exit %s)" % (os.path.basename(cmd[0]), p.returncode))


def build_job(job, req):
    jd = job["dir"]
    try:
        os.makedirs(jd, exist_ok=True)
        job["state"], job["step"] = "exporting", "تجهيز الكود المصدري"
        zip_path = os.path.join(jd, "source.zip")
        bp_path = os.path.join(jd, "request-blueprint.json")
        cmd = [sys.executable, os.path.join(ROOT, "tools", "export_source.py"), "--template", req["template"],
               "--app-id", req["appId"], "--app-name", req["appName"], "--out", zip_path,
               "--theme-mode", req["themeMode"]]
        if req["features"]:
            cmd += ["--features", ",".join(req["features"])]
        if req["primaryColor"]:
            cmd += ["--primary", req["primaryColor"]]
        if req["secondaryColor"]:
            cmd += ["--secondary", req["secondaryColor"]]
        if req["cardColor"]:
            cmd += ["--card", req["cardColor"]]
        if req["backgroundColor"]:
            cmd += ["--background", req["backgroundColor"]]
        fake = os.environ.get("BANNA_RUNNER_FAKE_BUILD") == "1"
        run(job, cmd, ROOT)
        src = os.path.join(jd, "src")
        with zipfile.ZipFile(zip_path) as z:
            z.extractall(src)
        # The export is one folder; everything below works from inside it.
        only = os.listdir(src)
        if len(only) == 1 and os.path.isdir(os.path.join(src, only[0])):
            src = os.path.join(src, only[0])
        meta = json.load(open(os.path.join(src, "build-metadata.json"), encoding="utf-8"))
        bp = json.load(open(os.path.join(src, "blueprint.json"), encoding="utf-8"))["settings"]
        defines = {
            "BANNA_AUTH_MODE": "app", "API_BASE_URL": API_BASE,
            "BANNA_APP_ID": str(meta["app_id"]), "BANNA_APP_NAME": str(meta["app_name"]),
            "BANNA_TEMPLATE": str(bp.get("template", "")), "BANNA_FEATURES": ",".join(bp.get("features", [])),
            "BANNA_THEME_MODE": str(bp.get("themeMode", "light")),
            "BANNA_PRIMARY": str(bp.get("primaryColor", "")), "BANNA_SECONDARY": str(bp.get("secondaryColor", "")),
            "BANNA_CARD": str(bp.get("cardColor", "")), "BANNA_BG": str(bp.get("backgroundColor", "")),
        }
        defs_path = os.path.join(jd, "defines.json")
        with open(defs_path, "w", encoding="utf-8", newline="\n") as f:
            json.dump(defines, f, ensure_ascii=False)
        app_dir = os.path.join(src, "app")
        apk_out = os.path.join(jd, "app.apk")
        job["state"], job["step"] = "building", "بناء الـ APK (أول مرة 5 إلى 15 دقيقة)"
        if fake:
            open(apk_out, "wb").write(b"FAKE-APK " + json.dumps(defines).encode())
        else:
            flutter = shutil.which("flutter")
            if not flutter:
                raise RuntimeError("flutter not found on PATH")
            run(job, [flutter, "pub", "get"], app_dir)
            bcmd = [flutter, "build", "apk", "--release", "-t", "lib/main_generated.dart",
                    "--dart-define-from-file=" + defs_path]
            if os.environ.get("BANNA_RUNNER_ABI"):
                bcmd += ["--target-platform", os.environ["BANNA_RUNNER_ABI"]]
            run(job, bcmd, app_dir)
            shutil.copyfile(os.path.join(app_dir, "build", "app", "outputs", "flutter-apk", "app-release.apk"), apk_out)
        desk = os.path.join(os.path.expanduser("~"), "Desktop")
        if os.path.isdir(desk):
            shutil.copyfile(apk_out, os.path.join(desk, "banna-%s.apk" % req["appId"]))
            job["desktop"] = os.path.join(desk, "banna-%s.apk" % req["appId"])
        job["apk"] = apk_out
        job["bytes"] = os.path.getsize(apk_out)
        job["state"], job["step"] = "done", "جاهز"
    except Exception as e:  # noqa: BLE001
        job["state"], job["step"], job["error"] = "failed", "فشل", str(e)[:300]
        log(job, "ERROR " + str(e)[:300])
    finally:
        job["finished"] = time.time()


class H(BaseHTTPRequestHandler):
    server_version = "BannaRunner/1"

    def log_message(self, *a):  # quiet
        pass

    def _origin_ok(self):
        o = self.headers.get("Origin")
        return o is None or o in ORIGINS

    def _cors(self):
        o = self.headers.get("Origin")
        if o in ORIGINS:
            self.send_header("Access-Control-Allow-Origin", o)
            self.send_header("Vary", "Origin")
            self.send_header("Access-Control-Allow-Private-Network", "true")
            self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
            self.send_header("Access-Control-Allow-Headers", "Content-Type")

    def _json(self, code, obj):
        b = json.dumps(obj, ensure_ascii=False).encode("utf-8")
        self.send_response(code)
        self._cors()
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(b)))
        self.end_headers()
        self.wfile.write(b)

    def do_OPTIONS(self):
        if not self._origin_ok():
            return self._json(403, {"error": "origin"})
        self.send_response(204)
        self._cors()
        self.end_headers()

    def do_GET(self):
        # Browser fetches carry an Origin; a direct link click (APK download) carries none or the site's.
        if not self._origin_ok():
            return self._json(403, {"error": "origin"})
        path = self.path.split("?")[0]
        if path == "/health":
            with LOCK:
                busy = any(j["state"] in ("queued", "exporting", "building") for j in JOBS.values())
            return self._json(200, {"ok": True, "busy": busy, "version": 1})
        m = re.match(r"^/jobs/([a-f0-9]{32})$", path)
        if m and m.group(1) in JOBS:
            j = JOBS[m.group(1)]
            return self._json(200, {k: j.get(k) for k in ("state", "step", "log", "error", "bytes", "desktop")})
        m = re.match(r"^/apk/([a-f0-9]{32})$", path)
        if m and m.group(1) in JOBS and JOBS[m.group(1)]["state"] == "done":
            j = JOBS[m.group(1)]
            self.send_response(200)
            self._cors()
            self.send_header("Content-Type", "application/vnd.android.package-archive")
            self.send_header("Content-Disposition", 'attachment; filename="banna-%s.apk"' % j["req"]["appId"])
            self.send_header("Content-Length", str(j["bytes"]))
            self.end_headers()
            with open(j["apk"], "rb") as f:
                shutil.copyfileobj(f, self.wfile)
            return
        self._json(404, {"error": "not found"})

    def do_POST(self):
        if self.headers.get("Origin") not in ORIGINS:
            return self._json(403, {"error": "origin"})
        if self.path.split("?")[0] != "/build":
            return self._json(404, {"error": "not found"})
        try:
            n = int(self.headers.get("Content-Length", "0"))
            if not 0 < n <= 20000:
                return self._json(413, {"error": "size"})
            body = json.loads(self.rfile.read(n).decode("utf-8"))
        except Exception:  # noqa: BLE001
            return self._json(400, {"error": "bad json"})
        req, err = validate(body)
        if err:
            return self._json(400, {"error": err})
        with LOCK:
            if any(j["state"] in ("queued", "exporting", "building") for j in JOBS.values()):
                return self._json(409, {"error": "busy"})
            jid = uuid.uuid4().hex
            job = {"state": "queued", "step": "في الانتظار", "log": [], "req": req, "dir": os.path.join(WORK, jid[:8])}
            JOBS[jid] = job
        threading.Thread(target=build_job, args=(job, req), daemon=True).start()
        self._json(202, {"jobId": jid})


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--port", type=int, default=8787)
    ap.add_argument("--origin", action="append", default=[])
    a = ap.parse_args()
    ORIGINS.extend(a.origin)
    os.makedirs(WORK, exist_ok=True)
    srv = ThreadingHTTPServer(("127.0.0.1", a.port), H)
    print("Banna local runner on http://127.0.0.1:%d (allowed site: %s). Ctrl+C to stop." % (a.port, ", ".join(ORIGINS)), flush=True)
    try:
        srv.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
