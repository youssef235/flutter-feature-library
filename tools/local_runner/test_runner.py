#!/usr/bin/env python3
"""Tests the local runner over real HTTP: origin rules, validation, one real export,
download of the result. The Flutter build is replaced by a fake APK (BANNA_RUNNER_FAKE_BUILD)."""
import json, os, subprocess, sys, tempfile, time, urllib.request, urllib.error

HERE = os.path.dirname(os.path.abspath(__file__))
SITE = "https://app-builder-demo.pages.dev"
PORT = 18787
BASE = "http://127.0.0.1:%d" % PORT


def call(method, path, body=None, origin=SITE):
    data = json.dumps(body, ensure_ascii=False).encode("utf-8") if body is not None else None
    req = urllib.request.Request(BASE + path, data=data, method=method)
    if origin:
        req.add_header("Origin", origin)
    if data is not None:
        req.add_header("Content-Type", "application/json")
    try:
        r = urllib.request.urlopen(req, timeout=30)
        return r.status, dict(r.headers), r.read()
    except urllib.error.HTTPError as e:
        return e.code, dict(e.headers), e.read()


def main():
    work = tempfile.mkdtemp()
    env = dict(os.environ, BANNA_RUNNER_FAKE_BUILD="1", BANNA_RUNNER_WORK=work, HOME=work)
    p = subprocess.Popen([sys.executable, os.path.join(HERE, "runner.py"), "--port", str(PORT)], env=env,
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    try:
        for _ in range(50):
            try:
                call("GET", "/health"); break
            except Exception:
                time.sleep(0.1)
        s, h, b = call("GET", "/health")
        assert s == 200 and json.loads(b)["ok"], "health"
        assert h.get("Access-Control-Allow-Origin") == SITE and h.get("Access-Control-Allow-Private-Network") == "true", "cors headers"
        s, h, _ = call("OPTIONS", "/build")
        assert s == 204 and h.get("Access-Control-Allow-Private-Network") == "true", "preflight"
        assert call("GET", "/health", origin="https://evil.example")[0] == 403, "foreign origin GET"
        assert call("POST", "/build", {"appId": "a"}, origin="https://evil.example")[0] == 403, "foreign origin POST"
        assert call("POST", "/build", {"appId": "a"}, origin=None)[0] == 403, "no origin POST"
        good = {"appId": "demo1", "appName": "مطعم الأمل", "blueprint": {"template": "restaurant", "features": [],
                "themeMode": "dark", "primaryColor": "#112233", "secondaryColor": "#445566"}}
        for bad in ({"appId": "a b"}, {**good, "appId": "x;rm -rf /"}, {**good, "appName": ""},
                    {**good, "blueprint": {**good["blueprint"], "template": "../x"}},
                    {**good, "blueprint": {**good["blueprint"], "features": ["a;b"]}},
                    {**good, "blueprint": {**good["blueprint"], "primaryColor": "red"}},
                    {**good, "blueprint": {**good["blueprint"], "themeMode": "x"}}):
            assert call("POST", "/build", bad)[0] == 400, "should reject %r" % (bad,)
        s, _, b = call("POST", "/build", good)
        assert s == 202, (s, b)
        jid = json.loads(b)["jobId"]
        assert call("POST", "/build", good)[0] == 409, "second build while busy"
        for _ in range(240):
            s, _, b = call("GET", "/jobs/" + jid)
            j = json.loads(b)
            if j["state"] in ("done", "failed"):
                break
            time.sleep(1)
        assert j["state"] == "done", j
        s, h, b = call("GET", "/apk/" + jid, origin=None)
        assert s == 200 and h["Content-Type"].startswith("application/vnd.android"), "apk download"
        text = b.decode("utf-8")
        defs = json.loads(text[len("FAKE-APK "):])
        assert defs["BANNA_APP_NAME"] == "مطعم الأمل" and defs["BANNA_APP_ID"] == "demo1", defs
        assert defs["BANNA_TEMPLATE"] == "restaurant" and defs["BANNA_THEME_MODE"] == "dark", defs
        assert defs["BANNA_PRIMARY"] == "#112233", defs
        print("runner tests OK")
    finally:
        p.terminate()


if __name__ == "__main__":
    main()
