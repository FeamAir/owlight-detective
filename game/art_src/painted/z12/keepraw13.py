#!/usr/bin/env python3
"""keepraw13.py RAW GEO CLEAN — zone 13: after prep11's course clean-up, put the raw blockout back on the brass
(telescope, crown, globe): prep11 reads their stepped rings as brick courses and breaks them into "petals"."""
import sys, numpy as np, cv2
raw, geo, cln = sys.argv[1:4]
g = np.load(geo); R = cv2.imread(raw); C = cv2.imread(cln)
m = np.zeros(g["mesh"].shape, bool)
for k in ("o_z13_telescope", "o_z13_crown", "o_z13_globe"):
    if k in g.files:
        m |= g[k]
m = cv2.resize(cv2.dilate(m.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(np.float32), (R.shape[1], R.shape[0]))
m = cv2.GaussianBlur(m, (0, 0), 1.5)[..., None]
cv2.imwrite(cln, (C * (1 - m) + R * m).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 97])
