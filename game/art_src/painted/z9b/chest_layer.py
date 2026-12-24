# chest_open @ cu_nurs_chest (rect x 57, y 0, 1543 x 668): the lid swung back (~100°) standing behind the chest,
# the chest's dark inside with its rim, the empty navy velvet bed where the feather lay (blockout: box c+(0.3,…)).
# Places from the blockout layer; wood from the painted lid of the base.
import numpy as np, cv2, subprocess
base=cv2.imread('final/cu_nurs_chest.png').astype(np.float32)
blk=cv2.imdecode(np.frombuffer(subprocess.run(['git','-C','../wt8','show','507b00d:game/assets/patches/chest_open_at_cu_nurs_chest.png'],capture_output=True).stdout,np.uint8),cv2.IMREAD_UNCHANGED).astype(np.float32)
H,W=720,1600; X0,Y0,LW,LH=57,0,1543,668; rng=np.random.default_rng(6)
o=np.zeros((H,W,3),np.float32); a=np.zeros((H,W),np.float32)
def put(img,m,soft=0.8):
    global o,a
    m=cv2.GaussianBlur(m.astype(np.float32),(0,0),soft); o=o*(1-m[...,None])+img*m[...,None]; a=np.maximum(a,m)
def hw(src,ps,pd): return cv2.warpPerspective(src,cv2.getPerspectiveTransform(np.float32(ps),np.float32(pd)),(W,H),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REFLECT)
lidtex=base[330:540,470:1130]                       # the lid's painted walnut (between the posts and the front edge)
# 1) the lid standing up behind: inner face, slightly narrower at the top (it leans back 10°), thickness on the sides
pan=[(383,-30),(1211,-30),(1226,312),(368,312)]
lw=hw(lidtex,[(0,0),(660,0),(660,210),(0,210)],pan)
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
lw=lw*(0.62+0.18*np.clip(yy/312,0,1))[...,None]     # the inner face is turned a little from the lantern
pm=np.zeros((H,W),np.float32); cv2.fillPoly(pm,[np.int32(pan)],1,cv2.LINE_AA); put(lw,pm)
for xs in ((368,383),(1211,1226)):                 # the lid's edges, end grain
    em=np.zeros((H,W),np.float32); cv2.fillPoly(em,[np.int32([(xs[0],312),(xs[0]+6,-30),(xs[1]+6,-30),(xs[1],312)])],1,cv2.LINE_AA)
    put(np.zeros_like(o)+np.median(lidtex.reshape(-1,3),0)*0.55,em,0.6)
# brass hinges at the bottom of the lid
for hx in (520,1075):
    hm=np.zeros((H,W),np.float32); cv2.rectangle(hm,(hx-28,296),(hx+28,316),1,-1)
    put(np.zeros_like(o)+np.array([48,98,128],np.float32)*(1+0.15*np.sin(xx/3))[...,None],hm,0.6)
# 2) the inside: a dark well seen from above, the inner back and side walls, the rim round it
rim_out=[(387,304),(1207,304),(1340,567),(253,567)]
rim_in=[(405,318),(1189,318),(1310,552),(283,552)]
rm=np.zeros((H,W),np.float32); cv2.fillPoly(rm,[np.int32(rim_out)],1,cv2.LINE_AA)
rim=hw(lidtex,[(0,0),(660,0),(660,210),(0,210)],rim_out)*1.05
put(rim,rm)
wm=np.zeros((H,W),np.float32); cv2.fillPoly(wm,[np.int32(rim_in)],1,cv2.LINE_AA)
# floor of the well (dark), the inner back wall (vertical, lit by the lantern in front), the inner side walls
inner=np.zeros_like(o)+np.array([16,22,30],np.float32)
inner=inner*(1+0.35*np.clip((yy-385)/170,0,1))[...,None]
inner=inner+(cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),sigmaX=14,sigmaY=1)*3)[...,None]
put(inner,wm,1.0)
bwq=[(405,318),(1189,318),(1176,384),(418,384)]
bwm=np.zeros((H,W),np.float32); cv2.fillPoly(bwm,[np.int32(bwq)],1,cv2.LINE_AA)
bwall=hw(lidtex,[(0,0),(660,0),(660,60),(0,60)],bwq)*0.55
put(bwall,bwm,0.8)
for q in ([(405,318),(418,384),(318,552),(283,552)],[(1189,318),(1176,384),(1276,552),(1310,552)]):
    sm=np.zeros((H,W),np.float32); cv2.fillPoly(sm,[np.int32(q)],1,cv2.LINE_AA)
    put(hw(lidtex,[(0,0),(660,0),(660,210),(0,210)],[q[0],q[1],q[2],q[3]])*0.35,sm,0.8)
# the floor's join with the back wall: a dark crease
cr=np.zeros((H,W),np.float32); cv2.line(cr,(418,385),(1176,385),1,3,cv2.LINE_AA); cr=cv2.GaussianBlur(cr,(0,0),2)
o=o*(1-0.5*cr[...,None]*wm[...,None])
# 3) the empty velvet bed (navy), a feather-shaped dent in it
vb=[(904,393),(1140,393),(1152,480),(896,480)]
vm=np.zeros((H,W),np.float32); cv2.fillPoly(vm,[np.int32(vb)],1,cv2.LINE_AA)
vel=np.array([40,27,24],np.float32)*(1+0.12*cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),1.2))[...,None]
dent=np.zeros((H,W),np.float32); cv2.ellipse(dent,(1022,437),(92,13),-8,0,360,1,-1,cv2.LINE_AA); dent=cv2.GaussianBlur(dent,(0,0),4)
vel=vel*(1-0.45*dent[...,None])
put(vel,vm,0.8)
# shadow of the lid on the wall behind (to the upper right)
sh=cv2.GaussianBlur(np.roll(np.roll(pm,-8,0),26,1),(0,0),18)*(1-a)*0.5
lay=np.dstack([np.clip(o,0,255),np.clip(np.maximum(a,sh),0,1)*255]); lay[...,:3]=np.where((a<0.01)[...,None],0,lay[...,:3])
lay[...,:3]+=rng.normal(0,1.8,(H,W))[...,None]*(a[...,None]>0)
crop=np.clip(lay[Y0:Y0+LH,X0:X0+LW],0,255).astype(np.uint8)
cv2.imwrite('final/chest_open_at_cu_nurs_chest.png',crop)
al=crop[...,3:].astype(np.float32)/255; c=base.copy(); c[Y0:Y0+LH,X0:X0+LW]=c[Y0:Y0+LH,X0:X0+LW]*(1-al)+crop[...,:3]*al
cv2.imwrite('w/co2.jpg',cv2.resize(c,(1200,540)))
