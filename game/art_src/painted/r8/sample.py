#!/usr/bin/env python3
"""Round 8 (artist): one object sample in two steps over a blockout view (render_guides / render_sample + prep).
Step 1 flux-general img2img + ControlNet Union depth/canny over the blockout beauty; step 2 Kontext «photo, move nothing».
argv: VIEWBASE (…/VP-X_v0) OUTDIR PROMPT_JSON   (prompt json: {"p1": …, "p2": …, "what": …, "strength": .9, "seed": 5})
Fal through r5/fal_r8.py (logged, $10 round limit). Reuses existing results."""
import base64, io, json, subprocess, sys
from pathlib import Path
from PIL import Image

FAL = str(Path(__file__).resolve().parents[1] / "r5" / "fal_r8.py")
base, out, cfg = sys.argv[1], Path(sys.argv[2]), json.loads(Path(sys.argv[3]).read_text())
out.mkdir(parents=True, exist_ok=True)


def uri(p):
    im = Image.open(p).convert("RGB")
    b = io.BytesIO(); im.save(b, "PNG")
    return "data:image/png;base64," + base64.b64encode(b.getvalue()).decode()


def fal(model, what, cost, d, payload):
    if (d / "00.png").exists():
        return
    r = subprocess.run([sys.executable, FAL, model, what, str(cost), str(d)], input=json.dumps(payload), text=True,
                       capture_output=True)
    print(r.stdout.strip()[-200:], r.stderr.strip()[-300:])


w = Image.open(f"{base}_beauty.png").size[0]
s1 = out / "s1"
if not cfg.get("skip1"):
    p = {"prompt": cfg["p1"], "image_url": uri(f"{base}_beauty.png"), "strength": cfg.get("strength", 0.9),
         "image_size": {"width": w, "height": w}, "num_inference_steps": 28, "guidance_scale": 3.5,
         "seed": cfg.get("seed", 5), "num_images": 1, "enable_safety_checker": True, "output_format": "png",
         "controlnet_unions": [{"path": "InstantX/FLUX.1-dev-Controlnet-Union", "controls": [
             {"control_image_url": uri(f"{base}_depthc.png"), "control_mode": "depth",
              "conditioning_scale": cfg.get("ds", 0.75), "end_percentage": 0.9},
             {"control_image_url": uri(f"{base}_canny.png"), "control_mode": "canny",
              "conditioning_scale": cfg.get("cs", 0.55), "end_percentage": 0.7}]}]}
    fal("fal-ai/flux-general/image-to-image", cfg["what"] + " (шаг 1)", 0.079, s1, p)
s2 = out / "s2"
src = Path(cfg["src"]) if cfg.get("src") else (s1 / "00.png" if not cfg.get("skip1") else Path(f"{base}_beauty.png"))
fal("fal-ai/flux-pro/kontext", cfg["what"] + " (шаг 2)", 0.04, s2,
    {"image_url": uri(src), "prompt": cfg["p2"], "guidance_scale": 3.5, "num_images": 1, "output_format": "png",
     "seed": cfg.get("seed", 5)})
print("done", out)
