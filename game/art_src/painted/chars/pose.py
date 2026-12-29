#!/usr/bin/env python3
"""pose.py SPRITE SHEET.png "PERSON" "POSE" [--furniture] [--n N] [--pick K] [--move …] [--relit K] — one painted pose
of a character (artist 2, characters round 28.12; method: docs/art/characters-log.md):
1. the blockout frame (masks/SPRITE.blockout.raw.png or .raw.png) on grey, 832×1248;
2. fal Kontext multi: [reference sheet, frame] → the person in the frame's pose (fal_chars.py logs the cost);
3. BiRefNet cut (+ grabCut over the grey for furniture that is part of the sprite);
4. pilot_install.py: fitted to the blockout figure's height, masks/SPRITE.raw/.occ/.S.png (blockout kept);
5. sprite_match.py people --only=SPRITE (its side edits to people_sprites.yaml / sprite_base.json are undone).
Work files: $CHR/<sprite>/ (CHR = the scratch dir, default /tmp/claude-0/s/765200107827/scratchpad/chr)."""
import base64, io, json, os, subprocess, sys
from pathlib import Path
import numpy as np, cv2
from PIL import Image
H = Path(__file__).resolve().parent; M = H.parent / "masks"; G = H.parents[2]
CHR = Path(os.environ.get("CHR", "/tmp/claude-0/s/765200107827/scratchpad/chr"))
sprite, sheet, person, pose = sys.argv[1:5]
arg = lambda k, d=None: sys.argv[sys.argv.index(k) + 1] if k in sys.argv else d
furn = "--furniture" in sys.argv; n = int(arg("--n", "1")); pick = int(arg("--pick", "0"))
W = CHR / sprite.split("@")[0].replace("/", "_") / sprite.split("@")[1]; W.mkdir(parents=True, exist_ok=True)


def du(im):
    b = io.BytesIO(); im.save(b, "PNG"); return "data:image/png;base64," + base64.b64encode(b.getvalue()).decode()


def fal(model, what, cost, out, payload):
    r = subprocess.run([sys.executable, str(H / "fal_chars.py"), model, what, str(cost), str(out)],
                       input=json.dumps(payload), text=True, capture_output=True)
    print(r.stdout.strip()[-200:]);
    if not (out / "00.png").exists():
        sys.exit("fal failed: " + r.stderr[-300:])


src = M / f"{sprite}.blockout.raw.png"
if not src.exists():
    src = M / f"{sprite}.raw.png"
if not src.exists():
    src = G / "assets" / "people" / f"{sprite}.png"
r = Image.open(src).convert("RGBA"); FW, FH = 832, 1248
sc = min(FH * 0.92 / r.size[1], FW * 0.92 / r.size[0]); rs = r.resize((round(r.size[0] * sc), round(r.size[1] * sc)), Image.LANCZOS)
fr = Image.new("RGB", (FW, FH), (128, 128, 128)); fr.paste(rs, ((FW - rs.size[0]) // 2, (FH - rs.size[1]) // 2), rs)
fr.save(W / "frame.png")
STY = (" Realistic oil painting, soft painterly brushwork, muted warm colours, soft even diffuse light from the front, no cast"
       " shadow on the floor. Plain flat mid-grey background, nothing else in the picture, no text.")
prompt = ("The second image is a crude mannequin blockout on a grey background. Repaint it as the exact same person shown in"
          " the first image — " + person + " — in exactly the same pose, position, size, outline and viewing angle as the"
          " mannequin: " + pose + "." + STY)
fal("fal-ai/flux-pro/kontext/multi", f"поза {sprite}", 0.04 * n, W / "gen",
    {"prompt": prompt, "image_urls": [du(Image.open(sheet).convert("RGB")), du(fr)], "aspect_ratio": "2:3",
     "output_format": "png", "safety_tolerance": "2", "num_images": n})
gen = W / "gen" / f"{pick:02d}.png"
fal("fal-ai/birefnet/v2", f"вырезка {sprite}", 0.01, W / f"cut{pick}",
    {"image_url": du(Image.open(gen).convert("RGB")), "model": "General Use (Heavy)", "operating_resolution": "1024x1024",
     "output_format": "png", "refine_foreground": True})
I = np.asarray(Image.open(gen).convert("RGB")); A = np.asarray(Image.open(W / f"cut{pick}" / "00.png"))[..., 3]
if furn:                                             # chairs / benches that are part of the sprite: grabCut over the grey
    h, w = A.shape; m = np.full((h, w), cv2.GC_PR_BGD, np.uint8)
    bg = np.median(np.concatenate([I[:40, :40].reshape(-1, 3), I[:40, -40:].reshape(-1, 3)]), 0)
    lum = I.mean(-1); sat = (I.max(-1) - I.min(-1)) / np.maximum(I.max(-1), 1)
    # furniture: far from the grey and either coloured (wood, leather) or dark — not the pale floor / wall planes
    m[(np.abs(I.astype(float) - bg).sum(-1) > 60) & ((sat > 0.28) | (lum < 95))] = cv2.GC_PR_FGD; m[A > 200] = cv2.GC_FGD
    m[:8] = cv2.GC_BGD; m[:, :8] = cv2.GC_BGD; m[:, -8:] = cv2.GC_BGD
    cv2.grabCut(cv2.cvtColor(I, cv2.COLOR_RGB2BGR), m, None, np.zeros((1, 65)), np.zeros((1, 65)), 5, cv2.GC_INIT_WITH_MASK)
    fg = ((m == cv2.GC_FGD) | (m == cv2.GC_PR_FGD)).astype(np.uint8)
    k, lab, st, _ = cv2.connectedComponentsWithStats(fg); fg = (lab == 1 + np.argmax(st[1:, cv2.CC_STAT_AREA])).astype(np.uint8)
    ys_ = np.nonzero(fg)[0]; low = np.zeros_like(fg, bool); low[int(ys_.min() + 0.6 * (ys_.max() - ys_.min())):] = True
    floorish = low & (lum > 55) & (sat < 0.5) & (A < 128)       # a floor plane the generator drew under the chair
    fg[cv2.dilate(floorish.astype(np.uint8), np.ones((5, 5), np.uint8)) > 0] = 0
    k, lab, st, _ = cv2.connectedComponentsWithStats(fg); fg = (lab == 1 + np.argmax(st[1:, cv2.CC_STAT_AREA])).astype(np.uint8)
    A = np.maximum(cv2.GaussianBlur(cv2.morphologyEx(fg, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8)).astype(np.float32), (0, 0), 1.0) * 255, A)
cut = H / f"{sprite.split('@')[0]}@{sprite.split('@')[1]}.cut.png"
Image.fromarray(np.dstack([I, A.astype(np.uint8)]), "RGBA").save(cut)
print("cut →", cut)
