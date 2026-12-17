#!/usr/bin/env python3
"""QA zone5-paint r1 М-2, М-3 (WORK-0): w0dapple5.py IN OUT
- the oak's shadow on the wing wall came from the blockout's ball crown (a smooth half-disc): its edge is broken
  into leaves and a few sun flecks are let through, so it reads as a tree's shadow;
- the lamp head (a black cube) becomes an iron lantern with grey glass (as day5.py on GARD/MAZE)."""
import sys
from pathlib import Path

import cv2
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from day5 import lantern  # noqa: E402

BOX = (560, 700, 1840, 1380)  # x0, y0, x1, y1 of the half-disc shadow (4096 px)


def main(src, dst):
    A = cv2.imread(src)
    x0, y0, x1, y1 = BOX
    R = A[y0:y1, x0:x1].astype(np.float32)
    L = cv2.GaussianBlur(R.mean(2), (0, 0), 6)
    thr = (np.percentile(L, 20) + np.percentile(L, 80)) / 2
    green = cv2.dilate(((R[..., 1] > R[..., 2] + 3) & (R[..., 1] > R[..., 0] + 10)).astype(np.uint8), np.ones((9, 9), np.uint8))
    S = ((L < thr) & (green == 0)).astype(np.uint8)
    S = cv2.morphologyEx(S, cv2.MORPH_OPEN, np.ones((9, 9), np.uint8))
    n, lab, st, _ = cv2.connectedComponentsWithStats(S)
    S = (lab == 1 + np.argmax(st[1:, 4])).astype(np.uint8)
    S = cv2.morphologyEx(S, cv2.MORPH_CLOSE, np.ones((15, 15), np.uint8))
    lit = cv2.dilate(S, np.ones((41, 41), np.uint8)) - S
    wall = (np.arange(h0 := S.shape[0])[:, None] < 0.8 * h0) * np.ones_like(S)  # stone, not the pale plinth
    gain = np.median(R[(lit > 0) & (wall > 0)], 0) / np.median(R[(cv2.erode(S, np.ones((41, 41), np.uint8)) > 0) & (wall > 0)], 0)
    gain = np.clip(gain, 1.0, 2.2)
    print("shadow px", int(S.sum()), "gain", np.round(gain, 2))
    d = cv2.distanceTransform(S, cv2.DIST_L2, 5) - cv2.distanceTransform(1 - S, cv2.DIST_L2, 5)
    rng = np.random.default_rng(12)
    h, w = S.shape
    def noise(sig, amp):
        return cv2.GaussianBlur(rng.normal(0, 1, (h, w)).astype(np.float32), (0, 0), sig) * amp
    nz = (lambda q: q / q.std() * 30)(noise(45, 1)) + (lambda q: q / q.std() * 12)(noise(10, 1)) + (lambda q: q / q.std() * 5)(noise(3, 1))
    Sd = np.clip((d + 62 + nz) / 3.0 + 0.5, 0, 1)  # grown past the old edge: the old arc stays inside the leaves
    fl = noise(3.5, 1); fl = fl / fl.std()
    fleck = np.clip((fl - 2.6) * 1.5, 0, 1) * np.clip(d / 40, 0, 1)  # sun flecks only well inside
    Sd = np.clip(Sd - fleck * 0.6, 0, 1)
    Sd = cv2.GaussianBlur(Sd, (0, 0), 1.0)
    # the old shadow as a continuous fraction (its penumbra included), from the wall's lit / shaded levels
    Lr = cv2.GaussianBlur(R.mean(2), (0, 0), 3)
    lhi = np.median(Lr[(lit > 0) & (wall > 0)]); llo = np.median(Lr[cv2.erode(S, np.ones((41, 41), np.uint8)) > 0])
    zone = cv2.dilate(S, np.ones((61, 61), np.uint8)) > 0
    sold = np.clip((lhi - Lr) / (lhi - llo), 0, 1) * zone * (green == 0)
    edge = np.ones((h, w), np.float32); edge[:24] = edge[-24:] = 0; edge[:, :24] = edge[:, -24:] = 0
    edge = cv2.GaussianBlur(edge, (0, 0), 8)
    snew = sold * (1 - edge) + Sd * (green == 0) * edge
    core = cv2.erode(S, np.ones((41, 41), np.uint8)) > 0
    ring = (lit > 0) & (wall > 0)
    G = np.clip(np.median(cv2.GaussianBlur(R, (0, 0), 10)[ring], 0) / np.median(cv2.GaussianBlur(R, (0, 0), 10)[core], 0), 1, 4)
    print("G", np.round(G, 2))
    G = G[None, None, :]
    U = R * G ** sold[..., None]  # the wall fully lit
    # the painting's bright rim along the old edge would show once lit: level it to the lit wall around
    band = (np.abs(d) < 34) & (green == 0)
    LU = U.mean(2); ref = cv2.GaussianBlur(np.where(band, np.nan, LU), (0, 0), 1)  # noqa (placeholder)
    lit_med = np.median(LU[ring])
    over = np.clip(LU / cv2.GaussianBlur(np.minimum(LU, lit_med * 1.02), (0, 0), 9), 1, None)
    U = U / np.where(band, over, 1)[..., None]
    # the relit stone is greyer than the sunlit stone around: match its Lab mean (a, b and L) to the lit ring
    lab = cv2.cvtColor(np.clip(U, 0, 255).astype(np.uint8), cv2.COLOR_BGR2LAB).astype(np.float32)
    rel = (sold > 0.6) & (wall > 0)
    shift = lab[ring].mean(0) - lab[rel].mean(0)
    wgt = cv2.GaussianBlur(sold * (wall > 0), (0, 0), 6)[..., None]
    lab = lab + shift[None, None, :] * wgt
    U = cv2.cvtColor(np.clip(lab, 0, 255).astype(np.uint8), cv2.COLOR_LAB2BGR).astype(np.float32)
    print("lab shift", np.round(shift, 1))
    out = U / G ** snew[..., None]
    A[y0:y1, x0:x1] = np.clip(out, 0, 255).astype(np.uint8)
    # lamp head: erase the cube, draw the lantern, post up to it
    m = np.zeros(A.shape[:2], np.uint8); m[728:822, 3904:3974] = 255
    A = cv2.inpaint(A, m, 7, cv2.INPAINT_TELEA)
    A = lantern(A, 3943.5, 733, 56, 84)
    cv2.line(A, (3943, 815), (3943, 836), (44, 44, 46), 22, cv2.LINE_AA)
    cv2.imwrite(dst, A, [cv2.IMWRITE_JPEG_QUALITY, 95])


if __name__ == "__main__":
    main(*sys.argv[1:3])
