#!/usr/bin/env python3
"""Zone 9 (first artist): the panoramas pan_nurs_1_lantern, pan_boud_1_eve and the «Night 2» frames. One fal request through the
queue proxy (dummy key; the proxy puts the real one in), logged as a row of the section «Художник 1» of
docs/art/zone9-paint-log.md (the second artist has their own section). stdin: JSON payload.
argv: MODEL WHAT COST_USD OUTDIR. Images → OUTDIR/00.png … (an existing 00.png: no request).
Refuses when the section total would pass the ceiling ($9 panoramas, then +$4 layers, coordinator 24.12)."""
import fcntl, json, re, ssl, sys, time, urllib.request
from datetime import datetime, timezone
from pathlib import Path

LOG = Path(__file__).resolve().parents[4] / "docs" / "art" / "zone9-paint-log.md"
CEILING = 7.122   # $3.122 spent on the panoramas + $4 for the six panorama layers (coordinator 24.12)
HEAD = "## Художник 1"


def section(lines):
    s = next(i for i, l in enumerate(lines) if l.startswith(HEAD))
    e = next((i for i in range(s + 1, len(lines)) if lines[i].startswith("## ")), len(lines))
    return s, e


def rows_of(lines):
    s, e = section(lines)
    return s, e, [i for i in range(s, e) if re.match(r"^\| \d+ \|", lines[i])]


model, what, cost, out = sys.argv[1], sys.argv[2], float(sys.argv[3]), Path(sys.argv[4])
if (out / "00.png").exists():
    print("cached", out); sys.exit(0)
L = LOG.read_text(encoding="utf-8").split("\n")
_, _, rr = rows_of(L)
total0 = float(L[rr[-1]].split("|")[7]) if rr else 0.0
if total0 + cost > CEILING + 1e-9:
    print(f"REFUSED: total {total0:.3f} + {cost:.3f} > {CEILING}"); sys.exit(2)
out.mkdir(parents=True, exist_ok=True)
payload = sys.stdin.read().encode()
ctx = ssl.create_default_context(cafile="/root/.ccr/ca-bundle.crt")
H = {"Authorization": "Key dummy", "Content-Type": "application/json"}
BILL = []


def req(url, data=None):
    r = urllib.request.Request(url, data=data, headers=H, method="POST" if data else "GET")
    with urllib.request.urlopen(r, context=ctx, timeout=180) as f:
        u = f.headers.get("X-Fal-Billable-Units")
        if u is not None:
            BILL.append(f"X-Fal-Billable-Units={u}")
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
    s, e, rr = rows_of(lines)
    idx = rr[-1] if rr else max(i for i in range(s, e) if lines[i].startswith("|---"))
    num = int(lines[idx].split("|")[1]) + 1 if rr else 1
    total = (float(lines[idx].split("|")[7]) if rr else 0.0) + cost
    now = datetime.now(timezone.utc).strftime("%m-%d %H:%M")
    lines.insert(idx + 1, f"| {num} | {now} | `{model}` | {what} | 1 | {cost:.3f} | {total:.3f} | {result} |")
    f.seek(0); f.write("\n".join(lines) + "\n"); f.truncate()
print(result, f"(row {num}, total {total:.3f})")
