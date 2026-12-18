set -e
O=wt/game/art_src/painted/z7/objfix7.py; G=geo_arch.npz; IN=$1; OUT=$2
python3 $O back $IN $G of/a_stove -121 -8 28 arch_stove,arch_invoice_folder c1.png 3 >/dev/null
python3 $O back c1.png $G of/a_chest -96 -15 26 arch_chest,arch_chest_plate c2.png 3 >/dev/null
python3 $O back c2.png $G of/a_photos 96 -15 18 arch_photos c3.png 3 >/dev/null
python3 $O back c3.png $G of/a_board 2 -10 26 arch_board c4.png 2 >/dev/null
python3 $O back c4.png $G of/a_sh1 -150 -5 60 shelves c5.png 2 >/dev/null
python3 $O back c5.png $G of/a_sh3 65 -4 60 shelves c6.png 2 >/dev/null
python3 $O back c6.png $G of/a_sh2 -112 -3 40 shelves c7.png 2 >/dev/null
python3 wt/game/art_src/painted/z7/archfix7.py c7.png ref_arch.jpg $G c8.png
SHELVES_ONLY=1 python3 wt/game/art_src/painted/z7/kneeblend7.py c8.png rich_arch2.png $G $OUT >/dev/null
