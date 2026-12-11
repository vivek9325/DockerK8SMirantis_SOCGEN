#!/usr/bin/env python3
"""tripbook 2: the Day 3 multi-tier demo app (Python standard library only).

One image, two roles, chosen with MODE:
  MODE=web  (port 8080)  HTML front end; calls the API at API_URL
  MODE=api  (port 8081)  JSON API; journeys from journeys.json, booking counts in Redis at REDIS_HOST:REDIS_PORT

Endpoints in both roles:
  /health          liveness: 200 "ok", or 500 after /admin/break
  /ready           readiness: 200 "ready", or 503 while starting, after /admin/unready,
                   or (api) when Redis does not answer PING
  /version         the VERSION baked into the image
  /admin/break     make /health fail (to watch a liveness probe restart the container)
  /admin/unready   toggle readiness (to watch a Pod leave and rejoin a Service)
web:  /  (page), /journeys?to=City, /book?id=1001
api:  /api/journeys?to=City, /api/book?id=1001 (POST or GET), /api/bookings
Settings: PORT, GREETING, STARTUP_DELAY (seconds to wait before serving; for startup probes).
Every request is logged to standard output. SIGTERM and SIGINT stop it cleanly (exit 0).
"""
import json, os, signal, socket, sys, threading, time, urllib.request
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

HERE = os.path.dirname(os.path.abspath(__file__))
MODE = os.environ.get("MODE", "web")
PORT = int(os.environ.get("PORT", "8080" if MODE == "web" else "8081"))
VERSION = os.environ.get("VERSION", "dev")
GREETING = os.environ.get("GREETING", "Welcome to tripbook")
API_URL = os.environ.get("API_URL", "http://tripbook-api:8081")
REDIS_HOST = os.environ.get("REDIS_HOST", "redis")
REDIS_PORT = int(os.environ.get("REDIS_PORT", "6379"))
STARTUP_DELAY = float(os.environ.get("STARTUP_DELAY", "0"))
HOST = socket.gethostname()
state = {"healthy": True, "ready": False}


def log(msg):
    print(f"{datetime.now(timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')} {msg}", flush=True)


def redis(*args):
    """Send one command to Redis using the RESP protocol and return the reply."""
    with socket.create_connection((REDIS_HOST, REDIS_PORT), timeout=2) as s:
        cmd = f"*{len(args)}\r\n" + "".join(f"${len(str(a).encode())}\r\n{a}\r\n" for a in args)
        s.sendall(cmd.encode())
        f = s.makefile("rb")
        line = f.readline().decode().rstrip("\r\n")
        kind, rest = line[0], line[1:]
        if kind in "+": return rest
        if kind == "-": raise RuntimeError(rest)
        if kind == ":": return int(rest)
        if kind == "$":
            n = int(rest)
            return None if n < 0 else f.read(n + 2)[:-2].decode()
        if kind == "*":
            items = []
            for _ in range(int(rest)):
                hdr = f.readline().decode().rstrip("\r\n")
                n = int(hdr[1:])
                items.append(None if n < 0 else f.read(n + 2)[:-2].decode())
            return items
        raise RuntimeError("unexpected reply: " + line)


def journeys(to=""):
    data = json.load(open(os.path.join(HERE, "journeys.json")))
    return [j for j in data if not to or j["to"].lower() == to.lower()]


def api_get(path):
    with urllib.request.urlopen(API_URL + path, timeout=3) as r:
        return json.loads(r.read().decode())


class Handler(BaseHTTPRequestHandler):
    def send(self, code, body, ctype="text/plain; charset=utf-8"):
        data = body.encode() if isinstance(body, str) else body
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def jsend(self, code, obj):
        self.send(code, json.dumps(obj, indent=2) + "\n", "application/json")

    def common(self, path):
        if path == "/health":
            return self.send(200, "ok\n") if state["healthy"] else self.send(500, "broken\n")
        if path == "/ready":
            if not state["ready"]:
                return self.send(503, "not ready\n")
            if MODE == "api":
                try:
                    if redis("PING") != "PONG": raise RuntimeError("no PONG")
                except Exception as e:
                    return self.send(503, f"redis unavailable: {e}\n")
            return self.send(200, "ready\n")
        if path == "/version":
            return self.jsend(200, {"version": VERSION, "mode": MODE, "host": HOST})
        if path == "/admin/break":
            state["healthy"] = False; log("health set to failing")
            return self.send(200, "health check will now fail\n")
        if path == "/admin/unready":
            state["ready"] = not state["ready"]; log(f"ready set to {state['ready']}")
            return self.send(200, f"ready={state['ready']}\n")
        return False

    def do_GET(self):
        url = urlparse(self.path); q = parse_qs(url.query)
        if self.common(url.path) is not False: return
        try:
            if MODE == "api": self.api(url.path, q)
            else: self.web(url.path, q)
        except Exception as e:
            log(f"error: {e}")
            self.send(502 if MODE == "web" else 500, f"error: {e}\n")

    do_POST = do_GET

    def api(self, path, q):
        if path == "/api/journeys":
            return self.jsend(200, journeys(q.get("to", [""])[0]))
        if path == "/api/book":
            jid = q.get("id", [""])[0]
            if not any(str(j["id"]) == jid for j in journeys()):
                return self.jsend(404, {"error": f"no journey {jid}"})
            n = redis("INCR", f"bookings:{jid}")
            return self.jsend(200, {"journey": int(jid), "bookings": n, "served_by": HOST})
        if path == "/api/bookings":
            out = {}
            for j in journeys():
                v = redis("GET", f"bookings:{j['id']}")
                out[str(j["id"])] = int(v or 0)
            return self.jsend(200, out)
        self.send(404, "not found\n")

    def web(self, path, q):
        if path == "/":
            counts = api_get("/api/bookings")
            rows = "".join(f"<li>{j['id']} {j['from']} to {j['to']}, {j['depart']}, EUR {j['price_eur']}: {counts.get(str(j['id']), 0)} booked</li>"
                           for j in api_get("/api/journeys"))
            page = (f"<!doctype html><html><head><meta charset='utf-8'><title>tripbook</title></head><body>"
                    f"<h1>{GREETING}</h1><p>tripbook {VERSION}, page served by {HOST}</p><ul>{rows}</ul></body></html>\n")
            return self.send(200, page, "text/html; charset=utf-8")
        if path == "/journeys":
            return self.jsend(200, api_get("/api/journeys?to=" + q.get("to", [""])[0]))
        if path == "/book":
            req = urllib.request.Request(API_URL + "/api/book?id=" + q.get("id", [""])[0], method="POST")
            with urllib.request.urlopen(req, timeout=3) as r:
                res = json.loads(r.read().decode())
            res["page_served_by"] = HOST
            return self.jsend(200, res)
        self.send(404, "not found\n")

    def log_message(self, fmt, *args):
        log(f"{self.client_address[0]} {fmt % args}")


server = None


def stop(signum, frame):
    log(f"received {signal.Signals(signum).name}, shutting down")
    if server is None: sys.exit(0)
    threading.Thread(target=server.shutdown).start()


if __name__ == "__main__":
    signal.signal(signal.SIGTERM, stop); signal.signal(signal.SIGINT, stop)
    log(f"tripbook {VERSION} ({MODE}) starting on port {PORT} (host {HOST})")
    if STARTUP_DELAY:
        log(f"warming up for {STARTUP_DELAY:g} seconds (not listening yet)")
        time.sleep(STARTUP_DELAY)
    server = ThreadingHTTPServer(("0.0.0.0", PORT), Handler)
    state["ready"] = True
    log("ready")
    server.serve_forever()
    log("stopped"); sys.exit(0)
