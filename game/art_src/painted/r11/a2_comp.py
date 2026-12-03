#!/usr/bin/env python3
"""Round 11 (artist): ALLEY-2 — put the round-11 views painted against the blockout (west wing, barrel, front,
fountain with owl and four bowls, tower foot, east building) into the one-shot panorama, which gives the sky,
lawn, avenue, lake and ground without any seams. Only non-sky pixels of the views are used; their colour is pulled
to the one-shot along the border (smooth log-gain field) and the two are joined by multi-band blending.
  a2_comp.py BASE.png CAN.png BLK_PREFIX OUT.png [erode=25]"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from seqpaint3 import gain_field, multiband  # noqa: E402

W, H = 4096, 2048
P = 256        # the panorama wraps around: pad left/right with the other side for every filter


def wpad(a):
    return np.pad(a, ((0, 0), (P, P)) + ((0, 0),) * (a.ndim - 2), mode="wrap")


def crop(a):
    return a[:, P:-P]


def erode(a, n):
    return crop(ndimage.binary_erosion(wpad(a), iterations=n, border_value=1))


def dilate(a, n):
    return crop(ndimage.binary_dilation(wpad(a), iterations=n))


def main():
    bp, cp, blk, outp = sys.argv[1:5]
    er = int(sys.argv[5]) if len(sys.argv) > 5 else 25
    B = np.asarray(Image.open(bp).convert("RGB").resize((W, H), Image.LANCZOS), np.float32)
    A = np.asarray(Image.open(cp).convert("RGB"), np.float32)
    d = np.load(cp + ".done.npy") | erode(A.sum(-1) > 20, 8)   # painted at all
    dep = np.asarray(Image.open(blk + "_depth.png").convert("L").resize((W, H), Image.NEAREST))
    sky = dilate(dep < 1, 2)
    cr = np.asarray(Image.open(blk + "_crowns.png").convert("L").resize((W, H), Image.NEAREST)) > 127
    M = erode(d, er) & ~sky & ~dilate(cr, 20)            # trees and bushes from the one-shot (no half-bush ghosts)
    M = dilate(erode(M, 2), 2)
    nrm = np.asarray(Image.open(blk + "_normal.png").convert("RGB").resize((W, H), Image.NEAREST), np.float32) / 127.5 - 1
    ground = nrm[..., 1] > 0.8
    # ground of the views only right at the foot of objects (contact shadows); elsewhere the one-shot ground
    # (one gravel everywhere — the views' gravel was lighter and speckled and showed as a patch)
    yy, xx = np.mgrid[0:H, 0:W]
    yaw = (xx + 0.5) / W * 360 - 180; pitch = 90 - (yy + 0.5) / H * 180
    box = (yaw > 135) & (yaw < 192) & (pitch > -32) & (pitch < 8)
    idm = np.asarray(Image.open(blk + "_id.png").convert("RGB").resize((W, H), Image.NEAREST), np.int32)
    idk = idm[..., 0] * 65536 + idm[..., 1] * 256 + idm[..., 2]
    vals, cnt = np.unique(idk[box & ground], return_counts=True)
    gid = vals[np.argmax(cnt)]
    bb = np.asarray(Image.open(blk + "_beauty.png").convert("RGB").resize((W, H), Image.LANCZOS), np.float32)
    gcol = np.median(bb[box & ground & (idk == gid)], 0)
    diff = np.abs(bb - gcol).sum(-1)
    fz = box & (diff > 45) & ~(dep < 1)
    fz = ndimage.binary_fill_holes(dilate(erode(fz, 2), 4))
    lab, n = ndimage.label(fz)
    if n > 1:                                   # only the basin (the rut line nearby is not part of it)
        fz = lab == (np.argmax(np.bincount(lab.ravel())[1:]) + 1)
    fount = dilate(fz, 3)                                                # basin rim top and water are «ground» too
    obj = M & (~ground | fount)
    M = M & (~ground | fount | dilate(obj, 10))
    # colour: low-res gain field from a band inside the border — ground only (walls differ in material on purpose:
    # matching them to the one-shot's grey block tinted the honey stone pink)
    q = 4
    Ms = M[::q, ::q]
    band = (Ms & ~ndimage.binary_erosion(Ms, iterations=15) & ground[::q, ::q]).astype(np.float32)
    As = A[::q, ::q]; Bs = B[::q, ::q]
    pq = P // q
    wp = lambda a: np.pad(a, ((0, 0), (pq, pq)) + ((0, 0),) * (a.ndim - 2), mode="wrap")
    g = gain_field(wp(As), wp(Bs), wp(band), s=25.0)[:, pq:-pq]
    g = np.repeat(np.repeat(g, q, 0), q, 1)[:H, :W]
    g = ndimage.gaussian_filter(g, (6, 6, 0))
    A2 = np.clip((A + 8) * np.exp(g) - 8, 0, 255)
    # ground joins over a long soft ramp (gravel/grass texture), everything else at the silhouette
    mf = M.astype(np.float32)
    soft = crop(ndimage.gaussian_filter(wpad(mf), 30))
    soft = np.clip((soft - 0.5) * 2 + 0.5, 0, 1) * mf
    gz = crop(ndimage.gaussian_filter(wpad(ground.astype(np.float32)), 8))
    mf = mf * (1 - gz) + soft * gz
    out, _ = multiband(wpad(B), wpad(A2), wpad(mf), n=6)
    out = crop(out)
    Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(outp)
    np.save(outp + ".mask.npy", M)
    print("mask frac", round(float(M.mean()), 3))


if __name__ == "__main__":
    main()
