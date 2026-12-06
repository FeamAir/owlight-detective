"""pastediff.py SRC OUT YAW PITCH FOV EDIT TAG [x0 y0 x1 y1] — write a Kontext edit of a panorama view back where it
differs from the view (aligned by scale+shift first), inside an optional region (fractions of the view)."""
import sys, numpy as np
sys.path.insert(0, "/home/user/owlight-detective/game/art_src/painted/r10"); import vlib
from PIL import Image
from scipy import ndimage
import align, os
src, out, yaw, pitch, fov, edit, tag = sys.argv[1:8]; yaw, pitch, fov = float(yaw), float(pitch), float(fov)
reg = [float(a) for a in sys.argv[8:12]] if len(sys.argv) > 11 else [0, 0, 1, 1]
S = 1024
pano = np.asarray(Image.open(src).convert("RGB"), np.float32)
v = vlib.view(pano, yaw, pitch, fov, S, S)
Image.fromarray(np.clip(v, 0, 255).astype(np.uint8)).save(f"{tag}_v.png")
E = Image.open(edit).convert("RGB").resize((S, S), Image.LANCZOS)
# alignment (edit → view)
er = align.edges(Image.fromarray(v.astype(np.uint8)), 400); h, w = er.shape; best = None
for s in np.arange(0.9, 1.12, 0.01):
    Es = E.resize((round(S * s), round(S * s)), Image.LANCZOS); ep = align.edges(Es, round(400 * s))
    H2, W2 = h + ep.shape[0], w + ep.shape[1]
    c = np.fft.irfft2(np.fft.rfft2(er, (H2, W2)) * np.conj(np.fft.rfft2(ep, (H2, W2))), (H2, W2))
    i = np.unravel_index(np.argmax(c), c.shape)
    dy = i[0] if i[0] < H2 // 2 else i[0] - H2; dx = i[1] if i[1] < W2 // 2 else i[1] - W2
    if best is None or c[i] > best[0]: best = (c[i], s, dx * S / 400, dy * S / 400)
_, s, dx, dy = best
import os
if os.environ.get("NOALIGN"): s, dx, dy = 1.0, 0.0, 0.0
print(f"align s={s:.2f} dx={dx:.0f} dy={dy:.0f}")
Es = E.resize((round(S * s), round(S * s)), Image.LANCZOS)
C = Image.fromarray(v.astype(np.uint8)); C.paste(Es, (int(round(dx)), int(round(dy))))
e = np.asarray(C, np.float32)
valid = np.zeros((S, S), bool); x0, y0 = max(0, int(round(dx))), max(0, int(round(dy)))
valid[y0:min(S, int(round(dy)) + Es.height), x0:min(S, int(round(dx)) + Es.width)] = True
d = ndimage.gaussian_filter(np.abs(e - v).mean(-1), 3)
m = (d > 14) & valid
m = ndimage.binary_opening(m, iterations=2); m = ndimage.binary_closing(m, iterations=6)
m = ndimage.binary_dilation(m, iterations=10) & valid
r = np.zeros((S, S), bool); r[int(reg[1] * S):int(reg[3] * S), int(reg[0] * S):int(reg[2] * S)] = True
m &= ndimage.binary_erosion(valid, iterations=12) & r
if os.environ.get("FULL"): m = r & ndimage.binary_erosion(valid, iterations=12)
# luminance match in a ring
ring = ndimage.binary_dilation(m, iterations=25) & ~ndimage.binary_dilation(m, iterations=3) & valid
g = np.clip(v[ring].mean(0) / np.maximum(e[ring].mean(0), 1), 0.8, float(os.environ.get("GMAX", 1.25))) if ring.sum() > 500 else 1.0
e = e * g
wgt = ndimage.gaussian_filter(m.astype(np.float32), float(os.environ.get("FEATH", 6))) * m.max()
res = vlib.back(pano, e, wgt, yaw, pitch, fov, S, S, feather=0)
Image.fromarray(np.clip(res, 0, 255).astype(np.uint8)).save(out)
Image.fromarray(np.clip(vlib.view(res, yaw, pitch, fov, S, S), 0, 255).astype(np.uint8)).save(f"{tag}_chk.jpg")
Image.fromarray((m * 255).astype(np.uint8)).save(f"{tag}_m.png")
print("pasted", int(m.sum()), "gain", np.round(g, 2))
