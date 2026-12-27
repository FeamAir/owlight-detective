#!/bin/bash
# layers12.sh KIT — zone 12's five patch layers from the render_patches kit (render_patches.sh --kit=KIT), run in
# the scratch dir (out/cu_quiet_door_open_w.jpg): the grates and the door on the landing — z10/layfix.py; the door
# on cu_quiet_door — the painted cu_quiet_door_open itself (the same camera), cut by the kit's alpha to the layer's
# rect (patch_layers.yaml: [0, 0, 0.7794, 1]). Writes art_src/painted/patches/ and assets/patches/.
C="$(cd "$(dirname "$0")" && pwd)"; G="$C/../../.."; K=$1
set -e
for x in quiet_door_open_at_VP-TOW-LANDING:wood grate_g1_down_at_VP-TOW-LANDING:iron grate_p39_open_at_VP-MECH-1:iron \
         grate_p39_open_at_cu_tow_grate_p39:iron; do
  n=${x%:*}; python3 "$C/../z10/layfix.py" "$K" $n "$G/art_src/painted/patches/$n.png" --tex ${x#*:}
  cp "$G/art_src/painted/patches/$n.png" "$G/assets/patches/$n.png"
done
python3 - "$K" "$G" <<'P'
import sys, numpy as np, cv2
from PIL import Image
K, G = sys.argv[1:3]; n = "quiet_door_open_at_cu_quiet_door"
al = Image.open(f"{K}/{n}/alpha.png").convert("L"); W, H = al.size
full = Image.open("out/cu_quiet_door_open_w.jpg").convert("RGB")
src = full.crop((0, 0, round(0.7794 * full.width), full.height)).resize((W, H), Image.LANCZOS)
a = cv2.GaussianBlur(cv2.dilate(np.asarray(al).astype(np.float32), np.ones((5, 5), np.uint8)), (0, 0), 1.2)
o = Image.fromarray(np.dstack([np.asarray(src), np.clip(a, 0, 255).astype(np.uint8)]), "RGBA")
for d in ("art_src/painted/patches", "assets/patches"):
    o.save(f"{G}/{d}/{n}.png")
print("ok", n)
P
