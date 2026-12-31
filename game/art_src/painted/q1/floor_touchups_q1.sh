#!/usr/bin/env bash
# Floor touch-ups (coordinator 31.12, docs/art/polish-paint-log.md 18): VP-IDA-1 yaw 184–206 (blotches around
# Martha's spot) and VP-GAL-1 yaw 160–185 (pebble patch with a baluster ghost right of the post, a plank rectangle).
# Inputs: the panoramas as they were (builds/polish/before/floor/); outputs: both copies (assets/pano, art_src/painted).
set -euo pipefail
G="$(cd "$(dirname "$0")/../../.." && pwd)"; F="$G/art_src/painted/q1/floor_fill_q1.py"; B="${1:-$G/../builds/polish/before/floor}"
T="$(mktemp -d)"
python3 "$F" "$B/pan_ida_1_day.jpg" "$T/i1.jpg" --board 45 --shift 1.2 \
  --poly 4111,1257 4276,1180 4400,1196 4470,1205 4470,1235 4400,1242 4276,1318 4186,1342 4111,1342 4060,1300
python3 "$F" "$T/i1.jpg" "$T/i2.jpg" --board 45 --shift -0.45 --feather 4 --poly 4060,1262 4150,1262 4150,1308 4060,1308
python3 "$F" "$T/i2.jpg" "$T/i3.jpg" --board 45 --shift -0.5 --feather 4 --poly 4336,1248 4392,1248 4392,1290 4336,1290
python3 "$F" "$T/i3.jpg" "$T/ida.jpg" --board 45 --shift 0.55 --feather 5 \
  --poly 4270,1190 4400,1198 4470,1206 4470,1236 4400,1240 4300,1236 4270,1215
python3 "$F" "$B/pan_gal_n1_day.jpg" "$T/g1.jpg" --board 90 --shift -0.9 --feather 4 --poly 4037,1236 4170,1236 4170,1292 4037,1292
python3 "$F" "$T/g1.jpg" "$T/gal.jpg" --board 90 --shift -0.9 --feather 3 --poly 4005,1318 4185,1318 4185,1356 4005,1356
for n in ida:pan_ida_1_day gal:pan_gal_n1_day; do
  cp "$T/${n%%:*}.jpg" "$G/assets/pano/${n#*:}.jpg"; cp "$T/${n%%:*}.jpg" "$G/art_src/painted/${n#*:}.jpg"
done
rm -rf "$T"
