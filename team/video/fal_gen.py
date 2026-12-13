#!/usr/bin/env python3
"""Генерация картинок на fal.ai (очередь queue.fal.run) с кэшем и журналом трат.

Ключ подставляет прокси; в заголовке уходит фиктивное значение.
Кэш: <media>/gen/<имя>_<хэш>.png — повторный вызов с тем же промптом/размером/сидом не платит.
Журнал: team/video/fal-usage.csv (дата, модель, размер, МП к оплате, цена, файл, промпт).
Жёсткий потолок: перед запросом сумма по журналу + цена запроса сверяется с CAP_USD.

  python3 team/video/fal_gen.py --name test --prompt "..." --w 720 --h 1280 [--model fal-ai/flux-2] [--seed 1]
"""
import argparse
import csv
import datetime
import hashlib
import json
import math
import sys
import time
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
USAGE = HERE / "fal-usage.csv"
CAP_USD = 10.0
# цены проверены 13.12.2026 на страницах моделей fal.ai (за мегапиксель, доли МП округляются вверх)
PRICE_PER_MP = {"fal-ai/flux-2": 0.012, "fal-ai/flux/dev": 0.025, "fal-ai/flux/schnell": 0.003}
HDR = {"Authorization": "Key proxy-injects-real-key", "Content-Type": "application/json"}


def spent():
    if not USAGE.exists():
        return 0.0
    with USAGE.open() as f:
        return sum(float(r["usd"]) for r in csv.DictReader(f))


def price(model, w, h, n=1):
    mp = math.ceil(w * h / 1e6)
    return mp, PRICE_PER_MP[model] * mp * n


def req(url, body=None, method=None):
    data = json.dumps(body).encode() if body is not None else None
    r = urllib.request.Request(url, data=data, headers=HDR, method=method or ("POST" if data else "GET"))
    with urllib.request.urlopen(r, timeout=180) as resp:
        return json.loads(resp.read())


def generate(name, prompt, w, h, media, model="fal-ai/flux-2", seed=1, extra=None):
    media = Path(media)
    key = json.dumps([model, prompt, w, h, seed, extra or {}], sort_keys=True)
    hsh = hashlib.sha1(key.encode()).hexdigest()[:8]
    out = media / "gen" / f"{name}_{hsh}.png"
    if out.exists():
        return out
    mp, usd = price(model, w, h)
    total = spent()
    if total + usd > CAP_USD:
        sys.exit(f"fal: потолок ${CAP_USD} — потрачено {total:.3f}, запрос {usd:.3f}. Не генерирую.")
    body = {"prompt": prompt, "image_size": {"width": w, "height": h}, "num_images": 1, "seed": seed,
            "output_format": "png", "enable_safety_checker": True}
    body.update(extra or {})
    sub = req(f"https://queue.fal.run/{model}", body)
    status_url, resp_url = sub["status_url"], sub["response_url"]
    for _ in range(120):
        st = req(status_url)
        if st.get("status") == "COMPLETED":
            break
        time.sleep(2)
    else:
        sys.exit("fal: не дождался результата")
    res = req(resp_url)
    img = res["images"][0]
    with urllib.request.urlopen(img["url"], timeout=120) as r:
        data = r.read()
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(data)
    (out.with_suffix(".json")).write_text(json.dumps({"request": body, "model": model, "result": res}, indent=1))
    new = not USAGE.exists()
    with USAGE.open("a", newline="") as f:
        wr = csv.writer(f)
        if new:
            wr.writerow(["date", "model", "w", "h", "mp_billed", "usd", "request_id", "file", "prompt"])
        wr.writerow([datetime.date.today().isoformat(), model, img.get("width", w), img.get("height", h), mp,
                     f"{usd:.4f}", sub.get("request_id", ""), out.name, prompt[:300]])
    print(f"fal: {out.name} ${usd:.3f} (итого по журналу ${spent():.3f})", flush=True)
    return out


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--name", required=True)
    ap.add_argument("--prompt", required=True)
    ap.add_argument("--w", type=int, default=720)
    ap.add_argument("--h", type=int, default=1280)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--model", default="fal-ai/flux-2")
    ap.add_argument("--media", default="/tmp/claude-0/s/054280334508/scratchpad/tiktok-media/pilot2")
    a = ap.parse_args()
    print(generate(a.name, a.prompt, a.w, a.h, a.media, a.model, a.seed))
