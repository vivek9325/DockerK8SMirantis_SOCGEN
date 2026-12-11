#!/usr/bin/env python3
"""tripbook: a tiny travel-search web app for the Docker Day 1 labs (Python standard library only).

GET /              the home page (site/index.html)
GET /api/journeys  the journeys in site/journeys.json, filtered by ?to=<city>
GET /health        "ok", for health checks
Settings come from environment variables: PORT (default 8080) and GREETING (default "Welcome to tripbook").
Every request is logged to standard output, so `docker logs` shows it.
"""
import json, os, socket, sys
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

HERE = os.path.dirname(os.path.abspath(__file__))
PORT = int(os.environ.get("PORT", "8080"))
GREETING = os.environ.get("GREETING", "Welcome to tripbook")
JOURNEYS = json.load(open(os.path.join(HERE, "site", "journeys.json")))


class Handler(BaseHTTPRequestHandler):
    def send(self, code, body, ctype):
        data = body.encode()
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        url = urlparse(self.path)
        if url.path == "/":
            page = open(os.path.join(HERE, "site", "index.html")).read()
            self.send(200, page.replace("{{GREETING}}", GREETING).replace("{{HOST}}", socket.gethostname()), "text/html; charset=utf-8")
        elif url.path == "/api/journeys":
            to = parse_qs(url.query).get("to", [""])[0].lower()
            found = [j for j in JOURNEYS if not to or j["to"].lower() == to]
            self.send(200, json.dumps(found, indent=2) + "\n", "application/json")
        elif url.path == "/health":
            self.send(200, "ok\n", "text/plain")
        else:
            self.send(404, "not found\n", "text/plain")

    def log_message(self, fmt, *args):
        stamp = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        print(f"{stamp} {self.client_address[0]} {fmt % args}", flush=True)


if __name__ == "__main__":
    print(f"tripbook listening on port {PORT} (host {socket.gethostname()})", flush=True)
    try:
        ThreadingHTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
    except KeyboardInterrupt:
        sys.exit(0)
