#!/bin/bash
# paint_all12.sh — zone 12 (artist 2): the three panoramas and the 11 close-ups from the scratch dir (blk/: the
# blockout renders; geo_<VP>.npz: z11/geo11.py + geosmooth11.py; cgn/: z11/cu_geo11.gd + cugeo11.py + geosmooth11.py)
# into w/<pano>.jpg and out/<asset>_w.jpg. EXPO raised where test_world wants a luminance sd > 0.06.
C="$(cd "$(dirname "$0")" && pwd)"
set -e
"$C/paint_pano12.sh" land VP-TOW-LANDING pan_tow_landing
"$C/paint_pano12.sh" quiet VP-QUIET-1 pan_quiet_1
"$C/paint_pano12.sh" mech VP-MECH-1 pan_mech_1
EXPO=1.7 "$C/cu_paint12.sh" cu_quiet_door land; EXPO=1.6 "$C/cu_paint12.sh" cu_quiet_door_open land
for a in cu_quiet_wall cu_quiet_bowl; do "$C/cu_paint12.sh" $a quiet; done
for a in cu_mech_frame cu_mech_setdial cu_mech_setdial_back cu_mech_panel cu_mech_keys cu_tow_grate_p39; do "$C/cu_paint12.sh" $a mech; done
EXPO=1.9 "$C/cu_paint12.sh" cu_mech_highlever mech
