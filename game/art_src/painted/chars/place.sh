#!/bin/bash
# place.sh SPRITE [pilot_install options] — install a cut (chars/SPRITE.cut.png or the given --cut) and match it;
# sprite_match's side edits to people_sprites.yaml / sprite_base.json are put back (they are not the artist's).
H="$(cd "$(dirname "$0")" && pwd)"; G="$H/../../.."; s=$1; shift
c="$H/$s.cut.png"; [ -f "$H/$s.final_in.png" ] && c="$H/$s.final_in.png"
python3 "$H/pilot_install.py" "$s" "$c" "$@" && (cd "$G" && python3 tools/sprite_match.py people --only="$s" 2>&1 | grep -m1 "$s:"; git checkout -q data/world/people_sprites.yaml art_src/painted/masks/sprite_base.json)
