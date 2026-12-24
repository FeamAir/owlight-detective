# cuk10.py NAME TAG "PROMPT" [SRC]: Kontext over the blockout close-up, padded to 21:9 and cropped back -> out/NAME_TAG/fit.png
import sys, json, subprocess, io, base64, os, numpy as np
from PIL import Image
name, tag, prompt = sys.argv[1:4]
src = sys.argv[4] if len(sys.argv) > 4 else f'blk/{name}.jpg'
im = Image.open(src).convert('RGB'); W, H = im.size
PW = int(round(H * 21 / 9)); a = np.asarray(im); pad = (PW - W) // 2
a2 = np.pad(a, ((0, 0), (pad, PW - W - pad), (0, 0)), mode='edge')
b = io.BytesIO(); Image.fromarray(a2).save(b, 'JPEG', quality=94)
p = {"prompt": prompt, "image_url": "data:image/jpeg;base64," + base64.b64encode(b.getvalue()).decode(), "aspect_ratio": "21:9",
     "output_format": "png", "safety_tolerance": "2", **({"seed": int(os.environ["KSEED"])} if os.environ.get("KSEED") else {})}
od = f'out/{name}_{tag}'
r = subprocess.run([sys.executable, '/tmp/claude-0/-home-user-owlight-detective/2d70e854-6891-5837-8dce-a0065bfdf5bd/scratchpad/wt8/game/art_src/painted/z10/fal_z10.py', 'fal-ai/flux-pro/kontext',
                    f'{name}: крупный план (Kontext по каркасу)', '0.04', od], input=json.dumps(p), text=True, capture_output=True)
print(name, r.stdout.strip()[-100:], r.stderr.strip()[-300:])
if os.path.exists(f'{od}/00.png'):
    o = Image.open(f'{od}/00.png').convert('RGB').resize((PW, H), Image.LANCZOS).crop((pad, 0, pad + W, H)); o.save(f'{od}/fit.png')
