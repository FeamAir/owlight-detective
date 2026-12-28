#!/usr/bin/env python3
"""pilot_install.py NAME CUT.png [--pincenez] — the characters pilot (artist 2, 28.12): a painted figure (fal Kontext
from the reference sheet + the blockout frame, background cut by BiRefNet) put in place of the blockout render that
sprite_match.py reads: masks/NAME.raw.png / .occ.png / .S.png. The figure is fitted to the blockout figure's box
(same height, feet on the same line, centred on it); occlusion the blockout had is kept (pixels of the old figure
missing from .occ stay cut), the blockout's own contact shadow pixels stay. The blockout files are kept once as
masks/NAME.blockout.{raw,occ,S}.png (the «before» and the way back).
--pincenez: the doctor's pince-nez on a ribbon, drawn by hand (the generator kept dropping or turning it into glasses)."""
import sys, shutil, numpy as np, cv2
from pathlib import Path
from PIL import Image
M = Path(__file__).resolve().parents[1] / "masks"
name, cut = sys.argv[1], sys.argv[2]
for k in ("raw", "occ", "S"):
    b = M / f"{name}.blockout.{k}.png"
    if not b.exists():
        shutil.copy(M / f"{name}.{k}.png", b)
raw = np.asarray(Image.open(M / f"{name}.blockout.raw.png").convert("RGBA")).astype(np.float32)
occ = np.asarray(Image.open(M / f"{name}.blockout.occ.png").convert("RGBA")).astype(np.float32)
S = np.asarray(Image.open(M / f"{name}.blockout.S.png").convert("L")).astype(np.float32) / 255
h, w = S.shape
C = np.asarray(Image.open(cut).convert("RGBA")).astype(np.float32)
if "--pincenez" in sys.argv:                         # eyes of the chosen picture (832×1248), lenses + bridge + ribbon
    s = 4; H0, W0 = C.shape[:2]; L = np.zeros((H0 * s, W0 * s), np.uint8)
    for cx in (375, 421):
        cv2.ellipse(L, (cx * s, 234 * s), (12 * s, 9 * s), 0, 0, 360, 255, 2 * s)
    cv2.line(L, (387 * s, 232 * s), (409 * s, 232 * s), 255, 2 * s)
    pts = np.array([[363, 238], [358, 270], [360, 310], [368, 350], [376, 392]], np.int32) * s
    cv2.polylines(L, [pts], False, 255, 2 * s)
    L = cv2.resize(L.astype(np.float32), (W0, H0), interpolation=cv2.INTER_AREA)[..., None] / 255
    C[..., :3] = C[..., :3] * (1 - L * 0.85) + np.array([34, 28, 26], np.float32) * L * 0.85
    gl = np.zeros((H0, W0), np.float32)                                          # a faint glint on the glass
    for cx in (371, 417):
        cv2.circle(gl, (cx, 230), 2, 1.0, -1)
    C[..., :3] += cv2.GaussianBlur(gl, (0, 0), 1.2)[..., None] * 70
Image.fromarray(np.clip(C, 0, 255).astype(np.uint8), "RGBA").save(Path(__file__).parent / f"{name.split('@')[0]}_final.png")
a = C[..., 3] > 20; ys, xs = np.nonzero(a); x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
C = C[y0:y1, x0:x1]
fy, fx = np.nonzero(S > 0.5); bx0, bx1, by0, by1 = fx.min(), fx.max() + 1, fy.min(), fy.max() + 1
sc = min((by1 - by0) / C.shape[0], w / C.shape[1])
nw, nh = max(1, round(C.shape[1] * sc)), max(1, round(C.shape[0] * sc))
Cs = cv2.resize(C, (nw, nh), interpolation=cv2.INTER_AREA)
Cs[..., :3] = Cs[..., :3] / np.maximum(Cs[..., 3:] / 255, 1e-3)                # un-premultiply the soft edge
cx = (bx0 + bx1) / 2; ox = int(round(np.clip(cx - nw / 2, 0, w - nw))); oy = by1 - nh
F = np.zeros((h, w, 4), np.float32); F[oy:oy + nh, ox:ox + nw] = Cs[: h - oy, : w - ox]
fa = F[..., 3] / 255
occluded = (S > 0.5) & (occ[..., 3] < 8) & (raw[..., 3] > 8)                    # the blockout's occluders
shadow = (raw[..., 3] / 255) * (S <= 0.5)
na = np.maximum(fa, shadow * (fa < 0.02))
out_raw = np.dstack([np.where(fa[..., None] > 0.02, F[..., :3], raw[..., :3]), na * 255])
out_occ = out_raw.copy(); out_occ[..., 3] = np.where(occluded, 0, out_raw[..., 3])
Image.fromarray(np.clip(out_raw, 0, 255).astype(np.uint8), "RGBA").save(M / f"{name}.raw.png")
Image.fromarray(np.clip(out_occ, 0, 255).astype(np.uint8), "RGBA").save(M / f"{name}.occ.png")
Image.fromarray((np.clip(fa, 0, 1) * 255).astype(np.uint8), "L").save(M / f"{name}.S.png")
print(name, "fitted", (nw, nh), "at", (ox, oy), "in", (w, h), "occluded px", int(occluded.sum()))
