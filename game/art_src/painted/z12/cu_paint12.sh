#!/bin/bash
# cu_paint12.sh ASSET NODE — zone 12: a close-up in world space with room_tow.py (the blockout's spot is the light,
# LITOFF), from the scratch dir: blk/ASSET.jpg, cgn/ASSET.npz → out/ASSET_w.jpg
H="$(cd "$(dirname "$0")" && pwd)"
a=$1; n=$2
L=$(python3 -c "import numpy as np; g=np.load('cgn/$a.npz'); e=g['eye']; print(f'{e[0]:.3f},{e[1]-0.35:.3f},{e[2]:.3f}')")
python3 "$H/../z11/prep11.py" blk/$a.jpg cgn/$a.npz blk/${a}_clean.jpg >/dev/null
[ "$n" = obs ] && python3 "$H/keepraw13.py" blk/$a.jpg cgn/$a.npz blk/${a}_clean.jpg   # the brass rings stay whole
LITOFF=1 EXPO=${EXPO:-1.3} NODE=$n LANT=$L python3 "$H/../z10/pano_paint.py" "$H/room_tow.py" blk/${a}_clean.jpg cgn/$a.npz out/${a}_w.jpg
