#!/usr/bin/env python3
"""Round 8 (artist): finishing of a repainted panorama — no AI.

  finish.py CANVAS.png DONE.npy OUT.png [--dial=yaw:pitch:r ...] [--indoor]

* undone pixels (zenith cap, nadir cap, small holes) are filled by push-pull diffusion from the painted part
  (smooth sky towards the zenith); below the painted ground the lowest painted band is mirrored downwards with
  growing blur, fading to the mean ground colour at the nadir (engine shows down to about -85°);
* sky: vertical colour steps between views are evened out — low-frequency horizontal smoothing of the sky only
  (bright, low-texture pixels above the horizon);
* --dial: the tower clock face becomes a dark weathered disc without hands or numerals (fair-play: clocks never
  readable) — a blurred, darkened ellipse at (yaw, pitch) radius r degrees."""
import math, os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import numpy as np
from PIL import Image
from scipy import ndimage


def pushpull(img, mask):
    """Fill img where mask==0 from the weighted pyramid."""
    lv = [(img * mask[..., None], mask.astype(np.float32))]
    while min(lv[-1][1].shape) > 4:
        c, w = lv[-1]
        h2, w2 = c.shape[0] // 2 * 2, c.shape[1] // 2 * 2
        c = c[:h2, :w2].reshape(h2 // 2, 2, w2 // 2, 2, 3).sum((1, 3))
        w = w[:h2, :w2].reshape(h2 // 2, 2, w2 // 2, 2).sum((1, 3))
        lv.append((c, w))
    c, w = lv[-1]
    col = c / np.maximum(w, 1e-6)[..., None]
    while (w <= 0).any():                                   # coarsest cells with nothing painted: from neighbours
        cs = ndimage.uniform_filter(col * (w > 0)[..., None], (3, 3, 1), mode="nearest")
        ws = ndimage.uniform_filter((w > 0).astype(np.float32), 3, mode="nearest")
        col = np.where((w > 0)[..., None], col, cs / np.maximum(ws, 1e-6)[..., None])
        w = np.where(w > 0, w, (ws > 0).astype(np.float32))
    for c, w in reversed(lv[:-1]):
        up = np.repeat(np.repeat(col, 2, 0), 2, 1)
        up = np.pad(up, ((0, c.shape[0] - up.shape[0]), (0, c.shape[1] - up.shape[1]), (0, 0)), mode="edge")
        up = ndimage.gaussian_filter(up, (1, 1, 0), mode=["nearest", "wrap", "nearest"])
        a = np.clip(w, 0, 1)[..., None]
        col = c / np.maximum(w, 1e-6)[..., None] * a + up * (1 - a)
    return col


def main():
    a = sys.argv[1:]
    canvas = np.asarray(Image.open(a[0]).convert("RGB"), np.float32)
    done = np.load(a[1])
    H, W = done.shape
    dials = [tuple(map(float, s.split("=")[1].split(":"))) for s in a if s.startswith("--dial=")]
    indoor = "--indoor" in a
    done = ndimage.binary_erosion(done, iterations=3)
    R_, G_, B_ = canvas[..., 0], canvas[..., 1], canvas[..., 2]
    folg = ndimage.binary_dilation((R_ > G_ * 1.12) & (R_ > B_ * 1.3), iterations=8)
    rws = np.arange(H)[:, None]
    srcm = done & ~(folg & (rws < H * 0.5))             # zenith fill from sky / ceiling, not from tree crowns
    filled = pushpull(canvas, srcm.astype(np.float32))
    # nadir: mirror the lowest painted band, more blurred the further down
    rows = np.arange(H)
    low = np.where(done[H // 2:].any(0), H // 2 + H // 2 - 1 - np.argmax(done[H // 2:][::-1], 0), H - 1)
    low = ndimage.minimum_filter1d(low, 41, mode="wrap") - 6
    low = ndimage.uniform_filter1d(low.astype(np.float32), 61, mode="wrap")
    mir = np.empty_like(canvas)
    src_r = np.clip(2 * low[None, :] - rows[:, None], 0, H - 1).astype(int)
    mir = canvas[src_r, np.arange(W)[None, :]]
    depth = np.clip((rows[:, None] - low[None, :]) / 200.0, 0, 1)
    blur1 = ndimage.gaussian_filter(mir, (6, 6, 0), mode=["nearest", "wrap", "nearest"])
    blur2 = ndimage.gaussian_filter(mir, (30, 40, 0), mode=["nearest", "wrap", "nearest"])
    d3 = depth[..., None]
    mirf = mir * np.clip(1 - 2 * d3, 0, 1) + blur1 * np.clip(1 - np.abs(2 * d3 - 1), 0, 1) + blur2 * np.clip(2 * d3 - 1, 0, 1)
    nad = canvas[done & (rows[:, None] > H * 0.62)].mean(0) if (done & (rows[:, None] > H * 0.62)).any() else filled.mean((0, 1))
    tn = np.clip((rows[:, None] - low[None, :]) / np.maximum(H - low[None, :], 1), 0, 1)[..., None] ** 1.5
    mirf = mirf * (1 - tn) + nad * tn
    gr = [s for s in a if s.startswith("--ground=")]
    if gr:
        # flat ground under the camera: the painted ground a few metres further along yaw_ref, re-projected
        # onto the ground plane (planks, gravel, floor continue under the feet instead of a blurred mirror)
        yr, S, eh = map(float, gr[0].split("=")[1].split(":"))
        u = (np.arange(W) + 0.5) / W; v = (np.arange(H) + 0.5) / H
        YW, PT = np.meshgrid((u - 0.5) * 2 * math.pi, (0.5 - v) * math.pi)
        dist = eh / np.tan(np.clip(-PT, 1e-3, None))
        gx = np.sin(YW) * dist + S * math.sin(math.radians(yr)); gz = np.cos(YW) * dist + S * math.cos(math.radians(yr))
        y2 = np.arctan2(gx, gz); p2 = -np.arctan2(eh, np.hypot(gx, gz))
        uu = (0.5 + y2 / (2 * math.pi)) * W - 0.5; vv = (0.5 - p2 / math.pi) * H - 0.5
        from seqpaint2 import bilinear
        grd = bilinear(canvas, uu % W, vv)
        grd = ndimage.gaussian_filter(grd, (1.5, 1.5, 0))
        okg = (PT < -math.radians(20)) & (bilinear(done.astype(np.float32)[..., None], uu % W, vv)[..., 0] > 0.99)
        gw = ndimage.gaussian_filter(okg.astype(np.float32), 3)[..., None]
        smooth = ndimage.gaussian_filter(filled, (20, 20, 0), mode=["nearest", "wrap", "nearest"])
        mirf = grd * gw + smooth * (1 - gw)
    below = (rows[:, None] > low[None, :])[..., None]
    fill = np.where(below | ((rows[:, None] > H * 0.6)[..., None] & bool(gr)), mirf, filled)
    # zenith: extra horizontal smoothing near the top (equirect stretch)
    top = rows < H * 0.3
    zs = ndimage.gaussian_filter(fill, (8, 60, 0), mode=["nearest", "wrap", "nearest"])
    tz = np.clip(1 - rows / (H * 0.25), 0, 1)[:, None, None] * top[:, None, None]
    fill = fill * (1 - tz) + zs * tz
    dd = ndimage.distance_transform_edt(~done)
    wf = np.clip(dd / 6.0, 0, 1)
    if gr:                                                   # soft seam into the painted ground (its last rows warp)
        sd = dd - ndimage.distance_transform_edt(done)
        wb = np.clip((sd + 30) / 60.0, 0, 1) * (rows[:, None] > H * 0.6)
        wf = np.maximum(wf, wb)
    wf = wf[..., None]
    out = canvas * (1 - wf) + fill * wf
    if not indoor:
        # sky colour steps: smooth the low-frequency colour of smooth bright upper pixels horizontally
        g = out.mean(-1)
        mu = ndimage.uniform_filter(g, 15); sd = np.sqrt(np.maximum(ndimage.uniform_filter(g * g, 15) - mu * mu, 0))
        sky = (sd < 4) & (g > 120) & (rows[:, None] < H * 0.5)
        sky = ndimage.binary_opening(sky, iterations=4)
        skyw = ndimage.gaussian_filter(sky.astype(np.float32), 6)
        lowf = ndimage.gaussian_filter(out, (10, 10, 0), mode=["nearest", "wrap", "nearest"])
        num = ndimage.gaussian_filter(lowf * skyw[..., None], (4, 120, 0), mode=["nearest", "wrap", "nearest"])
        den = ndimage.gaussian_filter(skyw, (4, 120), mode=["nearest", "wrap"])[..., None]
        target = num / np.maximum(den, 1e-3)
        corr = (target - lowf) * skyw[..., None]
        out = out + corr
    for es in [x for x in a if x.startswith("--erase=")]:
        # a dial that must not exist (only one, on the south face): stone from below the dial on the same face
        yaw, pitch, r, asp = map(float, es.split("=")[1].split(":"))
        u = (0.5 + yaw / 360) * W; v = (0.5 - pitch / 180) * H
        rp = r / 180 * H
        Y, X = np.ogrid[:H, :W]
        dx = ((X - u + W / 2) % W - W / 2) * math.cos(math.radians(pitch)); dy = Y - v
        e = np.sqrt((dx / asp) ** 2 + dy * dy) / rp
        m = np.clip((1.3 - e) / 0.3, 0, 1)[..., None]
        sh = np.roll(out, -int(2.4 * rp), axis=0)
        out = out * (1 - m) + sh * m
    for dl in dials:
        yaw, pitch, r = dl[:3]
        asp = dl[3] if len(dl) > 3 else 1.0
        u = (0.5 + yaw / 360) * W; v = (0.5 - pitch / 180) * H
        Y, X = np.ogrid[:H, :W]
        dx = ((X - u + W / 2) % W - W / 2) * math.cos(math.radians(pitch)); dy = Y - v
        rp = r / 180 * H
        e = np.sqrt((dx / asp) ** 2 + dy * dy) / rp
        m = np.clip((1.25 - e) / 0.35, 0, 1)[..., None]
        bl = ndimage.gaussian_filter(out, (rp * 0.35, rp * 0.35 / max(math.cos(math.radians(pitch)), .2), 0))
        dark = bl * 0.55 + np.array([38, 34, 28]) * 0.45
        out = out * (1 - m) + dark * m
    Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(a[2], quality=92)


if __name__ == "__main__":
    main()
