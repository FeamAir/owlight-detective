#!/usr/bin/env python3
"""Brief 66 finishing at 2048 (before ×2): day5.py VP OUT_DIR → OUT_DIR/fin2k.png from OUT_DIR/comp.png
- highlights rolled off (the relit sun patches clipped to white);
- lamps unlit: dusk glare or the black box erased, an iron lantern with grey glass drawn (М-2);
- GARD: the house walls in the morning shade lifted to the grey plaster of the dusk painting."""
import sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(ROOT / "game" / "tools"))
W, H = 2048, 1024
# lamp: centre x, top y, width, height, erase box (x0, y0, x1, y1), erase rule ("glare" bright / "box" dark)
LAMPS = {
    "VP-MAZE-C-DAY": [(184, 432, 14, 20, (0, 0, 0, 0), "none", 21),     # glare already inpainted (g1/g2)
                      (1869, 432, 14, 20, (0, 0, 0, 0), "none", 22)],
    "VP-GARD-1-DAY": [(862, 377, 30, 44, (832, 366, 894, 428), "box", 22),
                      (1645.5, 446, 16, 21, (1630, 440, 1663, 472), "box", 14)],
}


def lantern(img, cx, top, w, h):
    S = 8
    pad = 6
    x0, y0 = int(cx - w / 2 - pad), int(top - pad)
    bw, bh = int(w + 2 * pad), int(h + 2 * pad)
    big = Image.new("RGBA", (bw * S, bh * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(big)
    X = lambda v: (v - x0) * S
    Y = lambda v: (v - y0) * S
    iron = (38, 38, 40, 255)
    cap_h, col_h = h * 0.2, h * 0.12
    # finial + cap
    d.ellipse([X(cx - w * 0.08), Y(top - h * 0.04), X(cx + w * 0.08), Y(top + h * 0.08)], fill=iron)
    d.polygon([(X(cx - w * 0.22), Y(top + h * 0.05)), (X(cx + w * 0.22), Y(top + h * 0.05)),
               (X(cx + w * 0.6), Y(top + cap_h)), (X(cx - w * 0.6), Y(top + cap_h))], fill=iron)
    # body: tapered glass box with iron frame
    bt, bb = top + cap_h, top + h - col_h
    tw, bw2 = w * 0.5, w * 0.38
    d.polygon([(X(cx - tw), Y(bt)), (X(cx + tw), Y(bt)), (X(cx + bw2), Y(bb)), (X(cx - bw2), Y(bb))], fill=iron)
    fr = max(w * 0.07, 0.8)
    for side in (-1, 1):  # two visible panes
        o0, o1 = (0.0, 1.0) if side == 1 else (-1.0, 0.0)
        pts = []
        for (t, yy) in ((tw, bt + fr), (bw2, bb - fr)):
            a = cx + (o0 * t) + (fr * 0.6 if side == 1 else fr)
            b = cx + (o1 * t) - (fr if side == 1 else fr * 0.6)
            pts.append((a, yy, b))
        (a0, ya, b0), (a1, yb, b1) = pts
        glass_top = (168, 176, 182, 255) if side == -1 else (140, 148, 156, 255)
        d.polygon([(X(a0), Y(ya)), (X(b0), Y(ya)), (X(b1), Y(yb)), (X(a1), Y(yb))], fill=glass_top)
        d.line([(X(a0 + (b0 - a0) * 0.3), Y(ya + 1)), (X(a1 + (b1 - a1) * 0.25), Y(yb - 1))],
               fill=(205, 210, 214, 255), width=max(1, int(S * w * 0.05)))
    # collar
    d.polygon([(X(cx - bw2), Y(bb)), (X(cx + bw2), Y(bb)), (X(cx + w * 0.16), Y(top + h)), (X(cx - w * 0.16), Y(top + h))],
              fill=iron)
    small = big.resize((bw, bh), Image.LANCZOS)
    base = Image.fromarray(cv2.cvtColor(img, cv2.COLOR_BGR2RGB))
    base.alpha_composite(small, (x0, y0)) if base.mode == "RGBA" else base.paste(small, (x0, y0), small)
    return cv2.cvtColor(np.asarray(base), cv2.COLOR_RGB2BGR)


def main(vp, od):
    import pano_geom as pg
    od = Path(od)
    src = od / "comp_g.png"
    img = cv2.imread(str(src if src.exists() else od / "comp.png"))
    sky = cv2.imread(str(od / "sky.png"), 0) > 0
    f = img.astype(np.float32)
    if vp == "VP-GARD-1-DAY":
        g = pg.load(vp, W, scene="house", pass_dir=Path(sys.argv[3] if len(sys.argv) > 3 else "/tmp/qa_pass_house_yctkgk7o"))
        sel = [i for i, m in enumerate(g.meshes) if m and "Room_shell" in str(m.get("path"))]
        hm = cv2.GaussianBlur((np.isin(g.mesh, sel) & ~sky).astype(np.float32), (0, 0), 2)[..., None]
        lift = cv2.GaussianBlur(f, (0, 0), 25)
        Lh = lift.mean(2, keepdims=True) + 1
        gain = np.clip(118.0 / Lh, 1.0, 1.7)
        warmgrey = np.array([0.97, 1.0, 1.04], np.float32)
        f = f * (1 - hm) + (f * gain * warmgrey) * hm
    # highlight roll-off (non-sky)
    L = f.mean(2, keepdims=True) + 1e-3
    knee = 172.0
    Ln = np.where(L > knee, knee + (L - knee) * 0.45, L)
    bluish = f[..., 0] > f[..., 2] + 15  # sky-like pixels outside the sky mask keep their level
    f = np.where((sky | bluish)[..., None], f, f * (Ln / L))
    img = np.clip(f, 0, 255).astype(np.uint8)
    for cx, top, w, h, (x0, y0, x1, y1), rule, post in LAMPS[vp]:
        reg = img[y0:y1, x0:x1].astype(np.float32).mean(2)
        m = np.zeros(img.shape[:2], np.uint8)
        if rule == "glare":
            m[y0:y1, x0:x1] = (reg > 150).astype(np.uint8)
        else:
            m[y0:y1, x0:x1] = 1  # the whole box: no ghost of the old head
        if rule != "none":
            m = cv2.dilate(m, np.ones((9, 9), np.uint8))
            img = cv2.inpaint(img, m, 6, cv2.INPAINT_TELEA)
        if post:  # iron post from the collar down (the painted one is faint where the glare was)
            ov = img.copy()
            cv2.line(ov, (int(cx), int(top + h)), (int(cx), int(top + h + post)), (44, 44, 46), max(2, int(round(w / 3.6))), cv2.LINE_AA)
            img = cv2.addWeighted(ov, 0.85, img, 0.15, 0)
        img = lantern(img, cx, top, w, h)
    cv2.imwrite(str(od / "fin2k.png"), img)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
