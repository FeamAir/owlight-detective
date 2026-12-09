"""Decode the exact distance pass «dist» of render_sample_z2.gd (<VP>_v<k>_dist.png) → metres from the eye.

Format 2 (views.json "dist_code": 2, blue byte = 128): both bytes stay in 64…255. The opengl3 renderer does not
write dark codes as is: an unshaded ALBEDO code 1…56 comes out 0…55 (1…7 → 0), only 57…255 are exact. Format 1
(no "dist_code", blue 0: coarse byte R = floor(d/far·255), fine byte G) kept the coarse byte below 57 for anything
closer than ~3 m (far 14) — walls and floor came out up to ~0.35 m too near (study of zone 2, kitchen table fix in
builds/zone2-study-ref/kit1/eqdist2.py). Format 2: d = (hi + lo / N) / N · far, hi = R − 64, lo = G − 64, N = 191;
step far / N² (0.4 mm at far 14). R < 64 — no geometry (sky / background): 0, as in format 1.

  decode(rgb, far, meta=None) → float32 metres (same shape as rgb[..., 0])
  encode(d, far) → (R, G, B) bytes — the shader's math, for tests
"""
from __future__ import annotations

import numpy as np

BASE = 64          # render_sample_z2.gd DIST_BASE
N = 191            # render_sample_z2.gd DIST_N (digits 0…190 + carry → codes 64…255)
MARK = 128         # blue byte of format 2


def is_v2(rgb: np.ndarray, meta: dict | None = None) -> bool:
    if meta is not None and "dist_code" in meta:
        return int(meta["dist_code"]) == 2
    b = np.asarray(rgb)[..., 2]
    return bool((b == MARK).any())


def decode(rgb, far: float, meta: dict | None = None) -> np.ndarray:
    a = np.asarray(rgb).astype(np.float64)
    r, g = a[..., 0], a[..., 1]
    if not is_v2(a, meta):
        # format 1: exact only from ~3 m (far 14) on — re-render with render_sample_z2.gd for anything nearer
        return ((r + g / 255.0) / 255.0 * far).astype(np.float32)
    d = ((r - BASE) + (g - BASE) / N) / N * far
    return np.where(r >= BASE, d, 0.0).astype(np.float32)


def encode(d, far: float):
    """Same as the shader in render_sample_z2.gd dist_material (for tests)."""
    x = np.clip(np.asarray(d, np.float64) / far, 0.0, 0.99999) * N
    hi = np.floor(x)
    lo = np.floor((x - hi) * N + 0.5)
    return (BASE + hi).astype(int), (BASE + lo).astype(int), np.full(np.shape(hi), MARK, int)


if __name__ == "__main__":
    # self-test of the math: every distance 0…far round-trips within half a step
    far = 14.0
    d = np.linspace(0.05, far * 0.999, 200001)
    r, g, b = encode(d, far)
    assert r.min() >= BASE and g.min() >= BASE and r.max() <= 255 and g.max() <= 255
    err = np.abs(decode(np.stack([r, g, b], -1), far) - d).max()
    assert err <= far / N / N, err
    print(f"distcode ok: max error {err * 1000:.2f} mm (far {far} m)")
