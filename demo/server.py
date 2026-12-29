#!/usr/bin/env python3
# server.py  — laptop-side bridge for the Password Execution Wall demo.
# Serves dashboard.html and streams live crack progress (Server-Sent Events).
# Two modes (demo/config.json -> "mode"):
#   "mock" : fake progress from the proven formula. Test the whole pipeline with NO GPU.
#   "ssh"  : run crack_remote.sh on the 5090 box over SSH/Tailscale and stream real hashcat progress.
#
# Stdlib only. Run:  python server.py   then open the printed URL full-screen on the 2nd monitor.

import json, os, sys, time, threading, queue, subprocess, math, re
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlparse, parse_qs

HERE = os.path.dirname(os.path.abspath(__file__))
DEFAULT_CFG = {
    "host": "127.0.0.1", "port": 8777,
    "mode": "mock",                       # "mock" or "ssh"
    "target": "user@your-5090-tailscale-name",
    "remote_script": "~/crack_remote.sh",
    "hashmode": 0, "maxlen": 8,
    "rate": 5e11,                         # effective -O guesses/sec on the 5090
    "overhead": 0.7                       # fixed hashcat startup cost (seconds)
}
def load_cfg():
    p = os.path.join(HERE, "config.json")
    cfg = dict(DEFAULT_CFG)
    if os.path.exists(p):
        try: cfg.update(json.load(open(p)))
        except Exception as e: print("config.json error:", e)
    return cfg
CFG = load_cfg()
OVERHEAD = float(CFG.get("overhead", 0.0))
def predict(combos):  # realistic 5090 time = startup overhead + keyspace / effective rate
    return OVERHEAD + combos/float(CFG["rate"]) if combos else None

subs = set(); subs_lock = threading.Lock()
def broadcast(obj):
    data = ("data: " + json.dumps(obj) + "\n\n").encode()
    with subs_lock:
        for q in list(subs): q.put(data)

def charset_size(cset):  # '?l?d' -> 36
    c = 0
    if "?l" in cset: c += 26
    if "?u" in cset: c += 26
    if "?d" in cset: c += 10
    return c or 36

# ---------- MOCK ----------
def run_mock(length):
    C = 36; combos = C ** length; rate = float(CFG["rate"]); predT = predict(combos)
    broadcast({"type":"meta","length":length,"charset":C,"combos":combos,"predT":predT,"rate":rate})
    if predT >= 3.15e9:  # the wall
        broadcast({"type":"wall","length":length,"combos":combos,"predT":predT,"rate":rate}); return
    wall = min(predT, 12.0); t0 = time.time()
    while True:
        f = min(1.0, (time.time()-t0)/wall) if wall>0 else 1.0
        broadcast({"type":"progress","elapsed":predT*f,"rate":rate*(0.9+0.2*math.sin(time.time()*6)),"combos":combos})
        if f >= 1.0: break
        time.sleep(0.1)
    broadcast({"type":"cracked","length":length,"elapsed":predT,"combos":combos,"plain":"demo%d"%length})

# ---------- SSH (real 5090) ----------
def run_ssh(mode, arg, pw=None):
    hm, ml, scr, tgt = CFG["hashmode"], CFG["maxlen"], CFG["remote_script"], CFG["target"]
    remote = f"HASHMODE={hm} MAXLEN={ml} CSET='?l?d' {scr} {mode} {arg}".strip()
    cmd = ["ssh", tgt, remote]
    t0 = time.time(); combos = None
    try:
        p = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                             stderr=subprocess.DEVNULL, text=True, bufsize=1)
    except Exception as e:
        broadcast({"type":"error","msg":str(e)}); return
    if mode == "pw" and pw is not None:
        try: p.stdin.write(pw + "\n"); p.stdin.flush()
        except Exception: pass
    try: p.stdin.close()
    except Exception: pass
    for line in p.stdout:
        line = line.strip()
        if not line: continue
        if line.startswith("META "):
            m = json.loads(line[5:]); combos = m.get("combos")
            broadcast({"type":"meta", **m, "predT":predict(combos)})
        elif line.startswith("DONE "):
            d = json.loads(line[5:]); el = time.time()-t0
            if d.get("found"):
                broadcast({"type":"cracked","length":len(d.get("plain","")),"elapsed":d.get("seconds",el),
                           "combos":combos,"plain":d.get("plain")})
            else:
                broadcast({"type":"miss","msg":d.get("error","not found"),"elapsed":el})
        else:
            # hashcat --status-json line: pull total device speed
            try:
                j = json.loads(line); spd = sum(dev.get("speed",0) for dev in j.get("devices",[]))
                broadcast({"type":"progress","elapsed":time.time()-t0,"rate":spd,"combos":combos})
            except Exception:
                pass
    p.wait()

def start_run(params):
    length = int(params.get("len",["6"])[0]); pw = params.get("pw",[None])[0]
    def worker():
        try:
            if CFG["mode"] == "ssh":
                if pw: run_ssh("pw", "", pw=pw)
                else:  run_ssh("len", str(length))
            else:
                run_mock(len(pw) if pw else length)
        except Exception as e:
            broadcast({"type":"error","msg":str(e)})
    threading.Thread(target=worker, daemon=True).start()

class H(BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def _send(self, code, body, ctype):
        self.send_response(code); self.send_header("Content-Type",ctype)
        self.send_header("Content-Length",str(len(body))); self.end_headers(); self.wfile.write(body)
    def do_GET(self):
        u = urlparse(self.path)
        if u.path in ("/","/index.html","/dashboard.html"):
            self._send(200, open(os.path.join(HERE,"index.html"),"rb").read(), "text/html; charset=utf-8"); return
        if u.path == "/config":
            self._send(200, json.dumps({"mode":CFG["mode"],"rate":CFG["rate"]}).encode(), "application/json"); return
        if u.path == "/run":
            start_run(parse_qs(u.query)); self._send(200, b'{"ok":true}', "application/json"); return
        if u.path == "/events":
            self.send_response(200); self.send_header("Content-Type","text/event-stream")
            self.send_header("Cache-Control","no-cache"); self.send_header("Connection","keep-alive"); self.end_headers()
            q = queue.Queue();
            with subs_lock: subs.add(q)
            try:
                self.wfile.write(b"data: {\"type\":\"hello\"}\n\n"); self.wfile.flush()
                while True:
                    try: data = q.get(timeout=15)
                    except queue.Empty: data = b": ping\n\n"
                    self.wfile.write(data); self.wfile.flush()
            except Exception: pass
            finally:
                with subs_lock: subs.discard(q)
            return
        self._send(404, b"not found", "text/plain")
    def do_POST(self):
        u = urlparse(self.path)
        if u.path == "/run":
            ln = int(self.headers.get("Content-Length",0)); body = self.rfile.read(ln).decode() if ln else ""
            try: params = {k:[v] for k,v in json.loads(body).items()}
            except Exception: params = parse_qs(u.query)
            start_run(params); self._send(200, b'{"ok":true}', "application/json"); return
        self._send(404, b"not found", "text/plain")

if __name__ == "__main__":
    srv = ThreadingHTTPServer((CFG["host"], CFG["port"]), H)
    url = f"http://{CFG['host']}:{CFG['port']}/"
    print("="*54)
    print(f"  Password Execution Wall — bridge running [{CFG['mode'].upper()}]")
    print(f"  Open full-screen on the 2nd monitor:  {url}")
    if CFG["mode"]=="ssh": print(f"  SSH target: {CFG['target']}  (script {CFG['remote_script']})")
    print("  Ctrl+C to stop.")
    print("="*54)
    try: srv.serve_forever()
    except KeyboardInterrupt: print("\nbye")
