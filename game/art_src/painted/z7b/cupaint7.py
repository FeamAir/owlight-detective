# cupaint.py NAME SEED STRENGTH "PROMPT" : a close-up painted over its blockout (flux-general inpaint, canny of the
# blockout keeps every edge in place), through fal_z4 (logged) -> cu/NAME_<seed>/00.png
import sys, json, subprocess, numpy as np
from PIL import Image
from scipy import ndimage as nd
sys.path.insert(0, '/home/user/owlight-detective/game/art_src/painted/r8'); from seqpaint2 import uri
name, seed, st, prompt = sys.argv[1], int(sys.argv[2]), float(sys.argv[3]), sys.argv[4]
cs = float(sys.argv[5]) if len(sys.argv) > 5 else 0.55
import os
src = os.environ.get('SRC', f'blk/{name}.jpg')
im = Image.open(src).convert('RGB').resize((1600, 720)); W, H = im.size
blk = Image.open(os.environ.get('EDGE', f'blk/{name}.jpg')).convert('RGB').resize((1600, 720))
a = np.asarray(blk, np.float32); L = nd.gaussian_filter(a.mean(-1), 1.2)
g = np.hypot(nd.sobel(L, 0), nd.sobel(L, 1))
e = g > max(np.percentile(g, 88), 12)
if __import__('os').environ.get('NOGREEN'):   # no edges inside foliage (rounded blockout bushes became glass rings)
    gr = nd.binary_dilation((a[..., 1] > a[..., 0] * 1.05) & (a[..., 1] > a[..., 2] * 1.3) & (a[..., 1] > 40), iterations=6)
    e &= ~gr
Image.fromarray((e * 255).astype(np.uint8)).convert('RGB').save(f'out/{name}_canny.png')
p = {"prompt": prompt, "image_url": uri(im), "mask_url": uri(Image.open(os.environ["MASK"]).convert("RGB") if os.environ.get("MASK") else Image.new('RGB', (W, H), (255, 255, 255))),
     "strength": st, "image_size": {"width": W, "height": H}, "num_inference_steps": 30, "guidance_scale": 3.5,
     "seed": seed, "num_images": 1, "enable_safety_checker": True, "output_format": "png",
     "controlnet_unions": [{"path": "InstantX/FLUX.1-dev-Controlnet-Union", "controls": [
         {"control_image_url": uri(Image.open(f'out/{name}_canny.png')), "control_mode": "canny",
          "conditioning_scale": cs, "end_percentage": float(__import__("os").environ.get("CEND", "0.65"))}]}]}
r = subprocess.run([sys.executable, '/tmp/claude-0/-home-user-owlight-detective/2d70e854-6891-5837-8dce-a0065bfdf5bd/scratchpad/wt6/game/art_src/painted/z7b/fal_z7b.py', 'fal-ai/flux-general/inpainting',
                    f'{name}: крупный план по каркасу (контуры)', f'{0.075 * W * H / 1e6:.3f}', f'out/{name}_{seed}' + os.environ.get('TAG', '')],
                   input=json.dumps(p), text=True, capture_output=True)
print(name, r.stdout.strip()[-120:], r.stderr.strip()[-300:])
