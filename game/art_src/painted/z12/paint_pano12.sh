#!/bin/bash
# paint_pano12.sh NODE VP PANO — zone 12: one panorama from the scratch dir (blk/PANO.jpg, geo_VP.npz, the QA pass
# json for the eye) into w/PANO.jpg; the lantern at the eye, 0.45 m lower.
C="$(cd "$(dirname "$0")" && pwd)"; P="$C/.."
n=$1; v=$2; p=$3
L=$(python3 -c "import json; e=json.load(open('$C/../../../../builds/qa_pass/house/qa_pass.json'))['viewpoints']['$v']['eye']; print(f'{e[0]:.3f},{e[1]-0.45:.3f},{e[2]:.3f}')")
python3 "$P/z11/prep11.py" blk/$p.jpg geo_$v.npz blk/${p}_clean.jpg >/dev/null
[ "$n" = obs ] && python3 "$C/keepraw13.py" blk/$p.jpg geo_$v.npz blk/${p}_clean.jpg   # the brass rings stay whole
NODE=$n LANT=$L python3 "$P/z10/pano_paint.py" "$C/room_tow.py" blk/${p}_clean.jpg geo_$v.npz w/$p.jpg
[ "$v" = VP-TOW-LANDING ] && python3 "$C/mouth12.py" w/$p.jpg blk/$p.jpg geo_$v.npz   # QA r1 С-1: the steps in the mouth
