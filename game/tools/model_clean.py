#!/usr/bin/env python3
"""Art pilot 01: clean-up of a generated model (image-to-3D, fal) before it goes into the scene.

image-to-3D bakes the concept's studio light into the colour texture (dark backs, bright fronts) — in our scene the
figure gets its light from the sun and the sky, so the baked light is flattened: the luminance is divided by its
blurred version (large-scale light) and pulled to the texture's median, the hue kept; a little saturation back for
the «matte paint» look (designer 1.1). Geometry is kept as generated (≈ 8–10 k triangles: fine for the sprites).

  python3 game/tools/model_clean.py IN.glb OUT.glb [--flatten 0.7] [--sat 1.08] [--lift 0.0]
"""
from __future__ import annotations

import argparse
import io
import json
import struct
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter


def read_glb(p: Path) -> tuple[dict, bytes]:
    b = p.read_bytes()
    jl = struct.unpack("<I", b[12:16])[0]
    j = json.loads(b[20:20 + jl])
    off = 20 + jl
    bl = struct.unpack("<I", b[off:off + 4])[0]
    return j, b[off + 8:off + 8 + bl]


def write_glb(p: Path, j: dict, bin_: bytes) -> None:
    js = json.dumps(j, separators=(",", ":")).encode()
    js += b" " * (-len(js) % 4)
    bin_ += b"\0" * (-len(bin_) % 4)
    total = 12 + 8 + len(js) + 8 + len(bin_)
    out = struct.pack("<III", 0x46546C67, 2, total) + struct.pack("<II", len(js), 0x4E4F534A) + js
    out += struct.pack("<II", len(bin_), 0x004E4942) + bin_
    p.write_bytes(out)


def flatten(img: Image.Image, k: float, sat: float, lift: float) -> Image.Image:
    a = np.asarray(img.convert("RGB"), dtype=np.float32) / 255.0
    lum = a @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
    blur = np.asarray(Image.fromarray((lum * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(48)), dtype=np.float32) / 255.0
    med = float(np.median(lum[lum > 0.02])) if (lum > 0.02).any() else 0.5
    target = lum / np.maximum(blur, 0.04) * med                   # the light of the concept divided out
    new_l = lum * (1 - k) + np.clip(target, 0, 1) * k + lift
    ratio = (new_l / np.maximum(lum, 1e-3))[..., None]
    out = a * ratio
    grey = out.mean(axis=2, keepdims=True)
    out = grey + (out - grey) * sat
    return Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("src")
    ap.add_argument("dst")
    ap.add_argument("--flatten", type=float, default=0.7)
    ap.add_argument("--sat", type=float, default=1.08)
    ap.add_argument("--lift", type=float, default=0.0)
    a = ap.parse_args()
    j, bin_ = read_glb(Path(a.src))
    views = j["bufferViews"]
    chunks = [bin_[v.get("byteOffset", 0):v.get("byteOffset", 0) + v["byteLength"]] for v in views]
    base = set()                                          # only the colour textures (not normal / roughness maps)
    for m in j.get("materials", []):
        t = (m.get("pbrMetallicRoughness") or {}).get("baseColorTexture")
        if t is not None:
            base.add(j["textures"][t["index"]]["source"])
    for n, im in enumerate(j.get("images", [])):
        if n not in base:
            continue
        i = im["bufferView"]
        tex = flatten(Image.open(io.BytesIO(chunks[i])), a.flatten, a.sat, a.lift)
        buf = io.BytesIO()
        tex.save(buf, "PNG", optimize=True)
        chunks[i] = buf.getvalue()
        im["mimeType"] = "image/png"
    new = b""
    for v, c in zip(views, chunks):
        new += b"\0" * (-len(new) % 4)
        v["byteOffset"] = len(new)
        v["byteLength"] = len(c)
        new += c
    j["buffers"][0]["byteLength"] = len(new) + (-len(new) % 4)
    write_glb(Path(a.dst), j, new)
    tris = sum(j["accessors"][p["indices"]]["count"] // 3 for m in j["meshes"] for p in m["primitives"] if "indices" in p)
    print(f"{a.dst}: {tris} triangles, {len(base)} colour texture(s) flattened")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
