#!/bin/bash
# emo.sh NAME EMO "EXPRESSION" CROP — edit the portrait's painting to a new expression (same picture), then lay out
set -e
H=/tmp/claude-0/s/765200107827/scratchpad/wt12/game/art_src/painted/chars; C=/tmp/claude-0/s/765200107827/scratchpad/chr/portraits
n=$1; e=$2; x=$3; cr=$4; W=$C/${n}_$e; mkdir -p $W
python3 -c "
import json,base64,sys
print(json.dumps({'prompt':'Change only the facial expression: '+sys.argv[1]+'. Keep everything else exactly the same: the same person, face shape, hair, clothes, pose, framing, lighting, painting style and dark background.','image_url':'data:image/png;base64,'+base64.b64encode(open(sys.argv[2],'rb').read()).decode(),'output_format':'png','safety_tolerance':'2'}))" "$x" $C/$n/gen/00.png > $W/p.json
cd $H && python3 fal_chars.py fal-ai/flux-pro/kontext "портрет $n: эмоция $e" 0.04 $W/gen < $W/p.json | tail -1
python3 portrait.py $C/$n/gen/00.png ${n}_$e x x $cr | tail -1
