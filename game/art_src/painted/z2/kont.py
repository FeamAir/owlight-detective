"""kont.py IN.png OUT_DIR SEED NOTE PROMPT [REF.png] — FLUX Kontext [pro] (multi with a reference) through fal_z2.py"""
import sys, json, subprocess
sys.path.insert(0, "/home/user/owlight-detective/game/art_src/painted/r8")
from seqpaint2 import uri
from PIL import Image
inp, od, seed, note, prompt = sys.argv[1:6]
im = Image.open(inp).convert("RGB")
if len(sys.argv) > 6:
    model = "fal-ai/flux-pro/kontext/multi"
    p = {"prompt": prompt, "image_urls": [uri(im), uri(Image.open(sys.argv[6]).convert("RGB"))]}
else:
    model = "fal-ai/flux-pro/kontext"
    p = {"prompt": prompt, "image_url": uri(im)}
p.update({"seed": int(seed), "guidance_scale": 3.5, "num_images": 1, "output_format": "png", "safety_tolerance": "2"})
r = subprocess.run([sys.executable, "/home/user/owlight-detective/game/art_src/painted/z2/fal_z2.py", model, note, "0.040", od],
                   input=json.dumps(p), text=True, capture_output=True)
print(r.stdout.strip()[-200:], r.stderr.strip()[-300:])
