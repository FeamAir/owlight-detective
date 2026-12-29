#!/usr/bin/env python3
"""portrait.py REF.png NAME "PERSON" ["EXPRESSION"] — a dialogue portrait (brief 2.9; artist 2, 28.12): fal Kontext paints
the person of the reference (sheet / existing portrait) waist-up in three-quarter view on a dark warm plain ground,
BiRefNet cuts it, and it is laid out like the game's portraits: 832×1040 RGBA, the figure standing on the bottom edge.
Writes chars/portrait_NAME.png (the game copy is made by hand: assets/portraits/NAME.png)."""
import base64, io, json, subprocess, sys
from pathlib import Path
import numpy as np
from PIL import Image
H = Path(__file__).resolve().parent; CHR = Path("/tmp/claude-0/s/765200107827/scratchpad/chr/portraits")
ref, name, person = sys.argv[1:4]; expr = sys.argv[4] if len(sys.argv) > 4 else "a neutral, reserved expression"
W = CHR / name; W.mkdir(parents=True, exist_ok=True)
du = lambda im: "data:image/png;base64," + base64.b64encode((lambda b: (im.save(b, "PNG"), b.getvalue())[1])(io.BytesIO())).decode()


def fal(model, what, cost, out, payload):
    r = subprocess.run([sys.executable, str(H / "fal_chars.py"), model, what, str(cost), str(out)], input=json.dumps(payload),
                       text=True, capture_output=True)
    print(r.stdout.strip()[-160:])
    if not (out / "00.png").exists():
        sys.exit("fal failed " + r.stderr[-200:])


fal("fal-ai/flux-pro/kontext", f"портрет {name}", 0.04, W / "gen",
    {"prompt": "Paint a waist-up portrait of the same person as in this picture — " + person + " — in a three-quarter view, "
     "looking slightly past the viewer, " + expr + ". Realistic oil painting, soft painterly brushwork, muted warm colours, "
     "soft light from the front and above, a plain dark warm brown background, no text.",
     "image_url": du(Image.open(ref).convert("RGB")), "aspect_ratio": "3:4", "output_format": "png", "safety_tolerance": "2"})
fal("fal-ai/birefnet/v2", f"вырезка портрета {name}", 0.01, W / "cut",
    {"image_url": du(Image.open(W / "gen" / "00.png").convert("RGB")), "model": "Portrait", "operating_resolution": "1024x1024",
     "output_format": "png", "refine_foreground": True})
C = Image.open(W / "cut" / "00.png").convert("RGBA"); a = np.asarray(C)[..., 3] > 20; ys, xs = np.nonzero(a)
C = C.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
C = C.crop((0, 0, C.width, int(C.height * float(sys.argv[5] if len(sys.argv) > 5 else 0.56))))          # waist-up (brief 2.9): the head and the body to the waist
a2 = np.asarray(C)[..., 3] > 20; xs2 = np.nonzero(a2.any(0))[0]; C = C.crop((xs2.min(), 0, xs2.max() + 1, C.height))
k = min(1040 / C.height, 1.25 * 832 / C.width)                 # wide shoulders may run past the frame's sides
C = C.resize((round(C.width * k), round(C.height * k)), Image.LANCZOS); O = Image.new("RGBA", (832, 1040), (0, 0, 0, 0))
O.paste(C, ((832 - C.width) // 2, 1040 - C.height), C); O.save(H / f"portrait_{name}.png"); print("→", H / f"portrait_{name}.png")
