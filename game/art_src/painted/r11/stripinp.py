#!/usr/bin/env python3
"""Round 11 (artist): repaint a strip of the equirect panorama directly (no perspective view) — for wide, almost
level scenery such as a lake and its far hills, where several perspective views always leave a seam at their edges.
One FLUX inpainting pass over the whole strip; the result goes back under the mask, colour pulled to the old picture
along the border (gain field) and joined by multi-band blending.
  stripinp.py PANO X0 Y0 X1 Y1 MASK.png PROMPT OUT.png [strength=0.95] [seed=1700]
MASK.png: strip-size, white = repaint."""
import json, os, subprocess, sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "r8")); sys.path.insert(0, str(HERE))
from seqpaint2 import uri  # noqa: E402
from seqpaint3 import multiband, gain_field  # noqa: E402

FAL = str(HERE.parent / "r5" / "fal_r11.py")


def main():
    pano, x0, y0, x1, y1, mp, prompt, outp = sys.argv[1:9]
    x0, y0, x1, y1 = map(int, (x0, y0, x1, y1))
    strength = float(sys.argv[9]) if len(sys.argv) > 9 else 0.95
    seed = int(sys.argv[10]) if len(sys.argv) > 10 else 1700
    A = np.asarray(Image.open(pano).convert("RGB"), np.float32)
    cv = A[y0:y1, x0:x1]
    h, w = cv.shape[:2]
    m = np.asarray(Image.open(mp).convert("L").resize((w, h)), np.float32) / 255.0
    mb = m > 0.5
    W16, H16 = (w // 16) * 16, (h // 16) * 16
    od = Path(outp + ".d"); od.mkdir(parents=True, exist_ok=True)
    g8 = lambda a: Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).convert("RGB")
    g8(cv).save(od / "input.png"); g8(mb * 255.0).save(od / "mask.png")
    if not (od / "00.png").exists():
        payload = {"prompt": "A realistic wide photograph. " + prompt,
                   "image_url": uri(g8(cv).resize((W16, H16), Image.LANCZOS)),
                   "mask_url": uri(g8(mb * 255.0).resize((W16, H16))),
                   "strength": strength, "image_size": {"width": W16, "height": H16}, "num_inference_steps": 30,
                   "guidance_scale": 3.5, "seed": seed, "num_images": 1, "enable_safety_checker": True,
                   "output_format": "png"}
        r = subprocess.run([sys.executable, FAL, "fal-ai/flux-general/inpainting",
                            f"PATH-1 полоса панорамы {x0}..{x1} (r11)", f"{0.075 * W16 * H16 / 1e6:.3f}", str(od)],
                           input=json.dumps(payload), text=True, capture_output=True)
        print(r.stdout.strip()[-160:], r.stderr.strip()[-300:], flush=True)
        if not (od / "00.png").exists():
            sys.exit(1)
    out = np.asarray(Image.open(od / "00.png").convert("RGB").resize((w, h), Image.LANCZOS), np.float32)
    ring = (ndimage.binary_dilation(mb, iterations=12) & ~mb).astype(np.float32)
    out = np.clip((out + 8) * np.exp(gain_field(out, cv, ring, s=float(os.environ.get("GAIN_S", 30)))) - 8, 0, 255)
    blend, _ = multiband(cv, out, ndimage.gaussian_filter(mb.astype(np.float32), 1.0), n=5)
    wgt = ndimage.gaussian_filter(ndimage.binary_dilation(mb, iterations=20).astype(np.float32), 3)
    wgt[:3] = 0; wgt[-3:] = 0; wgt[:, :3] = 0; wgt[:, -3:] = 0
    wgt = ndimage.gaussian_filter(wgt, 2)[..., None]
    A[y0:y1, x0:x1] = cv * (1 - wgt) + blend * wgt
    Image.fromarray(np.clip(A, 0, 255).astype(np.uint8)).save(outp)
    g8(np.concatenate([cv, blend], 0)).save(str(outp) + ".cmp.jpg")
    print("written")


if __name__ == "__main__":
    main()
