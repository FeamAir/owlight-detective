#!/usr/bin/env python3
"""bookwarp.py KITDIR NAME LAYFIX_OUT.png OUT.png — bookcase_open on the study viewpoints: the bookcase turns a little
on its hinge (П32). Grading the blockout's new bookcase threw away the painted books, so the painted bookcase itself
is moved: a homography from the old to the new pose, fitted (ECC) between the blockout's two states on the patch
meshes, carries the painted pixels to the new pose; what the turn uncovers (the dark opening) keeps the graded
blockout from layfix.py (LAYFIX_OUT)."""
import sys
import numpy as np, cv2
from PIL import Image
kit, name, lf, out = sys.argv[1:5]; d = f"{kit}/{name}"
rd = lambda f: np.asarray(Image.open(f"{d}/{f}").convert("RGB"), np.float32)
P, A, B = rd("painted.png"), rd("base.png"), rd("patch.png")
M = (np.asarray(Image.open(f"{d}/mask_meshes.png").convert("L")) > 128).astype(np.uint8)
L = np.asarray(Image.open(lf).convert("RGBA"), np.float32)
ga = cv2.GaussianBlur(cv2.cvtColor(A.astype(np.uint8), cv2.COLOR_RGB2GRAY).astype(np.float32), (0, 0), 1.5)
gb = cv2.GaussianBlur(cv2.cvtColor(B.astype(np.uint8), cv2.COLOR_RGB2GRAY).astype(np.float32), (0, 0), 1.5)
# the carcass corners (outer box: top-left, top-right, bottom-right, bottom-left), read off the blockout's two states
QUAD = {"bookcase_open_at_VP-STUDY-1": ([(110, 120), (478, 200), (470, 460), (150, 590)],
                                       [(135, 110), (700, 155), (655, 525), (175, 592)]),
        "bookcase_open_at_VP-STUDY-2": ([(140, 110), (735, 195), (710, 640), (160, 750)],
                                       [(185, 135), (985, 130), (948, 725), (205, 755)])}
qa, qb = (np.float32(q) for q in QUAD[name])
Hm = cv2.getPerspectiveTransform(qb, qa)
inner = cv2.erode(M, np.ones((9, 9), np.uint8))
# Hm maps B coords -> A coords (ECC warps input A onto template B with WARP_INVERSE_MAP)
H, W = M.shape
Pw = cv2.warpPerspective(P, Hm.astype(np.float64), (W, H), flags=cv2.INTER_LINEAR | cv2.WARP_INVERSE_MAP, borderMode=cv2.BORDER_REPLICATE)
Aw = cv2.warpPerspective(ga, Hm.astype(np.float64), (W, H), flags=cv2.INTER_LINEAR | cv2.WARP_INVERSE_MAP)
err = np.abs(Aw - gb)[inner > 0].mean()
# the turned bookcase is a little darker (it faces away from the lamp by the blockout's own ratio)
r = cv2.GaussianBlur(np.log((gb + 8) / (Aw + 8)), (0, 0), 6)
Pw = Pw * np.exp(np.clip(r, -1, 1))[..., None]
mw = cv2.GaussianBlur(cv2.erode(M, np.ones((3, 3), np.uint8)).astype(np.float32), (0, 0), 1.0)[..., None]
rgb = L[..., :3] * (1 - mw) + Pw * mw
Image.fromarray(np.dstack([np.clip(rgb, 0, 255), L[..., 3]]).astype(np.uint8), "RGBA").save(out)
print(name, "ECC fit error", round(float(err), 2), "H", np.round(Hm, 3).tolist())
