# km8.py NAME TAG "PROMPT" SRC REF [REF2]: Kontext multi (source + style references), padded to 21:9 -> out/NAME_TAG/fit.png
import sys, json, subprocess, io, base64, os, numpy as np
from PIL import Image
name, tag, prompt, src = sys.argv[1:5]; refs = sys.argv[5:]
im = Image.open(src).convert('RGB'); W, H = im.size
PW = int(round(H * 21 / 9)); pad = (PW - W) // 2
a2 = np.pad(np.asarray(im), ((0, 0), (pad, PW - W - pad), (0, 0)), mode='edge')
def uri(x):
    b = io.BytesIO(); x.save(b, 'JPEG', quality=93); return "data:image/jpeg;base64," + base64.b64encode(b.getvalue()).decode()
urls = [uri(Image.fromarray(a2))] + [uri(Image.open(r).convert('RGB')) for r in refs]
p = {"prompt": prompt, "image_urls": urls, "aspect_ratio": "21:9", "output_format": "png", "safety_tolerance": "2",
     **({"seed": int(os.environ["KSEED"])} if os.environ.get("KSEED") else {})}
od = f'out/{name}_{tag}'
r = subprocess.run([sys.executable, '/tmp/claude-0/-home-user-owlight-detective/2d70e854-6891-5837-8dce-a0065bfdf5bd/scratchpad/wt8/game/art_src/painted/z8b/fal_z8b.py', 'fal-ai/flux-pro/kontext/multi',
                    f'{name}: крупный план (Kontext multi, каркас + образец)', '0.04', od], input=json.dumps(p), text=True, capture_output=True)
print(name, r.stdout.strip()[-100:], r.stderr.strip()[-300:])
if os.path.exists(f'{od}/00.png'):
    o = Image.open(f'{od}/00.png').convert('RGB').resize((PW, H), Image.LANCZOS).crop((pad, 0, pad + W, H)); o.save(f'{od}/fit.png')
