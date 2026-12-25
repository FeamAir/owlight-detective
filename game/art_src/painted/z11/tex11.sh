#!/usr/bin/env bash
# tex11.sh OUTDIR NAME... — flat material photographs for the zone 11 world-space painting (as z9/tex): no scene, no
# objects, only a surface filling the frame; flux-pro v1.1, 1 MP ($0.04), logged by fal_z11.py.
set -u
D="$1"; shift
HERE="$(cd "$(dirname "$0")" && pwd)"
declare -A P=(
 [brick_a]="Realistic photograph, straight-on macro of the flat face of one old handmade clay brick, dark brown-red, weathered, pitted, small chips and sand inclusions, a little soot, the clay surface fills the whole frame edge to edge, no mortar, no edges, even soft light, texture only"
 [brick_b]="Realistic photograph, straight-on macro of the flat face of an old reclaimed cellar brick, dull ochre-brown with darker burnt patches, rough, pitted, faint white salt bloom, the clay surface fills the whole frame edge to edge, no mortar, no edges, even soft light, texture only"
 [mortar]="Realistic photograph, straight-on close-up of old crumbling lime mortar, grey-beige, sandy and coarse, small pits and grit, the mortar fills the whole frame, even soft light, texture only"
 [plaster]="Realistic photograph, straight-on view of old lime plaster on a cellar vault, grey-white, darkened by soot in patches, hairline cracks, water stains, small flakes missing, fills the whole frame, even soft light, texture only, nothing else"
 [oak]="Realistic photograph, straight-on close-up of an old worn oak board, dark brown, grain running horizontally, scuffs, worn smooth and darker where hands touched, small nicks, fills the whole frame, even soft light, texture only"
 [iron]="Realistic photograph, straight-on close-up of an old dark iron plate, black-brown patina, spots of rust, fine pitting, fills the whole frame, even soft light, texture only"
 [stone]="Realistic photograph, straight-on close-up of the smooth face of an old grey limestone slab, fine grain, faint fossils and stains, slightly worn, fills the whole frame, even soft light, texture only"
 [crust]="Realistic photograph, straight-on macro of the crust of a dark country loaf, brown, cracked, dusted with flour in places, fills the whole frame, even soft light, texture only"
 [linen]="Realistic photograph, straight-on close-up of coarse unbleached linen cloth, off-white, slightly creased, visible weave, fills the whole frame, even soft light, texture only"
 [paper]="Realistic photograph, straight-on close-up of an old sheet of yellowed paper, faint foxing and fibres, fills the whole frame, even soft light, texture only, no writing"
)
for n in "$@"; do
  python3 -c 'import json,sys; print(json.dumps({"prompt": sys.argv[1], "image_size": {"width": 1024, "height": 1024}, "num_images": 1, "output_format": "jpeg", "safety_tolerance": "2"}))' "${P[$n]}" \
    | python3 "$HERE/fal_z11.py" fal-ai/flux-pro/v1.1 "текстура $n (плоская, для росписи по геометрии, проход 2)" 0.04 "$D/$n"
done
