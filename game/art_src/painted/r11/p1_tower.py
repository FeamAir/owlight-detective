#!/usr/bin/env python3
"""Round 11 (artist): PATH-1 — raise the painted clock tower to the blockout height (clock ~37°, roof apex ~46°).
Works in one perspective view (yaw -173, pitch 25, fov 60, 600x700, native pano resolution): the roof+spire+clock
block is moved up by DY px, the gap is filled with shaft rows copied from lower down, the sky around is refitted
as a smooth gradient (also removes old sky patch lines there). Writes the pano and a sky mask (view) for fx. No AI.
  p1_tower.py PANO_IN PANO_OUT DEBUG_DIR"""
import sys
from pathlib import Path

import numpy as np
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "r10"))
from vlib import back, load, save, view  # noqa: E402

YAW, PITCH, FOV, PW, PX = -173, 25, 60, 600, 700
X0, X1 = 238, 378          # tower column incl. eaves
EAVE, BLOCK_BOT, DY, SRC = 360, 445, 170, 170
BASE = 650                 # shaft disappears behind the wing roof


def skymask(v):
    r, g, b = v[..., 0], v[..., 1], v[..., 2]
    lum = v.mean(-1)
    return (b > r + 4) & (lum > 165) & (b - g < 40)


def main():
    A = load(sys.argv[1]); dbg = Path(sys.argv[3]); dbg.mkdir(parents=True, exist_ok=True)
    v = view(A, YAW, PITCH, FOV, PW, PX)
    sky = skymask(v)
    sky = ndimage.binary_opening(sky, iterations=1)
    obj = ~sky
    # --- smooth sky: quadratic fit on sky pixels of the upper view
    yy, xx = np.mgrid[0:PX, 0:PW].astype(np.float32)
    up = sky & (yy < 620)
    X = np.stack([np.ones_like(xx), xx / PW, yy / PX, (xx / PW) ** 2, (yy / PX) ** 2, xx * yy / PW / PX], -1)
    fit = np.zeros_like(v)
    for c in range(3):
        coef, *_ = np.linalg.lstsq(X[up], v[..., c][up], rcond=None)
        fit[..., c] = X @ coef
    rng = np.random.default_rng(11)
    fit += ndimage.gaussian_filter(rng.normal(0, 1.2, fit.shape[:2]), 1.0)[..., None]
    # --- top block (roof, spire, clock) of the tower
    blk = np.zeros((PX, PW), bool)
    blk[150:BLOCK_BOT, X0:X1] = obj[150:BLOCK_BOT, X0:X1]
    blk = ndimage.binary_dilation(blk, iterations=1)
    blk[BLOCK_BOT:] = False
    # shaft column edges per row from the lower shaft (BLOCK_BOT..BASE)
    shaft = obj[BLOCK_BOT:BASE, X0:X1]
    cols = np.nonzero(shaft.mean(0) > 0.9)[0] + X0
    sx0, sx1 = cols.min(), cols.max() + 1
    print("shaft columns", sx0, sx1)
    new = v.copy()
    # clear the old block + surroundings to sky in the tower area
    area = np.zeros((PX, PW), bool); area[:BLOCK_BOT + 5, X0 - 30:X1 + 30] = True
    # whole upper sky of the view is refitted (old patch lines go); fades out towards the view borders
    clear = (area & blk) | (sky & (yy < 600))
    new[clear] = fit[clear]
    # shaft extension rows (BLOCK_BOT-DY .. BLOCK_BOT) copied from SRC rows lower
    top_new = BLOCK_BOT - DY
    # the shaft narrows upwards (perspective): measure its edges per row, resample copied rows to the width at
    # BLOCK_BOT so the extension joins both the moved block and the original shaft without a step
    def edges(y):
        row = obj[y, X0 - 10:X1 + 10]
        c = np.nonzero(row)[0] + X0 - 10
        return float(c.min()), float(c.max() + 1)
    ys_fit = np.arange(BLOCK_BOT + 5, 595)
    E = np.array([edges(y) for y in ys_fit])
    kl = np.polyfit(ys_fit, E[:, 0], 1); kr = np.polyfit(ys_fit, E[:, 1], 1)
    Lt, Rt = np.polyval(kl, BLOCK_BOT), np.polyval(kr, BLOCK_BOT)
    print("shaft edges at block bottom %.1f %.1f, at base %.1f %.1f" % (Lt, Rt, np.polyval(kl, BASE), np.polyval(kr, BASE)))
    xs = np.arange(PW, dtype=np.float32)
    for y in range(top_new, BLOCK_BOT + 8):
        ys = y + SRC
        if ys > 598:                # stay above the wing roof (it touches the shaft lower down): mirror back
            ys = 2 * 598 - ys
        Ls, Rs = np.polyval(kl, ys), np.polyval(kr, ys)
        if y >= BLOCK_BOT:
            Ld, Rd = np.polyval(kl, y), np.polyval(kr, y)
        else:
            Ld, Rd = Lt, Rt
        xi = np.arange(int(np.floor(Ld)), int(np.ceil(Rd)))
        src = Ls + (xi - Ld) * (Rs - Ls) / (Rd - Ld)
        rowv = np.stack([np.interp(src, xs, v[ys, :, c]) for c in range(3)], -1)
        if y >= BLOCK_BOT:          # short feather into the original shaft
            a = (y - BLOCK_BOT + 1) / 9.0
            new[y, xi] = new[y, xi] * a + rowv * (1 - a)
        else:
            new[y, xi] = rowv
    # trim leftovers of the old block outside the (fitted) shaft edges near the joint
    for y in range(top_new, 470):
        Ld, Rd = (Lt, Rt) if y < BLOCK_BOT else (np.polyval(kl, y), np.polyval(kr, y))
        for a0, a1 in ((X0 - 8, int(np.floor(Ld)) - 1), (int(np.ceil(Rd)) + 1, X1 + 8)):
            if a1 > a0:
                new[y, a0:a1] = fit[y, a0:a1]
    # small brightness match of copied shaft to the shaft right below the old clock
    # move the block up
    by, bx = np.nonzero(blk)
    new[by - DY, bx] = v[by, bx]
    moved = np.zeros_like(blk); moved[by - DY, bx] = True
    # tower mask now: moved block + shaft column from top_new..BASE
    tower = moved.copy(); tower[top_new:BLOCK_BOT, int(Lt):int(np.ceil(Rt))] = True; tower[BLOCK_BOT:BASE] |= obj[BLOCK_BOT:BASE] & (xx[BLOCK_BOT:BASE] >= sx0 - 3) & (xx[BLOCK_BOT:BASE] < sx1 + 3)
    # write-back mask: everything we touched
    m = (clear | tower) & (np.arange(PX)[:, None] < BASE)
    m = ndimage.binary_dilation(m, iterations=2).astype(np.float32)
    edge = np.clip(np.minimum.reduce([xx, yy, PW - 1 - xx, PX - 1 - yy]) / 70.0, 0, 1)
    m = np.maximum(m * edge, tower.astype(np.float32))
    save(np.concatenate([v, new], 1), dbg / "p1_tower_cmp.jpg")
    B = back(A, new, m, YAW, PITCH, FOV, PW, PX, feather=1.5)
    save(B, sys.argv[2])
    # sky mask after edit (view) for the fx G channel
    skyn = (clear & ~tower) | (sky & ~tower)
    np.save(dbg / "p1_tower_sky.npy", np.stack([skyn, m > 0]))
    print("done")


if __name__ == "__main__":
    main()
