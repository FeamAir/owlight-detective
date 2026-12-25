#!/bin/bash
# cu_paint11.sh ASSET NODE [REACH]   (env SPEC=room_cu OBJ=fork FLOOR=y for the close-up sets) — zone 11: paint a close-up in world space with the panorama's spec (room_pass.py),
# the lantern at the camera, from scratch dir files: blk/ASSET.jpg, cgn/ASSET.npz → out/ASSET_w.jpg
H="$(cd "$(dirname "$0")" && pwd)"
a=$1; n=$2
L=$(python3 -c "import numpy as np; g=np.load('cgn/$a.npz'); e=g['eye']; print(f'{e[0]:.3f},{e[1]-0.35:.3f},{e[2]:.3f}')")
python3 "$H/prep11.py" blk/$a.jpg cgn/$a.npz blk/${a}_clean.jpg >/dev/null
EXPO=${EXPO:-1.35} NODE=$n LANT=$L REACH=${3:-2.5} python3 "$H/../z10/pano_paint.py" "$H/${SPEC:-room_pass}.py" blk/${a}_clean.jpg cgn/$a.npz out/${a}_w.jpg
