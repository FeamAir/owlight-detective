#!/usr/bin/env python3
"""Пилот 3: вызовы fal.ai (Nano Banana 2 — картинки по образцу стиля, Kling 2.5 Turbo — оживление кадра).

Кэш по хэшу запроса, журнал каждой траты в fal-usage.csv, два потолка:
  CAP_USD — общий потолок пилота ($10), TEST_CAP — потолок этого теста (журнал не больше START + $5).
Картинки-образцы уходят как data URI (в ролик не попадают).
Цены проверены 13.12.2026 на страницах моделей fal.ai:
  nano-banana-2(/edit): $0.08 за картинку 1K (0.5K ×0.75, 2K ×1.5, 4K ×2)
  kling-video/v2.5-turbo/pro/image-to-video: $0.35 за 5 с (+$0.07 за секунду сверх)

  python3 fal_call.py img  --name x --prompt "..." [--ref a.jpg --ref b.jpg] [--ar 9:16] [--res 1K] [--seed 1]
  python3 fal_call.py vid  --name x --image f.png --prompt "..." [--dur 5]
"""
import argparse
import base64
import csv
import datetime
import hashlib
import json
import mimetypes
import sys
import time
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
import os  # noqa: E402
USAGE = HERE / "fal-usage.csv"
CAP_USD = float(os.environ.get("FAL_CAP_USD", 25.0))  # общий потолок fal.ai владельца: $10 пилот + $15 (решение 14.12)
# потолок текущего ролика: FAL_TEST_START (потрачено до него) + FAL_TEST_BUDGET; папка — FAL_MEDIA
TEST_START = float(os.environ.get("FAL_TEST_START", 0.708))  # по умолчанию — как в пилоте 3
TEST_CAP = TEST_START + float(os.environ.get("FAL_TEST_BUDGET", 5.0))
MEDIA = Path(os.environ.get("FAL_MEDIA", "/tmp/claude-0/s/054280334508/scratchpad/tiktok-media/pilot3"))
HDR = {"Authorization": "Key proxy-injects-real-key", "Content-Type": "application/json"}
RES_K = {"0.5K": 0.75, "1K": 1.0, "2K": 1.5, "4K": 2.0}


def spent():
    with USAGE.open() as f:
        return sum(float(r["usd"]) for r in csv.DictReader(f))


def req(url, body=None):
    data = json.dumps(body).encode() if body is not None else None
    r = urllib.request.Request(url, data=data, headers=HDR, method="POST" if data else "GET")
    try:
        with urllib.request.urlopen(r, timeout=300) as resp:
            return json.loads(resp.read())
    except urllib.error.HTTPError as e:
        sys.exit(f"fal: ошибка {e.code}: {e.read()[:800]!r}")


def data_uri(path):
    p = Path(path)
    mt = mimetypes.guess_type(p.name)[0] or "image/png"
    return f"data:{mt};base64," + base64.b64encode(p.read_bytes()).decode()


def run(model, body, usd, name, ext, prompt, key_extra):
    key = json.dumps([model, {k: v for k, v in body.items() if not str(v).startswith("data:") and k != "image_urls"},
                      key_extra], sort_keys=True)
    hsh = hashlib.sha1(key.encode()).hexdigest()[:8]
    out = MEDIA / "gen" / f"{name}_{hsh}.{ext}"
    if out.exists():
        print(out)
        return out
    total = spent()
    if total + usd > min(CAP_USD, TEST_CAP):
        sys.exit(f"fal: потолок — потрачено {total:.3f}, запрос {usd:.3f}, предел {min(CAP_USD, TEST_CAP):.3f}.")
    sub = req(f"https://queue.fal.run/{model}", body)
    for _ in range(400):
        st = req(sub["status_url"])
        if st.get("status") == "COMPLETED":
            break
        time.sleep(3)
    else:
        sys.exit("fal: не дождался результата")
    res = req(sub["response_url"])
    url = res["images"][0]["url"] if "images" in res else res["video"]["url"]
    with urllib.request.urlopen(url, timeout=300) as r:
        data = r.read()
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(data)
    meta = {"model": model, "request": {k: (v if not str(v).startswith("data:") else "<data uri>") for k, v in body.items()
                                        if k != "image_urls"}, "refs": key_extra, "result": res}
    out.with_suffix(".json").write_text(json.dumps(meta, indent=1))
    with USAGE.open("a", newline="") as f:
        csv.writer(f).writerow([datetime.date.today().isoformat(), model, "", "", "", f"{usd:.4f}",
                                sub.get("request_id", ""), out.name, prompt[:300]])
    print(f"fal: {out.name} ${usd:.3f} (итого по журналу ${spent():.3f})", file=sys.stderr, flush=True)
    print(out)
    return out


def img(name, prompt, refs=(), ar="9:16", res="1K", seed=1):
    model = "fal-ai/nano-banana-2/edit" if refs else "fal-ai/nano-banana-2"
    body = {"prompt": prompt, "aspect_ratio": ar, "resolution": res, "num_images": 1, "seed": seed,
            "output_format": "png"}
    if refs:
        body["image_urls"] = [data_uri(r) for r in refs]
    return run(model, body, 0.08 * RES_K[res], name, "png", prompt, [str(r) for r in refs])


def vid(name, image, prompt, dur=5, neg=None):
    model = "fal-ai/kling-video/v2.5-turbo/pro/image-to-video"
    body = {"prompt": prompt, "image_url": data_uri(image), "duration": str(dur), "cfg_scale": 0.5}
    if neg:
        body["negative_prompt"] = neg
    usd = 0.35 + 0.07 * (dur - 5)
    return run(model, body, usd, name, "mp4", prompt, [str(image), hashlib.sha1(Path(image).read_bytes()).hexdigest()[:8]])


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("kind", choices=["img", "vid"])
    ap.add_argument("--name", required=True)
    ap.add_argument("--prompt", required=True)
    ap.add_argument("--ref", action="append", default=[])
    ap.add_argument("--ar", default="9:16")
    ap.add_argument("--res", default="1K")
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--image")
    ap.add_argument("--dur", type=int, default=5)
    ap.add_argument("--neg")
    a = ap.parse_args()
    if a.kind == "img":
        img(a.name, a.prompt, a.ref, a.ar, a.res, a.seed)
    else:
        vid(a.name, a.image, a.prompt, a.dur, a.neg)
