#!/bin/bash
# paint_all11.sh — zone 11, pass 2: both panoramas and the 20 painted close-ups (the peephole is peep11.py), from the
# scratch dir (blk/, geo_p1.npz, geo_p2.npz, cgn/) into w/p1.jpg, w/p2.jpg and out/*_w.jpg. THICK=1 thickens the record
# on the first fork's mark in pan_pass_2 (the north sign kept as drawn).
C="$(cd "$(dirname "$0")" && pwd)"; P="$C/.."
set -e
for n in 1 2; do
  python3 "$C/prep11.py" blk/pan_pass_$n.jpg geo_p$n.npz blk/pan_pass_${n}_clean.jpg >/dev/null
  NODE=$n THICK=$([ $n = 2 ] && echo 1 || echo 0) python3 "$P/z10/pano_paint.py" "$C/room_pass.py" blk/pan_pass_${n}_clean.jpg geo_p$n.npz w/p$n.jpg
done
for a in cu_pass_fork cu_pass_fork_n cu_pass_fork_e cu_pass_fork_s cu_pass_fork_w cu_pass_fork_ring cu_pass_fork_arcs \
         cu_pass_fork_first_n cu_pass_fork_first_e cu_pass_fork_first_w; do
  LITOFF=1 EXPO=1.25 SPEC=room_cu OBJ=fork FLOOR=-12.0 "$C/cu_paint11.sh" $a 2
done
for a in cu_pass_cache cu_pass_cache_open; do "$C/cu_paint11.sh" $a 1; done
for a in cu_bil_p34:1 cu_pass_periscope:2 cu_pass_marks:2 cu_pass_wire:1 cu_pass_plan:2; do
  LITOFF=1 EXPO=1.25 SPEC=room_pabs "$C/cu_paint11.sh" ${a%:*} ${a#*:}
done
for a in cu_pass_valve cu_pass_valve_dash; do LITOFF=1 EXPO=0.8 SPEC=room_cu OBJ=valve FLOOR=-12.0 "$C/cu_paint11.sh" $a 2; done
LITOFF=1 EXPO=1.35 SPEC=room_cu OBJ=tower_landing FLOOR=-9.5 "$C/cu_paint11.sh" cu_tower_landing 2
