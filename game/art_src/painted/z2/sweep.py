import sys, numpy as np
sys.path.insert(0, "/home/user/owlight-detective/game/tools")
import pano_view as pv
from PIL import Image, ImageDraw
pano = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
out = sys.argv[2]
cells = []
for pitch in (40, 20, 0, -40):
    for yaw in range(0, 360, 15):
        im = pv.sample(pano, pv.view_dirs(yaw, pitch))
        img = Image.fromarray(np.clip(im, 0, 255).astype(np.uint8))
        img.save(f"{out}/f_y{yaw:03d}_p{pitch:+03d}.jpg", quality=85)
        t = img.resize((234, 108)); ImageDraw.Draw(t).text((3, 2), f"{yaw}/{pitch}", fill=(255, 255, 0)); cells.append(t)
for pitch in (85, -85):
    im = pv.sample(pano, pv.view_dirs(0, pitch)); img = Image.fromarray(np.clip(im, 0, 255).astype(np.uint8))
    img.save(f"{out}/f_{'up' if pitch > 0 else 'down'}.jpg", quality=85)
    t = img.resize((234, 108)); ImageDraw.Draw(t).text((3, 2), "up" if pitch > 0 else "down", fill=(255, 255, 0)); cells.append(t)
S = Image.new("RGB", (24 * 234 // 2, 9 * 108))
for i, t in enumerate(cells): S.paste(t, ((i % 12) * 234, (i // 12) * 108))
S.save(f"{out}/contact.jpg", quality=88)
