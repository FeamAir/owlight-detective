#!/usr/bin/env python3
"""Brief 98: bookcase_open on VP-STUDY-1/2 — the case now swings on its NORTH post, its south end out into the study,
and the whole doorway behind it reads. The old layer (the case moved by a homography, z10/bookwarp.py) cannot be
carried over: from these views the turned case is seen end-on. Painted here on the blockout of the new state
(render_patches.sh --kit): every surface keeps the blockout's outline and light, its colour and grain come from the
painted study (painted.png, the panorama through the same camera): olive plaster over the dark wainscot with its rail
(the rail line runs to the wall's vanishing point, found from the blockout's ceiling and floor lines), honey parquet,
the red rug; the doorway's jambs and lintel in lime plaster, the shaft's back wall dark stone with the lantern glow;
the case's end and cornice in the painted case's mahogany. Unchanged pixels stay the painted ones. No AI.
bookcase98_q1.py KITDIR NAME CASE_X OUT.png [xa,xb,ceil_a,ceil_b,floor_a,floor_b]"""
import sys
import os
import cv2
import numpy as np
import yaml
from PIL import Image
from scipy import ndimage
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import passage98_q1 as passage
kit, name, case_x, out = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4]
d = f"{kit}/{name}"
VIEWS = {   # the painted closed case's outline (it is larger than the blockout's: all of it goes), the wall edges by
            # hand where the ceiling leaves the frame, and the shelves' quad: painted (closed) -> new front (STUDY-2 sees it)
    "bookcase_open_at_VP-STUDY-1": {"case": [(55, 145), (382, 226), (378, 462), (102, 567), (90, 190)]},
    "bookcase_open_at_VP-STUDY-2": {"case": [(76, 126), (672, 188), (642, 638), (118, 742), (94, 190)],
                                    "edges": (90, 150, 2, 15, 721, 708),
                                    "front": ([(155, 240), (588, 238), (585, 640), (165, 695)],
                                              [(531, 178), (598, 242), (597, 622), (531, 776)])}}
V = VIEWS[name]
rd = lambda f: np.asarray(Image.open(f"{d}/{f}").convert("RGB"), np.float32)
P, A, B = rd("painted.png"), rd("base.png"), rd("patch.png")
alpha = np.asarray(Image.open(f"{d}/alpha.png").convert("L"))
mesh = np.asarray(Image.open(f"{d}/mask_meshes.png").convert("L")) > 128
H, W = alpha.shape
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
rng = np.random.default_rng(98)
def nz(s, sx=None):
    n = ndimage.gaussian_filter(rng.standard_normal((H, W)).astype(np.float32), (s, sx or s))
    return n / (np.abs(n).max() + 1e-6)
LB = ndimage.gaussian_filter(B.mean(-1), 1.2)
poly = np.zeros((H, W), np.uint8)
cv2.fillPoly(poly, [np.int32(VIEWS[name]["case"])], 1)
poly = ndimage.binary_dilation(poly > 0, iterations=9)
changed = (alpha > 0) | poly                # all of the layer is painted anew (the blockout diff misses look-alikes)
alpha = np.maximum(alpha, (cv2.GaussianBlur(poly.astype(np.float32), (0, 0), 1.5) * 255).astype(np.uint8))
# the wall's horizontal lines: ceiling and floor edges in the blockout, two columns at the left (unchanged wall)
def edges(x):
    col = ndimage.gaussian_filter1d(B[:, x].mean(-1), 1.0)
    g = np.abs(np.diff(col))
    top = int(np.argmax(g[: H // 3]))
    bot = int(H // 2 + np.argmax(g[H // 2: H - 20]))
    return top, bot
xa, xb = 4, 40
(ta, ba), (tb, bb) = edges(xa), edges(xb)
if "edges" in V:
    xa, xb, ta, tb, ba, bb = V["edges"]
sc, sf = (tb - ta) / (xb - xa), (bb - ba) / (xb - xa)
ceil = lambda x: ta + sc * (x - xa)
floor = lambda x: ba + sf * (x - xa)
vx = xa + (ba - ta) / (sc - sf)
vy = ceil(vx)
# the wainscot top on the painted wall at the left: the plaster → dark wood step
colP = ndimage.gaussian_filter1d(P[:, 12].mean(-1), 2.0)
ys = np.arange(int(ceil(12)) + 20, int(floor(12)) - 5)
wy = int(ys[np.argmin(np.diff(colP[ys]))])
def through_vp(x0, y0):
    return lambda x: y0 + (vy - y0) * (x - x0) / (vx - x0)
wain = through_vp(12, wy)
print(name, "ceiling/floor", (ta, ba), (tb, bb), "VP", (round(vx), round(vy)), "wainscot y@12", wy)
# colours from the painted room (unchanged pixels)
un = (alpha == 0) & ~poly
def med(mask, img=P):
    v = img[mask]
    return np.median(v, 0) if v.size else None
plaster = med(un & (yy < wain(xx) - 6) & (yy > ceil(xx) + 6) & (xx < 60))
wainc = med(un & (yy > wain(xx) + 6) & (yy < floor(xx) - 4) & (xx < 60))
isrug = (B[..., 0] > 1.6 * B[..., 1]) & (B[..., 0] > 70)
parq = med(un & (yy > floor(xx) + 6) & ~isrug & (P[..., 0] > 1.3 * P[..., 2]) & (P[..., 0] < 1.9 * P[..., 1]))
rugc = med(un & isrug & (P[..., 0] > 1.8 * P[..., 1]))
casec = med(poly & (P[..., 0] > 1.4 * P[..., 2]) & (P.mean(-1) < 110) & (P.mean(-1) > 35) & (P[..., 0] < 1.9 * P[..., 1]))
if casec is None:
    casec = np.array([90, 54, 29], np.float32)
lime = np.array([196, 188, 166], np.float32)
stone = np.array([70, 61, 51], np.float32)
print(" plaster", plaster, "wainscot", wainc, "parquet", parq, "rug", rugc, "case", casec)
def shade(mask, ref_mask=None):
    ref = np.median(LB[ref_mask if ref_mask is not None else mask]) if (ref_mask if ref_mask is not None else mask).any() else 1
    return np.clip(LB / max(ref, 1.0), 0.3, 2.2)[..., None]
o = P.copy()
wall_ref_un = un & (yy > ceil(xx) + 6) & (yy < floor(xx) - 4) & (xx < 60)
flo_ref_un = un & (yy > floor(xx) + 6) & ~isrug
case = mesh & (xx >= case_x) & changed
inop = mesh & (xx < case_x) & changed
bright = changed & ~mesh & (LB > 1.45 * np.median(LB[wall_ref_un]))
rest = changed & ~mesh & ~bright
wallm = rest & (yy <= floor(xx))
flom = rest & (yy > floor(xx))
# the wall: plaster / rail / wainscot by the rail line; the light continues the painted wall round it (inpainted)
fillm = (wallm | flom | bright | inop | case).astype(np.uint8) * 255
inp = cv2.inpaint(np.clip(P, 0, 255).astype(np.uint8), fillm, 7, cv2.INPAINT_TELEA).astype(np.float32)
Linp = ndimage.gaussian_filter(inp.mean(-1), 4)
wl = wain(xx)
isw = (yy < wl - 4)
base = np.where(isw[..., None], plaster, wainc)
sw = np.clip(LB / max(np.median(LB[wall_ref_un]), 1.0), 0.5, 1.6)
lum = np.where(isw, np.clip(Linp / plaster.mean(), 0.6, 1.4), sw)[..., None]   # the wainscot takes the blockout's light
pl = plaster * (1 + 0.05 * nz(2)[..., None] + 0.05 * nz(25)[..., None])
wn = wainc * (1 + 0.16 * nz(0.8, 9)[..., None])
rail = wainc * 1.9
wall = np.where((yy < wl - 4)[..., None], pl, np.where((yy < wl + 3)[..., None], rail, wn))
o[wallm] = (wall * lum)[wallm]
# the floor: parquet, the rug where the blockout has it
s = shade(flom, flo_ref_un)
pq = parq * (1 + 0.10 * nz(1.2, 6)[..., None] + 0.04 * nz(20)[..., None])
fl = np.where(isrug[..., None], rugc * (1 + 0.06 * nz(2)[..., None]), pq)
o[flom] = (fl * s)[flom]
# the doorway's jambs and lintel: lime plaster in the blockout's light
s = shade(bright)
tint = np.clip(B / np.maximum(B.mean(-1, keepdims=True), 1), 0.7, 1.4) ** 0.6     # the lantern's warmth from the blockout
o[bright] = (lime * tint * (1 + 0.06 * nz(1.5)[..., None] + 0.09 * nz(18)[..., None]) * s * 0.7)[bright]
# inside: the shaft's back wall, its floor hole and sill
s = shade(inop)
st = stone * (1 + 0.12 * nz(3)[..., None] + 0.08 * nz(14)[..., None])
o[inop] = (st * tint * s)[inop]
# the case end and cornice: mahogany, vertical grain, a lit arris on the left
s = shade(case)
cw = casec * 0.85 * (1 + 0.14 * nz(0.7, 14)[..., None] + 0.05 * nz(10)[..., None])
o[case] = (cw * s)[case]
ed = case & ~ndimage.binary_erosion(case, iterations=1) & (xx < ndimage.maximum_filter(np.where(case, xx, 0), 9) - 6)
if "front" in V:                            # the shelves with their painted books, carried to the turned front
    qa, qb = (np.float32(q) for q in V["front"])
    Hm = cv2.getPerspectiveTransform(qa, qb)
    Pw = cv2.warpPerspective(P, Hm, (W, H), flags=cv2.INTER_LINEAR)
    fm = np.zeros((H, W), np.uint8); cv2.fillPoly(fm, [np.int32(qb)], 1)
    fm = (fm > 0) & case
    o[fm] = (Pw * 0.72)[fm]
# the way through (passage98_q1): each pixel's ray from the viewpoint's eye, as render_patches.gd framed the layer
EYES = {"bookcase_open_at_VP-STUDY-1": (12.8, 1.55, -51.0), "bookcase_open_at_VP-STUDY-2": (15.1, 1.55, -49.45)}
ent = [e for e in yaml.safe_load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../data/world/patch_layers.yaml")))["patches"]["bookcase_open"]["shown_in"] if e.get("image") == name][0]
cam = ent["cam"]; r0x, r0y, r1x, r1y = cam["rect"]
eye = np.array(EYES[name]); ctr = np.array([10.7, 1.0, -53.75])
fw = (ctr - eye) / np.linalg.norm(ctr - eye); rt = np.cross(fw, [0, 1, 0]); rt /= np.linalg.norm(rt); upv = np.cross(rt, fw)
fxp = r0x + (xx + 0.5) / W * (r1x - r0x); fyp = r0y + (yy + 0.5) / H * (r1y - r0y)
rays = fw + ((2 * fxp - 1) * cam["tx"])[..., None] * rt + ((1 - 2 * fyp) * cam["ty"])[..., None] * upv
rays /= np.linalg.norm(rays, axis=-1, keepdims=True)
o, pm = passage.paint(o, eye, rays, case)
print(" passage px", int(pm.sum()))
left = bright & ~pm                          # lit bits outside the way through: the lantern's pool on the parquet, the cut's edge
lf = left & (yy > floor(xx)); lw = left & ~lf
o[lf] = (parq * (1 + 0.10 * nz(1.2, 6)[..., None]) * np.clip(LB / max(np.median(LB[flo_ref_un]), 1), 0.6, 1.5)[..., None])[lf]
o[lw] = (plaster * 0.85 * (1 + 0.05 * nz(2)[..., None]) * np.clip(LB / max(np.median(LB[wall_ref_un]), 1), 0.5, 1.3)[..., None])[lw]
synth = cv2.GaussianBlur(o, (0, 0), 0.6)
o = np.where(changed[..., None], synth, P)
o[ed & (xx < case_x + 40)] *= 1.25
Image.fromarray(np.dstack([np.clip(o, 0, 255), alpha]).astype(np.uint8), "RGBA").save(out)
