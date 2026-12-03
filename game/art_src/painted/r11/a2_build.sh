#!/bin/bash
# Round 11 (artist): rebuild ALLEY-2 from the pieces (AI results are cached next to each step's output).
# usage: a2_build.sh SCRATCH_DIR   (needs B1.png, can_m342.png, A5eq_*, G/, D/, keep_hs.npy, C6c.png.d/00.png there)
set -e
S=$1; H=$(cd "$(dirname "$0")" && pwd)
OLD=$S/../old/pan_alley_fork_day_pre_r11.jpg
python3 $H/a2_comp.py $S/B1.png $S/can_m342.png $S/A5eq $S/C1.png
python3 $H/a2_tower.py $S/C1.png $OLD $S/C2.png $S/tw4.jpg
P_WING="Looking up at the gable end of an old English manor wing: one continuous wall of rough honey-coloured limestone blocks with visible mortar joints, white sash windows, the triangular gable of the same limestone under a dark grey slate roof edge with a thin stone coping, against a pale hazy autumn sky."
python3 $H/viewinp.py $S/C2.png $S/G 0 $S/G/mask_wing.png "$P_WING" $S/C3.png 1.0 1501
P_PATH="Standing at the edge of a gravel forecourt above a sloping autumn lawn: a narrow footpath of darker, trodden, compacted grey-tan gravel starts here and runs down across the lawn towards the calm lake, narrowing into the distance and joining the path by the water. On the near part of the path two separate chains of shoe prints are clearly pressed into the damp gravel, going down the path, and a few old shallow hollows hold rain water. Green lawn with fallen leaves on both sides. No paving, no kerbs, no cracks, no lines."
python3 $H/viewinp.py $S/C3.png $S/G 1 $S/G/mask_path.png "$P_PATH" $S/C4.png 1.0 1502
P_TOP="A narrow footpath of trodden grey-tan gravel runs down across a wide sloping autumn lawn and narrows smoothly into the distance, ending at the curved grey path by the lake. Green grass on both sides of it, all one continuous lawn. No steps, no slabs, no paving, no kerbs, no walls."
DEPTH=0.0 CANNY=0.3 python3 $H/viewinp.py $S/C4.png $S/G 1 $S/G/mask_pathtop.png "$P_TOP" $S/C5b.png 1.0 1504
SIG=6 REPLACE=1 KEEP=$S/keep_hs.npy EXEMPLAR=$S/C6c.png.d/00.png,200,600,824,990,0.55 python3 $H/gravel_detail.py $S/C5b.png $S/G1.png
python3 $H/ruts.py $S/G1.png $S/A5eq $S/C12.png
echo built $S/C12.png
python3 $H/a2_bowl.py $S/C12.png $S/C13.png $S/bowl.jpg
echo final $S/C13.png
# tower shaft joint, far gravel band (no AI)
python3 $H/a2_shaft.py $S/C13.png $S/C14.png $S/a2s_dbg.jpg
SIG=6 REPLACE=1 KEEP=$S/keep_hs.npy EXEMPLAR=$S/C6c.png.d/00.png,200,600,824,990,0.55 python3 $H/gravel_detail.py $S/C14.png $S/G172.png 172 3072
python3 $H/farband.py $S/C14.png $S/G172.png $S/A5eq $S/C15.png      # C15 = installed pan_alley_fork_day.jpg
