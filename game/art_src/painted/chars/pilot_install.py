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
arg = lambda k: sys.argv[sys.argv.index(k) + 1] if k in sys.argv else None
if not (M / f"{name}.raw.png").exists() and not (M / f"{name}.blockout.raw.png").exists():
    # a sprite the blockout scene script draws straight into assets/people (no raw render): that picture is the
    # blockout; its opaque part is the figure, the soft rest its shadow
    A0 = Image.open(M.parents[2] / "assets" / "people" / f"{name}.png").convert("RGBA")
    A0.save(M / f"{name}.blockout.raw.png"); A0.save(M / f"{name}.blockout.occ.png")
    Image.fromarray(((np.asarray(A0)[..., 3] > 200) * 255).astype(np.uint8), "L").save(M / f"{name}.blockout.S.png")
rl0 = M / f"{name}.relit.png"                        # an IC-Light colouring of the blockout figure (zone 1): it is the
if rl0.exists() and not (M / f"{name}.blockout.relit.png").exists():   # blockout's, kept aside — sprite_match would
    shutil.move(rl0, M / f"{name}.blockout.relit.png")                 # paint its colours over the new figure
elif rl0.exists() and "--relit" not in sys.argv:
    rl0.unlink()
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
Image.fromarray(np.clip(C, 0, 255).astype(np.uint8), "RGBA").save(Path(__file__).parent / f"{name}.final.png")
if arg("--move"):                                    # --move x0,y0,x1,y1,dx: shift a part (the doctor's bag) sideways
    x0, y0, x1, y1, dx = map(int, arg("--move").split(","))
    part = C[y0:y1, x0:x1].copy(); C[y0:y1, x0:x1, 3] = 0
    pa = part[..., 3:] / 255; dst = C[y0:y1, x0 + dx:x1 + dx]
    dst[..., :3] = dst[..., :3] * (1 - pa) + part[..., :3] * pa; dst[..., 3] = np.maximum(dst[..., 3], part[..., 3])
a = C[..., 3] > 20; ys, xs = np.nonzero(a); x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
C = C[y0:y1, x0:x1]
fy, fx = np.nonzero(S > 0.5); bx0, bx1, by0, by1 = fx.min(), fx.max() + 1, fy.min(), fy.max() + 1
sc = (by1 - by0) / C.shape[0]                        # the blockout figure's height (director 28.12); wider: cropped
nw, nh = max(1, round(C.shape[1] * sc)), max(1, round(C.shape[0] * sc))
Cs = cv2.resize(C, (nw, nh), interpolation=cv2.INTER_AREA)
Cs[..., :3] = Cs[..., :3] / np.maximum(Cs[..., 3:] / 255, 1e-3)                # un-premultiply the soft edge
cx = (bx0 + bx1) / 2; ox = int(round(cx - nw / 2)) if nw > w else int(round(np.clip(cx - nw / 2, 0, w - nw))); oy = by1 - nh
F = np.zeros((h, w, 4), np.float32)
sx0, dx0 = max(0, -ox), max(0, ox); sy0, dy0 = max(0, -oy), max(0, oy)
cw_, ch_ = min(nw - sx0, w - dx0), min(nh - sy0, h - dy0)
F[dy0:dy0 + ch_, dx0:dx0 + cw_] = Cs[sy0:sy0 + ch_, sx0:sx0 + cw_]
fa = F[..., 3] / 255
occluded = (S > 0.5) & (occ[..., 3] < 8) & (raw[..., 3] > 8)                    # the blockout's occluders
shadow = (raw[..., 3] / 255) * (S <= 0.5)
shadow[:int(by1 - 0.1 * (by1 - by0))] = 0       # only the contact shadow at the feet, not a blockout's soft glow round it
if "--no-shadow" in sys.argv:                    # a blockout drawn straight into assets/people (no raw render): its soft
    shadow[:] = 0                                # edge is the old figure's cone, not a shadow; sprite_match casts its own
na = np.maximum(fa, shadow * (fa < 0.02))
out_raw = np.dstack([np.where(fa[..., None] > 0.02, F[..., :3], raw[..., :3]), na * 255])
out_occ = out_raw.copy(); out_occ[..., 3] = np.where(occluded, 0, out_raw[..., 3])
if "--hide-from-row" in sys.argv:            # a whole-width occluder (a bed, a table) the old figure sat behind: every row
    r0 = int(arg("--hide-from-row"))         # from r0 down is behind it, also where the new figure is wider than the old
    out_occ[r0:, :, 3] = 0
Image.fromarray(np.clip(out_raw, 0, 255).astype(np.uint8), "RGBA").save(M / f"{name}.raw.png")
Image.fromarray(np.clip(out_occ, 0, 255).astype(np.uint8), "RGBA").save(M / f"{name}.occ.png")
Image.fromarray((np.clip(fa, 0, 1) * 255).astype(np.uint8), "L").save(M / f"{name}.S.png")
if arg("--relit"):                                   # relit (sprite_match's IC-Light hook: colours as given, alpha from
    k, warm = float(arg("--relit")), np.array([1.08, 1.0, 0.88], np.float32)   # .occ): the scene's warm lamp light
    rl = out_raw.copy(); rl[..., :3] = np.clip(rl[..., :3] * k * warm, 0, 255)
    Image.fromarray(rl.astype(np.uint8), "RGBA").save(M / f"{name}.relit.png")
print(name, "fitted", (nw, nh), "at", (ox, oy), "in", (w, h), "occluded px", int(occluded.sum()))
