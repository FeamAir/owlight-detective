#!/usr/bin/env python3
"""Zone 9 (first artist): a panorama state layer (patch_layers.yaml, VP-NURS-1 / VP-BOUD-1) painted to match the
painted panorama. The frame is the blockout layer's own (cam, rect, px unchanged).
  layer9.py prep  NAME VP PANO BLK_PANO WORK      → WORK/P.png (painted frame), B.png (blockout frame), L.png (layer),
                                                   M.png (what the layer changes), G.png (layer graded to the paint),
                                                   C.png (painted frame with G inside M: the Kontext input)
  layer9.py final NAME VP WORK SRC OUT [FLAT=WORK/flat.png]
                                                 → RGBA layer: SRC inside M (feathered), FLAT pixels (puzzle parts) from G,
                                                   alpha = M; outside M the layer is empty (the panorama shows through).
M: the layer's pixels that differ from the blockout panorama in the same frame (the render of the unchanged room is
dropped), holes filled (an opened lid the colour of the wall stays whole; empty pixels inside take the blockout room's
colour, which is what the blockout layer shows there).
G: the layer's colours times the painting's light over the blockout's (low frequencies, taken outside M and spread
in), with a fine grain — puzzle parts stay exactly their blockout shape and flat colour, only lit like the room."""
import math, sys
from pathlib import Path
import numpy as np, cv2, yaml
from PIL import Image
from scipy import ndimage as nd
HERE = Path(__file__).resolve()
G0 = HERE.parents[3]


def frame(name, vp, pano):
    L = yaml.safe_load(open(G0 / "data/world/patch_layers.yaml"))["patches"]
    e = [x for x in L[name]["shown_in"] if x.get("vp") == vp][0]
    w, h = e["px"]; c = e["cam"]
    eq = cv2.imread(str(pano)); H, W = eq.shape[:2]
    yaw, pitch = math.radians(c["yaw"]), math.radians(c["pitch"])
    f = np.array([math.sin(yaw) * math.cos(pitch), math.sin(pitch), -math.cos(yaw) * math.cos(pitch)])
    r = np.cross(f, [0, 1., 0]); r /= np.linalg.norm(r); up = np.cross(r, f)
    u0, v0, u1, v1 = c["rect"]
    U, V = np.meshgrid((np.arange(w) + 0.5) / w, (np.arange(h) + 0.5) / h)
    X = (2 * (u0 + U * (u1 - u0)) - 1) * c["tx"]; Y = (1 - 2 * (v0 + V * (v1 - v0))) * c["ty"]
    d = f[None, None] + X[..., None] * r + Y[..., None] * up
    yy = np.degrees(np.arctan2(d[..., 0], -d[..., 2])); pp = np.degrees(np.arctan2(d[..., 1], np.hypot(d[..., 0], d[..., 2])))
    mx = (((0.5 + yy / 360) % 1) * W - 0.5).astype(np.float32); my = ((0.5 - pp / 180) * H - 0.5).astype(np.float32)
    return cv2.cvtColor(cv2.remap(eq, mx, my, cv2.INTER_CUBIC, borderMode=cv2.BORDER_WRAP), cv2.COLOR_BGR2RGB).astype(np.float32)


def save(a, p):
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(p)


mode = sys.argv[1]
if mode == "prep":
    name, vp, pano, blk, work = sys.argv[2:7]
    wk = Path(work); wk.mkdir(parents=True, exist_ok=True)
    P = frame(name, vp, pano); B = frame(name, vp, blk)
    La = np.asarray(Image.open(G0 / f"assets/patches/{name}_at_{vp}.png").convert("RGBA"), np.float32)
    a = La[..., 3] > 8
    # where the blockout layer is empty, its render equals the blockout room (B): inside a changed thing those are
    #   flat faces of the same colour, which the painted room would show through as the closed state
    L = np.where(a[..., None], La[..., :3], B)
    d = np.abs(cv2.GaussianBlur(L, (0, 0), 1.2) - cv2.GaussianBlur(B, (0, 0), 1.2)).max(-1)
    m = a & (d > 14)
    m = nd.binary_opening(m, iterations=1)
    m = nd.binary_closing(m, iterations=4)
    m = nd.binary_fill_holes(m)
    lab, k = nd.label(m); sz = nd.sum(m, lab, range(1, k + 1))
    m = np.isin(lab, 1 + np.nonzero(sz > 0.002 * m.size)[0])
    # light: painting over blockout, low frequencies, from outside the change, spread in
    s = max(P.shape[:2]) / 14
    w = (~nd.binary_dilation(m, iterations=3)).astype(np.float32)
    num = np.stack([cv2.GaussianBlur(P[..., c] * w, (0, 0), s) for c in range(3)], -1)
    den = np.stack([cv2.GaussianBlur(B[..., c] * w, (0, 0), s) for c in range(3)], -1)
    gain = np.clip(num / np.maximum(den, 1.0), 0.4, 2.5)
    for _ in range(3):        # where there is no outside at all, spread from farther
        far = cv2.GaussianBlur(w, (0, 0), s) < 0.05
        if not far.any():
            break
        s *= 2
        num2 = np.stack([cv2.GaussianBlur(P[..., c] * w, (0, 0), s) for c in range(3)], -1)
        den2 = np.stack([cv2.GaussianBlur(B[..., c] * w, (0, 0), s) for c in range(3)], -1)
        gain[far] = np.clip(num2 / np.maximum(den2, 1.0), 0.4, 2.5)[far]
    gr = cv2.GaussianBlur(np.random.default_rng(9).normal(0, 1, m.shape).astype(np.float32), (0, 0), 0.7); gr /= gr.std()
    Gx = L * gain * (1 + 0.015 * gr)[..., None]
    mf = cv2.GaussianBlur(m.astype(np.float32), (0, 0), 0.8)[..., None]
    C = P * (1 - mf) + Gx * mf
    save(P, wk / "P.png"); save(B, wk / "B.png"); save(L, wk / "L.png"); save(Gx, wk / "G.png"); save(C, wk / "C.png")
    Image.fromarray((m * 255).astype(np.uint8)).save(wk / "M.png")
    print(name, vp, "frame", P.shape[1], "x", P.shape[0], "change", int(m.sum()), "of alpha", int(a.sum()))
else:
    name, vp, work, src, out = sys.argv[2:7]
    wk = Path(work)
    m = np.asarray(Image.open(wk / "M.png")) > 127
    Gx = np.asarray(Image.open(wk / "G.png").convert("RGB"), np.float32)
    S = np.asarray(Image.open(src).convert("RGB").resize((m.shape[1], m.shape[0]), Image.LANCZOS), np.float32)
    fp = Path(sys.argv[7]) if len(sys.argv) > 7 else wk / "flat.png"
    if fp.exists():
        fl = np.asarray(Image.open(fp).convert("L")) > 127
        fw = cv2.GaussianBlur(fl.astype(np.float32), (0, 0), 0.7)[..., None]
        S = S * (1 - fw) + Gx * fw
    al = cv2.GaussianBlur(cv2.erode(m.astype(np.float32), np.ones((3, 3), np.uint8)), (0, 0), 1.0)
    Image.fromarray(np.dstack([np.clip(S, 0, 255), al * 255]).astype(np.uint8), "RGBA").save(out, optimize=True)
    print(out, "alpha px", int((al > 0.5).sum()))
