#!/bin/bash
# Zone 8 (first artist): the whole chain of the two new panoramas from the Kontext answers already fetched
# (ksec3/, kmus/, of/<name>/K/00.png in the work dir; no fal requests here).  chain8.sh sec|mus  (run in the work dir:
# blk_*.png blockouts, geo_*.npz from pano_geom, prot_*.npy from the value anchors)
set -e
Z=$(dirname "$0"); O=$Z/objfix8.py
V="0:0:90,45:0:90,90:0:90,135:0:90,180:0:90,225:0:90,270:0:90,315:0:90,0:-50:90,90:-50:90,180:-50:90,270:-50:90,0:-89:110"
if [ "$1" = sec ]; then
  EXCL='{"180_0_90":[[170,380,310,520]],"315_0_90":[[870,180,1024,720]]}' python3 $Z/kview8.py comp blk_sec.png ksec3 s1.png "$V" prot_sec.npy
  FLOOR_SIG=50 python3 $Z/lowfix8.py s1.png geo_sec.npz s2.png
  python3 $Z/texture8.py s2.png geo_sec.npz s2b.png
  cp s2b.png t0.png; i=0
  for a in "s_desk 0 -14 40 sec_desk,sec_calendar,sec_diary,sec_lamp 3" "s_basket 34 -30 22 sec_basket,sec_carbon 3" \
           "s_curtain 1 4 42 sec_curtain 3" "s_cab -42 -3 62 sec_cabinet 3" "s_led -105 -12 80 sec_ledgers 3" \
           "s_phone -55 0 14 sec_phone 3" "s_safe 165 -10 20 sec_safe,sec_stand 3" "s_corr -157 -6 46 sec_corrdoor 3" \
           "s_study 124 -4 32 sec_studydoor 3" "s_coat -174 -9 34 sec_life 30" "s_chair -89 -21 30 sec_life 4"; do
    set -- $a; python3 $O back t$i.png geo_sec.npz of/$1 $2 $3 $4 $5 t$((i+1)).png $6; i=$((i+1)); done
  FIT=0.99,1.01,3 python3 $O back t$i.png geo_sec.npz of/s_sched 97 0 14 sec_schedule s3.png 3
  python3 $Z/sched8.py s3.png geo_sec.npz s4.png
  MASK=geo_sec.npz:o_sec_diary MASK_K=9 python3 $Z/plain8.py s4.png sec_final.png VP-SEC-1 "356.1:-11.2:2.2:13" \
      "162.8:-9.7:1.1:0" "305.3:-1.6:0.9:0" "305.3:-2.4:0.6:5"
else
  python3 $Z/kview8.py comp blk_mus.png kmus m1.png "$V" prot_mus.npy
  python3 $Z/lowfix8.py m1.png geo_mus.npz m2.png
  python3 $Z/proc8.py m2.png blk_mus.jpg geo_mus.npz m3.png
  cp m3.png w0.png; i=0
  for a in "m_phono 0 -14 40 mus_cabinet,mus_drum,mus_horn,mus_phono,mus_selector,mus_lever,mus_speed,mus_cylbox 3" \
           "m_pianola 82 -20 50 mus_pianola,mus_roll,mus_drawer 3" "m_pianola 82 -20 50 stool 4" "m_case -85 -12 40 mus_case 3" \
           "m_door 180 -6 50 mus_door 3" "m_lamp1 -43 -12 34 mus_life 5" "m_lamp2 141 -16 44 mus_life 6" "m_stand 30 -22 34 mus_life 4"; do
    set -- $a; python3 $O back w$i.png geo_mus.npz of/$1 $2 $3 $4 $5 w$((i+1)).png $6; i=$((i+1)); done
  python3 $Z/horn8.py w$i.png geo_mus.npz m4.png
  python3 $Z/plain8.py m4.png m5.png VP-MUS-1 "352:-9.1:1.4:7"
  python3 $Z/drawer8.py m5.png geo_mus.npz mus_final.png
fi
