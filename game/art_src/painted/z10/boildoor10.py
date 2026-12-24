#!/usr/bin/env python3
"""boildoor10.py KITDIR LAYFIX_OUT.png OUT.png — boilerdoor_open at VP-CEL-1 (П31), refined over layfix.py.
The surfaces the opened door uncovers are painted with the cellar's own painted materials: for each class the
painted-to-blockout ratio (P/A) is taken where that material already shows in the closed state (whitewashed brick
of the east wall, the vault, the stone floor), tiled, and multiplied by the blockout's light of the open state (B).
So the reveals and the passage walls are the same lime-washed brick, lit as the blockout lights them; the floor of
the passage the same flags; the boiler room beyond keeps its glow and takes the brick's grain."""
import sys
import numpy as np, cv2
from PIL import Image
kit, lf, out = sys.argv[1:4]
d = f"{kit}/boilerdoor_open_at_VP-CEL-1"
rd = lambda f: np.asarray(Image.open(f"{d}/{f}").convert("RGB"), np.float32)
P, A, B = rd("painted.png"), rd("base.png"), rd("patch.png")
L = np.asarray(Image.open(lf).convert("RGBA"), np.float32)
H, W = B.shape[:2]
yy, xx = np.mgrid[0:H, 0:W]
ratio = (P + 4) / (A + 4)
def tile(y0, y1, x0, x1, ty, tx):
    """ratio texture from the closed state's rows y0:y1, cols x0:x1, tiled onto (ty, tx) index arrays"""
    t = ratio[y0:y1, x0:x1]
    return t[(ty - y0) % (y1 - y0) if ty is not None else 0, (tx - x0) % (x1 - x0)]
near = lambda c, tol: (np.abs(B - np.float32(c)).max(2) < tol)
gB = B.mean(2)
inside = (xx > 140) & (xx < 775)
frame = near((42, 43, 40), 4) | near((41, 42, 39), 4)
reveal = inside & (gB > 92) & (yy > 300) & (yy < 1365) & ~frame
pwall = inside & (near((54, 49, 43), 5) | near((53, 49, 42), 5) | near((53, 48, 42), 5) | near((47, 42, 37), 5) | near((46, 42, 36), 5)) & (yy > 330)
pfloor = inside & (yy > 1240) & (yy < 1370) & (gB > 48) & (gB < 72) & ~frame & ~pwall
soffit = inside & (yy > 255) & (yy < 400) & ~frame & ~reveal & ~pwall & (gB > 36)
far = (xx > 300) & (xx < 640) & (yy >= 380) & (yy < 1245) & ~frame & ~reveal & ~pwall
outp = L[..., :3].copy()
# brick of the east wall (closed state, right of the frame): same rows → same courses
ty, tx = yy, xx
brick = tile(190, 1350, 800, 955, ty, tx)
vault = tile(0, 160, 0, W, ty, tx)
flags = tile(1420, 1595, 0, W, ty, tx)
def put(mask, tex, k=1.0):
    outp[mask] = (tex * B * k)[mask]
lime = cv2.GaussianBlur(brick, (0, 0), 22)                # the reveals and the passage are lime-plastered: the
lime = lime * (1 + 0.06 * cv2.GaussianBlur(np.random.default_rng(31).standard_normal((H, W)).astype(np.float32), (0, 0), 2)[..., None]
              + 0.07 * cv2.GaussianBlur(np.random.default_rng(32).standard_normal((H, W)).astype(np.float32), (0, 0), 9)[..., None] * 4)
warm = np.float32([1.08, 1.0, 0.86])                    # wash's mottling without the courses; warm in the shade
put(reveal, lime * warm)
put(pwall, lime * warm, 0.92)
put(soffit, cv2.GaussianBlur(vault, (0, 0), 4) * warm)
put(pfloor, np.median(flags.reshape(-1, 3), 0) * lime / np.median(lime.reshape(-1, 3), 0) * warm)   # worn flags: the floor's tone, the wash's mottling
# the boiler room: keep its colour (layfix), take only the brick grain (ratio normalised to 1)
g = brick.mean(2, keepdims=True); g = g / np.median(g)
red = far & (B[..., 0] - B[..., 2] > 40) & (yy < 830)
outp[red] = (L[..., :3] * np.clip(g, 0.75, 1.25))[red]
# the cellar floor in front: the painted flags, relit by the open state (the glow falls out of the doorway)
gA = A.mean(2)
rl = cv2.GaussianBlur(np.log((gB + 8) / (gA + 8)), (0, 0), 10)
front = (yy >= 1366) & ~frame
outp[front] = (P * np.exp(np.clip(rl, -1, 1))[..., None])[front]
# soften class seams
cls = (reveal | pwall | soffit | pfloor | red | front).astype(np.float32)
edge = cv2.morphologyEx(cls, cv2.MORPH_GRADIENT, np.ones((3, 3), np.uint8)) > 0
bl = cv2.GaussianBlur(outp, (0, 0), 1.0)
outp[edge] = bl[edge]
Image.fromarray(np.dstack([np.clip(outp, 0, 255), L[..., 3]]).astype(np.uint8), "RGBA").save(out)
print({k: int(v.sum()) for k, v in dict(reveal=reveal, pwall=pwall, soffit=soffit, pfloor=pfloor, far=far).items()})
