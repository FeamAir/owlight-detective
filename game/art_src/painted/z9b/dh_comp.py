# dh_comp.py: the dollhouse close-ups. The nursery around the model from the fitted Kontext answer (rows 29-31); the
# model itself, whose rooms/furniture/doors are the puzzle, keeps the blockout exactly and gets procedural material
# (texturize.py). Cellar view: the model only.
import numpy as np, cv2, sys
P={'open':[[(625,0),(737,0),(737,160),(965,160),(1042,193),(1260,720),(370,720),(375,655),(430,400),(435,350),(435,60),(625,60)]],
   'closed':[[(652,0),(742,0),(742,190),(800,188),(1060,262),(1130,262),(1256,318),(1238,462),(1335,545),(1322,652),(940,640),(372,560),(355,395),(200,402),(470,270),(652,220)]]}
P['floor']=P['open']
for n,key in (('cu_nurs_dollhouse','closed'),('cu_nurs_dollhouse_open','open'),('cu_nurs_dollhouse_floor','floor')):
    k=cv2.imread('kc/%s_kf.png'%n).astype(np.float32); t=cv2.imread('kc/%s_tx.png'%n).astype(np.float32)
    m=np.zeros((720,1600),np.float32)
    for p in P[key]: cv2.fillPoly(m,[np.int32(p)],1,cv2.LINE_AA)
    m=cv2.GaussianBlur(cv2.dilate(m,np.ones((3,3),np.uint8)),(0,0),1.5)
    # bring the model's grade to the room's: match mean/std of the room answer around the edge band
    o=k*(1-m[...,None])+t*m[...,None]
    cv2.imwrite('final/%s.png'%n,np.clip(o,0,255).astype(np.uint8))
t=cv2.imread('kc/cu_nurs_dollhouse_cellar_tx.png'); cv2.imwrite('final/cu_nurs_dollhouse_cellar.png',t)
