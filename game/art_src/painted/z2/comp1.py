import numpy as np
from PIL import Image
from scipy import ndimage
base = np.asarray(Image.open("U4/00.png").convert("RGB").resize((4096, 2048), Image.LANCZOS), np.float32)
def nconv(v, m, s):
    md = ('nearest', 'wrap') + (('constant',) if v.ndim == 3 else ()); a = ndimage.gaussian_filter(v * m, [s, s] + ([0] if v.ndim == 3 else []), mode=md); b = ndimage.gaussian_filter(m.astype(np.float32), [s, s] + ([0] if m.ndim == 3 else []), mode=md)
    return a / np.maximum(b, 1e-4)
out = base.copy()
for name, sig, gain in (("floor", 18, 1.0), ("ceil", 30, 1.0)):
    m = np.load(f"m_{name}.npy")
    t = np.load(f"tex_{name}.npy").astype(np.float32)
    me = ndimage.binary_erosion(m, iterations=3)
    lb = nconv(base.mean(-1), me, sig); lt = nconv(t.mean(-1), me, sig)
    L = np.clip(lb / np.maximum(lt, 1), 0.05, 3.0) * gain
    bl = np.asarray(Image.open("eq_beauty.png").convert("L").resize((4096, 2048), Image.BILINEAR), np.float32)
    ao = nconv(bl, me, 6) / np.maximum(nconv(bl, me, 120), 1)
    L = L * np.clip(ao, 0.25, 1.6) ** 0.6
    rgb = t * L[..., None]
    if name == "floor":
        g = rgb.mean(-1, keepdims=True); rgb = (g + (rgb - g) * 0.78) * 0.8
    # keep the painting's colour cast of the light (warm pools), lightly
    cb = nconv(base, me[..., None].repeat(3, -1), sig) / np.maximum(lb[..., None], 1)
    ct = nconv(t, me[..., None].repeat(3, -1), sig) / np.maximum(lt[..., None], 1)
    rgb = rgb * np.clip(cb / np.maximum(ct, 0.05), 0.6, 1.6) ** 0.35
    w = ndimage.gaussian_filter(me.astype(np.float32), 1.5)[..., None]
    out = out * (1 - w) + rgb * w
np.save("comp1.npy", out.astype(np.float16))
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save("comp1.png")
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).resize((2048, 1024), Image.LANCZOS).save("comp1_v.jpg")
