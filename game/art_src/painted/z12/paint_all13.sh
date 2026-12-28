#!/bin/bash
# paint_all13.sh — zone 13 (artist 2): the observatory panorama and its six close-ups with room_tow.py, node obs,
# from the scratch dir (blk/, geo_VP-OBS-1.npz, cgn/) into w/pan_obs_1.jpg and out/<asset>_w.jpg.
C="$(cd "$(dirname "$0")" && pwd)"
set -e
"$C/paint_pano12.sh" obs VP-OBS-1 pan_obs_1
for a in cu_obs_desk cu_obs_eyepiece cu_obs_globe_pins cu_obs_hatch cu_obs_scope cu_obs_table; do "$C/cu_paint12.sh" $a obs; done
