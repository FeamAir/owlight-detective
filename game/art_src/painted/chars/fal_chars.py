#!/usr/bin/env python3
"""fal_chars.py MODEL WHAT COST_USD OUTDIR < payload.json — the characters pilot (artist 2): one fal request through the
queue proxy (dummy key; the proxy puts the real one in), logged as a row of docs/art/characters-log.md.
Images → OUTDIR/00.png …; an existing OUTDIR/00.png: no request. Refuses past the ceiling ($5, coordinator 28.12)."""
import json, re, ssl, sys, time, urllib.request
from datetime import datetime, timezone
from pathlib import Path

LOG = Path(__file__).resolve().parents[4] / "docs" / "art" / "characters-log.md"
CEILING = 8.96   # $5 (28.12) + $5 more for people round 7 (coordinator 02.01), $3.96 spent before it
model, what, cost, out = sys.argv[1], sys.argv[2], float(sys.argv[3]), Path(sys.argv[4])
if (out / "00.png").exists():
    print("cached", out); sys.exit(0)
L = LOG.read_text(encoding="utf-8").split("\n")
rows = [l for l in L if re.match(r"^\| \d+ \|", l)]
total0 = float(rows[-1].split("|")[6]) if rows else 0.0
if total0 + cost > CEILING + 1e-9:
    print(f"REFUSED: {total0:.3f} + {cost:.3f} > {CEILING}"); sys.exit(2)
out.mkdir(parents=True, exist_ok=True)
ctx = ssl.create_default_context(cafile="/root/.ccr/ca-bundle.crt")
H = {"Authorization": "Key dummy", "Content-Type": "application/json"}


def req(url, data=None):
    r = urllib.request.Request(url, data=data, headers=H, method="POST" if data else "GET")
    with urllib.request.urlopen(r, context=ctx, timeout=300) as f:
        return json.loads(f.read().decode())


result, n = "fail", 0
try:
    sub = req(f"https://queue.fal.run/{model}", sys.stdin.read().encode())
    for _ in range(300):
        if req(sub["status_url"]).get("status") == "COMPLETED":
            break
        time.sleep(2)
    res = req(sub["response_url"])
    for i, im in enumerate(res.get("images") or ([res["image"]] if res.get("image") else [])):
        with urllib.request.urlopen(urllib.request.Request(im["url"]), context=ctx, timeout=300) as f:
            (out / f"{i:02d}.png").write_bytes(f.read())
        n += 1
    result = f"ok, {n} img → {out.name}"
except Exception as e:  # noqa: BLE001
    result = f"error: {str(e)[:80]}"
L = LOG.read_text(encoding="utf-8").split("\n")
rows = [l for l in L if re.match(r"^\| \d+ \|", l)]
k = len(rows) + 1; tot = (float(rows[-1].split("|")[6]) if rows else 0.0) + cost
row = f"| {k} | {datetime.now(timezone.utc):%Y-%m-%d %H:%M} | {model} | {what} | {cost:.3f} | {tot:.3f} | {result} |"
idx = max(i for i, l in enumerate(L) if l.startswith("|")) if rows else next(i for i, l in enumerate(L) if l.startswith("|---"))
L.insert(idx + 1, row); LOG.write_text("\n".join(L), encoding="utf-8")
print(row)
