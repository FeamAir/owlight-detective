#!/usr/bin/env python3
"""Round 6: the pier coat layer settled into the scene by one Kontext pass on the composite (pano + layer) close view,
then taken back into the layer with the layer's own alpha (shape and place unchanged; only light, colour, shadow).
python3 coat_harmonize.py PANO.jpg YAW PITCH WIDTH_DEG HEIGHT_DEG [--apply]   (fal request logged by fal_log.py)"""
import base64, io, json, math, subprocess, sys
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage
HERE = Path(__file__).resolve().parent
GAME = HERE.parents[2]
pano_im = Image.open(sys.argv[1]).convert("RGB")
yaw, pitch, wd, hd = map(float, sys.argv[2:6])
LAY = GAME / "assets" / "layers" / "MARK-PIER-COAT_at_pier_at_VP-PIER-1.png"
SRC = GAME / "art_src" / "painted" / "layers" / "MARK-PIER-COAT_at_pier_at_VP-PIER-1.png"
lay = Image.open(SRC).convert("RGBA")
CW, CH = lay.size
W, H = pano_im.size
ppd = W / 360
pw, ph = int(round(wd * ppd)), int(round(hd * ppd))
comp = pano_im.copy()
s = lay.resize((pw, ph), Image.LANCZOS)
cx, cy = (0.5 + yaw / 360) * W, (0.5 - pitch / 180) * H
comp.paste(s, (int(cx - pw / 2), int(cy - ph / 2)), s)
a = np.asarray(comp, np.float32)
VF, PX = 24.0, 1024                      # close square view on the coat
cyw, cp = math.radians(yaw), math.radians(pitch)
f = np.array([math.sin(cyw) * math.cos(cp), math.sin(cp), -math.cos(cyw) * math.cos(cp)])
r = np.array([math.cos(cyw), 0, math.sin(cyw)]); u = np.cross(r, f)
th = math.tan(math.radians(VF) / 2)
xs = (np.arange(PX) + 0.5) / PX * 2 - 1; ys = 1 - (np.arange(PX) + 0.5) / PX * 2
X, Y = np.meshgrid(xs, ys)
d = f + r * (X * th)[..., None] + u * (Y * th)[..., None]
d /= np.linalg.norm(d, axis=-1, keepdims=True)
yy = np.arctan2(d[..., 0], -d[..., 2]); pp = np.arcsin(np.clip(d[..., 1], -1, 1))
px = ((0.5 + yy / (2 * math.pi)) * W - 0.5) % W; py = np.clip((0.5 - pp / math.pi) * H - 0.5, 0, H - 1.001)
view = np.stack([ndimage.map_coordinates(a[..., c], [py, px], order=1) for c in range(3)], -1)
out = HERE / "k" / "coat_harm"
out.mkdir(parents=True, exist_ok=True)
Image.fromarray(np.clip(view, 0, 255).astype(np.uint8)).save(out / "in.png")
if not (out / "k" / "00.png").exists():
    b = io.BytesIO(); Image.open(out / "in.png").save(b, "PNG")
    payload = {"image_url": "data:image/png;base64," + base64.b64encode(b.getvalue()).decode(),
               "prompt": ("Make the beige coat and the brown hat lying on the wooden pier look naturally part of this photo: "
                          "lit by the same warm, low evening sunlight as the boards, the same soft diagonal shadows of the "
                          "railings crossing over the cloth, a soft dark contact shadow where the cloth touches the boards. "
                          "The cloth stays dry. Do not change the shape, size, position or folds of the coat and hat, and "
                          "change nothing else in the picture."),
               "guidance_scale": 3.5, "num_images": 1, "output_format": "png", "seed": 17}
    rr = subprocess.run([sys.executable, str(HERE / "fal_log.py"), "fal-ai/flux-pro/kontext",
                         "VP-PIER-1: пальто — свет, тени перил и тень касания под сцену (вид yaw 0, pitch −21, fov 24), раунд 6",
                         "0.04", str(out / "k")], input=json.dumps(payload), text=True, capture_output=True)
    print(rr.stdout.strip(), rr.stderr.strip()[-300:])
res = np.asarray(Image.open(out / "k" / "00.png").convert("RGB").resize((PX, PX), Image.LANCZOS), np.float32)
# Kontext tones the whole picture down a little: put the view's own slow light back (boards only, away from the coat)
cm = np.zeros((PX, PX), np.float32)
Lr = np.asarray(lay, np.float32)
# coat footprint in the view = where the composite differs from the bare pano view
bare = np.stack([ndimage.map_coordinates(np.asarray(pano_im, np.float32)[..., c], [py, px], order=1) for c in range(3)], -1)
cm = ndimage.binary_dilation(np.abs(view - bare).max(-1) > 6, iterations=12)
wb = (~cm).astype(np.float32)
sg = 40
num_v = np.stack([ndimage.gaussian_filter(view[..., c] * wb, sg) for c in range(3)], -1)
num_r = np.stack([ndimage.gaussian_filter(res[..., c] * wb, sg) for c in range(3)], -1)
ratio = (num_v + 1) / (num_r + 1)
res = np.clip(res * ratio, 0, 255)
# layer pixel -> view pixel (equirect box of the layer, as it is pasted above)
lu, lv = np.meshgrid((np.arange(CW) + 0.5) / CW, (np.arange(CH) + 0.5) / CH)
ly = np.radians(yaw + (lu - 0.5) * wd); lp = np.radians(pitch + (0.5 - lv) * hd)
D = np.stack([np.sin(ly) * np.cos(lp), np.sin(lp), -np.cos(ly) * np.cos(lp)], -1)
z = D @ f
sx = (D @ r) / z / th; sy = (D @ u) / z / th
vx = (sx + 1) / 2 * PX - 0.5; vy = (1 - sy) / 2 * PX - 0.5
L = np.asarray(lay, np.float32)
new = np.stack([ndimage.map_coordinates(res[..., c], [vy, vx], order=1) for c in range(3)], -1)
old = np.stack([ndimage.map_coordinates(view[..., c], [vy, vx], order=1) for c in range(3)], -1)
print("mean change on the coat", float(np.abs(new - old)[L[..., 3] > 200].mean()))
Image.fromarray(np.dstack([np.clip(new, 0, 255), L[..., 3]]).astype(np.uint8), "RGBA").save(out / "layer.png")
Image.fromarray(np.concatenate([np.clip(view, 0, 255), res], 1).astype(np.uint8)).resize((1600, 800)).save(out / "cmp.png")
if "--apply" in sys.argv:
    Image.open(out / "layer.png").save(LAY, optimize=True)
    print("applied ->", LAY)
