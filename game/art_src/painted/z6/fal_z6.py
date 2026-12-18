#!/usr/bin/env python3
"""Zone 6 (second artist): panorama, close-ups, patches: one fal request through the queue proxy, logged as a row of
docs/art/zone6-paint-log.md. stdin: JSON payload. argv: MODEL WHAT COST_USD OUTDIR. Images → OUTDIR/00.png …
(an existing 00.png: no request). Refuses when the log total would pass the ceiling."""
import fcntl, json, re, ssl, sys, time, urllib.request
from datetime import datetime, timezone
from pathlib import Path

LOG = Path(__file__).resolve().parents[4] / "docs" / "art" / "zone6-paint-log.md"
CEILING = 1.585 + 8.0  # zone 6 (second artist): 8 USD (17.12) of which 1.585 spent before the balance ran out, then a new 8 USD (17.12, after the top-up)
model, what, cost, out = sys.argv[1], sys.argv[2], float(sys.argv[3]), Path(sys.argv[4])
if (out / "00.png").exists():
    print("cached", out); sys.exit(0)
rows = [l for l in LOG.read_text(encoding="utf-8").split("\n") if re.match(r"^\| \d+ \|", l)]
total0 = float(rows[-1].split("|")[7]) if rows else 0.0
if total0 + cost > CEILING + 1e-9:
    print(f"REFUSED: log total {total0:.3f} + {cost:.3f} > {CEILING}"); sys.exit(2)
out.mkdir(parents=True, exist_ok=True)
payload = sys.stdin.read().encode()
ctx = ssl.create_default_context(cafile="/root/.ccr/ca-bundle.crt")
H = {"Authorization": "Key dummy", "Content-Type": "application/json"}


BILL = []


def req(url, data=None):
    r = urllib.request.Request(url, data=data, headers=H, method="POST" if data else "GET")
    with urllib.request.urlopen(r, context=ctx, timeout=180) as f:
        BILL.extend(f"{k}={v}" for k, v in f.headers.items() if any(w in k.lower() for w in ("bill", "cost", "unit", "credit")))
        return json.loads(f.read().decode())


result, n = "fail", 0
try:
    sub = req(f"https://queue.fal.run/{model}", payload)
    for _ in range(300):
        if req(sub["status_url"]).get("status") == "COMPLETED":
            break
        time.sleep(2)
    res = req(sub["response_url"])
    for i, im in enumerate(res.get("images") or ([res["image"]] if res.get("image") else [])):
        with urllib.request.urlopen(urllib.request.Request(im["url"]), context=ctx, timeout=180) as f:
            (out / f"{i:02d}.png").write_bytes(f.read())
        n += 1
    result = f"ok → {out.name}/ ({n} файл.)" if n else "пустой ответ"
except Exception as e:  # noqa: BLE001
    result = f"ошибка: {str(e)[:80]}"
if BILL:
    result += " [" + "; ".join(sorted(set(BILL)))[:120] + "]"
with open(LOG, "r+", encoding="utf-8") as f:
    fcntl.flock(f, fcntl.LOCK_EX)
    lines = f.read().rstrip("\n").split("\n")
    nums = [i for i, l in enumerate(lines) if re.match(r"^\| \d+ \|", l)]
    idx = nums[-1] if nums else max(i for i, l in enumerate(lines) if l.startswith("|---"))
    num = int(lines[idx].split("|")[1]) + 1 if nums else 1
    total = (float(lines[idx].split("|")[7]) if nums else 0.0) + cost
    now = datetime.now(timezone.utc).strftime("%m-%d %H:%M")
    lines.insert(idx + 1, f"| {num} | {now} | `{model}` | {what} | 1 | {cost:.3f} | {total:.3f} | {result} |")
    f.seek(0); f.write("\n".join(lines) + "\n"); f.truncate()
print(result, f"(row {num}, total {total:.3f})")
