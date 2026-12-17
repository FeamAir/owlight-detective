"""GARD-1 day: put back the dusk painting's trees, hedge (with gate) and the right-hand house, graded to daylight.

The flux day pass turned the crowns brown and furry, the hedge into a grey lichen wall and changed the house roof.
Brief 66 wants the same place as the accepted dusk pano, so these objects come straight from the dusk painting:
Lab grade per region (L: level/contrast to a daylight target, b: blue cast removed), the sky stays the day's,
lit windows go dark, the drawn day lanterns and the plaque stay as they are.

  python3 gardfix5.py DUSK.jpg DAY.jpg SKY_MASK.png GROUND_MASK.png LIT_MASK.png GEOMETRY_MASK.png OUT.png
(GEOMETRY_MASK: blockout has geometry, from pano_geom for VP-GARD-1-DAY)
"""
import sys

import cv2
import numpy as np

dusk, day, skyf, grf, litf, geof, out = sys.argv[1:8]
D = cv2.imread(dusk)
Y = cv2.imread(day)
H, W = Y.shape[:2]


def up(f):
    m = cv2.imread(f, 0)
    return cv2.resize(m, (W, H), interpolation=cv2.INTER_LINEAR).astype(np.float32) / 255


sky = up(skyf)
ground = up(grf)
lit = up(litf)

# region: (x0, y0, x1, y1), L target mean, contrast, b target
REG = [
    ((840, 430, 1345, 960), 92, 2.1, 140),     # left tree crown and upper trunk
    ((2715, 530, 3325, 930), 92, 2.1, 140),    # right tree crown
    ((1195, 870, 2925, 1310), 100, 1.9, 138),  # hedge + gate + finials
    ((3610, 470, 4096, 1135), 118, 1.6, 133),  # right house + bush
    ((0, 430, 905, 1135), 120, 2.6, 132),      # left house with its wing
]
KEEP = [  # stays the day's: lanterns (drawn), plaque
    (1680, 690, 1770, 830), (3262, 880, 3322, 960), (2398, 1026, 2506, 1102),
    (20, 705, 95, 812),  # Ida's window (day-only, see day5b)
    (1935, 835, 2165, 1275),  # the gate (relit dusk already in the day pass; its scrollwork is finer than any sky mask)
]

# the shaded west end of the hedge is dark JPEG blocks in the dusk, the grade would amplify them:
# denoise it and give it the leaf texture of the lit hedge face left of the gate (mirrored tiles)
ex0, ey0, ex1, ey1 = 1200, 900, 1705, 1300
Dn = cv2.fastNlMeansDenoisingColored(D[ey0:ey1, ex0:ex1], None, 7, 7, 7, 21).astype(np.float32)
don = D[960:1240, 1760:1930].astype(np.float32)
hp = don - cv2.GaussianBlur(don, (0, 0), 5)
row = np.hstack([hp, hp[:, ::-1]] * 3)
tile = np.vstack([row, row[::-1]])[: ey1 - ey0, : ex1 - ex0]
D = D.copy()
D[ey0:ey1, ex0:ex1] = np.clip(Dn + tile * 0.55, 0, 255).astype(np.uint8)
# behind the west end of the hedge: the day's own distant field/haze, per row (left of the tree trunk)
Y = Y.copy()
far = np.median(Y[:, 950:1050].astype(np.float32), axis=1).astype(np.uint8)
farE = np.median(Y[:, 2935:2975].astype(np.float32), axis=1).astype(np.uint8)
fill = np.zeros(Y.shape[:2], bool)
fill[930:1300, 1150:1300] = True
fill[930:1000, 1300:1500] = True
fill[900:1000, 2650:2930] = True  # the east end of the hedge: a ghost hill and the day's taller hedge top
Ld = cv2.cvtColor(D, cv2.COLOR_BGR2LAB).astype(np.float32)
# full-resolution dusk sky for the crowns and the hedge top (the 2048 mask is too coarse there):
# dark blue / violet, never green
Df = D.astype(np.int32)
La, Aa, Ba = Ld[..., 0], Ld[..., 1], Ld[..., 2]
sky4 = ((((Df[..., 0] > Df[..., 1] + 4) | (Ba < 125)) & (La < 110)) | (Aa > 133)).astype(np.uint8)
sky4 = cv2.morphologyEx(sky4, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)).astype(np.float32)
for (x0, y0, x1, y1), *_ in REG[:3]:
    sky[y0:y1, x0:x1] = sky4[y0:y1, x0:x1]
# left house: its wing roof and chimney are dark slate against the navy dusk sky → blockout geometry,
# or not the sky's blue (sky b < 122) / sunset (a > 140)
geo = up(geof)
hx0, hy0, hx1, hy1 = REG[4][0]
gq = geo.copy()
gq[:960, 845:] = 0  # the blockout tree crown there, not the house
hs = (((Ba < 122) | (Aa > 140)) & (gq < 0.5)).astype(np.uint8)
hs = cv2.morphologyEx(hs, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
# sky only where it joins the open sky above the roofs (a blue attic pane is glass, not sky)
nl, lab = cv2.connectedComponents(hs[hy0:hy1, hx0:hx1])
top = set(np.unique(lab[0])) - {0}
hs[hy0:hy1, hx0:hx1] = np.isin(lab, list(top)).astype(np.uint8)
hs = hs.astype(np.float32)
sky[hy0:hy1, hx0:hx1] = hs[hy0:hy1, hx0:hx1]
skyrow = np.median(Y[:, 3350:3600].astype(np.float32), axis=1).astype(np.uint8)  # open day sky between the right tree and house
hsk = np.zeros(Y.shape[:2], bool)
hsk[hy0:960, hx0:hx1] = hs[hy0:960, hx0:hx1] > 0.5
Y[hsk] = np.broadcast_to(skyrow[:, None, :], Y.shape)[hsk]  # the day's spire etc. behind → clean day sky
# through and around the dusk crowns: clean day sky, not the day pass's own brown crowns
for (x0, y0, x1, y1), *_ in REG[:2]:
    t = np.zeros(Y.shape[:2], bool)
    t[y0:min(y1, 935), x0:x1] = sky[y0:min(y1, 935), x0:x1] > 0.5
    for kx0, ky0, kx1, ky1 in KEEP:
        t[ky0:ky1, kx0:kx1] = False
    Y[t] = np.broadcast_to(skyrow[:, None, :], Y.shape)[t]
# a white flux smudge on the lawn edge east of the path
sm = np.zeros(Y.shape[:2], np.uint8)
sm[1335:1362, 3060:3088] = 255
sm &= ((Y.astype(np.int32).sum(2) > 420) * 255).astype(np.uint8)
Y = cv2.inpaint(Y, cv2.dilate(sm, np.ones((7, 7), np.uint8)), 6, cv2.INPAINT_TELEA)
# the dusk lamp's glow under the right crown is not crown: only green there is
gl = np.s_[835:960, 3240:3340]
sky[gl] = np.maximum(sky[gl], (Aa[gl] >= 127).astype(np.float32))
sky[870:1310, 1150:1225] = 1  # the hedge starts at x 1225; left of it only the dusk horizon
fill &= (sky > 0.5) & (ground < 0.5)
fw = np.broadcast_to(far[:, None, :], Y.shape).copy()
fw[:, 2000:] = farE[:, None, :]
Y[fill] = fw[fill]
lit[:, 1100:3600] = 0  # lit windows only on the houses (the finials and the plaque are bright, not lit)
G = Ld.copy()
wt = np.zeros((H, W), np.float32)
for (x0, y0, x1, y1), Lt, k, bt in REG:
    sl = np.s_[y0:y1, x0:x1]
    m = (1 - sky[sl]) * (1 - ground[sl])
    sel = m > 0.5
    Ls, bs = Ld[sl][..., 0][sel].mean(), Ld[sl][..., 2][sel].mean()
    g = G[sl]
    Lr = Ld[sl][..., 0]
    Lb = cv2.GaussianBlur(Lr, (0, 0), 50)
    g[..., 0] = Lt + (Lr - Lb) * k + (Lb - Ls) * k * 0.45  # large-scale shading flattened: daylight is even
    g[..., 2] = Ld[sl][..., 2] + (bt - bs)
    if bt < 136:  # houses: walls are neutral stone, the dusk's warm lamp wash goes
        g[..., 2] = np.minimum(g[..., 2], bt + 4)
        g[..., 1] = np.minimum(g[..., 1], 132)
        # the dusk's lamp wash on the walls (warm, brighter) → back toward the wall's own level
        w = np.clip((Ld[sl][..., 2] - bs - 3) / 8, 0, 1)
        w = cv2.GaussianBlur(w, (0, 0), 6)
        g[..., 0] = g[..., 0] * (1 - 0.85 * w) + np.minimum(g[..., 0], cv2.GaussianBlur(g[..., 0], (0, 0), 60)) * 0.85 * w
    G[sl] = g
    bw = np.zeros((H, W), np.float32)
    bw[sl] = 1
    bw = cv2.GaussianBlur(bw, (0, 0), 12)
    wt = np.maximum(wt, bw)

# soft knee on L so the brightest leaves do not clip
L = G[..., 0]
knee = 205
L = np.where(L > knee, knee + (L - knee) * 0.35, L)
# lit windows → dark glass
L = L * (1 - lit) + (38 + 0.15 * Ld[..., 0]) * lit
G[..., 0] = np.clip(L, 0, 255)
G[..., 1] = G[..., 1] * (1 - lit) + 128 * lit
G[..., 2] = G[..., 2] * (1 - lit) + 124 * lit
# the warm spill of the window light on the sill and wall → wall colour
spill = cv2.GaussianBlur(cv2.dilate(lit, np.ones((41, 41), np.uint8)), (0, 0), 8) * (1 - lit)
G[..., 2] = G[..., 2] * (1 - spill) + np.minimum(G[..., 2], 133) * spill
G[..., 0] = G[..., 0] * (1 - spill) + np.minimum(G[..., 0], 175) * spill
Gb = cv2.cvtColor(np.clip(G, 0, 255).astype(np.uint8), cv2.COLOR_LAB2BGR)

# object mask: not sky, not ground; shrink 1 px so the dark-blue dusk rim does not ring on the day sky
obj = (1 - sky) * (1 - ground)
obj = cv2.erode(obj, np.ones((5, 5), np.uint8))
obj = cv2.GaussianBlur(obj, (0, 0), 1.2)
a = obj * wt
for x0, y0, x1, y1 in KEEP:
    k = np.zeros((H, W), np.float32)
    k[y0:y1, x0:x1] = 1
    a *= 1 - cv2.GaussianBlur(k, (0, 0), 3)
a = a[..., None]
res = Gb.astype(np.float32) * a + Y.astype(np.float32) * (1 - a)
cv2.imwrite(out, np.clip(res + 0.5, 0, 255).astype(np.uint8))
