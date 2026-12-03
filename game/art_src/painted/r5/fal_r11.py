#!/usr/bin/env python3
"""Round 11 (artist; copy of fal_r10.py: round limit $8, whole-log ceiling $40): one fal request through the queue proxy, logged as a row of docs/art/zone1-paint-log.md.
stdin: JSON payload. argv: MODEL WHAT COST_USD OUTDIR. Images → OUTDIR/00.png … (an existing 00.png: no request).
My own running spend is kept in OUTDIR/../spend_r8.txt (limit 8.00 USD — refuses beyond it)."""
import fcntl, json, re, ssl, sys, time, urllib.request
from datetime import datetime, timezone
from pathlib import Path

LOG = Path(__file__).resolve().parents[4] / "docs" / "art" / "zone1-paint-log.md"
LIMIT = 8.00
CEILING = 40.00
model, what, cost, out = sys.argv[1], sys.argv[2], float(sys.argv[3]), Path(sys.argv[4])
spend_f = Path(__file__).resolve().parent / "spend_r11.txt"
spent = float(spend_f.read_text()) if spend_f.exists() else 0.0
if spent + cost > LIMIT + 1e-9:
    print(f"REFUSED: spend {spent:.3f} + {cost:.3f} > {LIMIT}")
    sys.exit(2)
_rows = [l for l in LOG.read_text(encoding="utf-8").split("\n") if re.match(r"^\| \d+ \|", l)]
_total = float(_rows[-1].split("|")[7])
if _total + cost > CEILING + 1e-9:
    print(f"REFUSED: log total {_total:.3f} + {cost:.3f} > {CEILING}")
    sys.exit(2)
out.mkdir(parents=True, exist_ok=True)
payload = sys.stdin.read().encode()
ctx = ssl.create_default_context(cafile="/root/.ccr/ca-bundle.crt")
H = {"Authorization": "Key dummy", "Content-Type": "application/json"}


def req(url, data=None, method=None):
    r = urllib.request.Request(url, data=data, headers=H, method=method or ("POST" if data else "GET"))
    with urllib.request.urlopen(r, context=ctx, timeout=120) as f:
        return json.loads(f.read().decode())


result, n = "fail", 0
try:
    sub = req(f"https://queue.fal.run/{model}", payload)
    st_url, res_url = sub["status_url"], sub["response_url"]
    for _ in range(240):
        st = req(st_url)
        if st.get("status") == "COMPLETED":
            break
        time.sleep(2)
    res = req(res_url)
    for i, im in enumerate(res.get("images") or ([res["image"]] if res.get("image") else [])):
        with urllib.request.urlopen(urllib.request.Request(im["url"]), context=ctx, timeout=120) as f:
            (out / f"{i:02d}.png").write_bytes(f.read())
        n += 1
    result = f"ok → {out.name}/ ({n} файл.)" if n else "пустой ответ"
except Exception as e:  # noqa: BLE001
    result = f"ошибка: {str(e)[:80]}"
_lk = open(str(spend_f) + ".lock", "w")
fcntl.flock(_lk, fcntl.LOCK_EX)
spent = (float(spend_f.read_text()) if spend_f.exists() else 0.0) + cost
spend_f.write_text(f"{spent:.3f}")
with open(LOG, "r+", encoding="utf-8") as f:
    fcntl.flock(f, fcntl.LOCK_EX)
    lines = f.read().split("\n")
    idx = max(i for i, l in enumerate(lines) if re.match(r"^\| \d+ \|", l))
    last = lines[idx].split("|")
    num = int(last[1]) + 1
    total = float(last[7]) + cost
    now = datetime.now(timezone.utc).strftime("%m-%d %H:%M")
    row = f"| {num} | {now} | `{model}` | {what} | 1 | {cost:.3f} | {total:.3f} | {result} |"
    lines.insert(idx + 1, row)
    f.seek(0)
    f.write("\n".join(lines))
    f.truncate()
print(result, f"(row {num}, my spend {spent:.3f})")
