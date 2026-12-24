# cu_nurs_train: the blockout's top view rebuilt from pieces of the Kontext answer m2 (floorboards, plywood base,
# tin track, engine shed, felt hill with the portal, the box), every piece on the blockout's exact place:
# grid lines x 258 + k*128.75 (0.38 m), track runs [8.95,9.6] [9.95,10.55] [10.9,11.65] m -> px 258+(X-8.5)*338.8,
# sleepers every 0.06 m, rails y 381.6 / 405.4, gaps left bare. Light: the blockout's lantern pool.
import numpy as np, cv2, math
H,W=720,1600; rng=np.random.default_rng(8)
b=cv2.imread('../wt8/game/assets/cu/cu_nurs_train.jpg').astype(np.float32)
m=cv2.imread('out/cu_nurs_train_m2/fit.png').astype(np.float32)
def fit(src,w,h): return cv2.resize(src,(int(w),int(h)),interpolation=cv2.INTER_AREA if src.shape[1]>w else cv2.INTER_CUBIC)
def mtile(src,w,h):
    t=np.concatenate([src,src[:, ::-1]]*(w//(2*src.shape[1])+2),1)[:, :w]
    return np.concatenate([t,t[::-1]]*(h//(2*t.shape[0])+2),0)[:h]
# floor: the clean floorboards at the bottom of m2, mirrored to fill
# floor: straight boards along the wall (top view), colour and grain of m2's floor
fc=np.median(m[600:720].reshape(-1,3),0)
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
bw=58.0; bi=np.floor((yy+13)/bw); tone=rng.uniform(0.72,1.2,200)[bi.astype(int)%200]
gr=cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),sigmaX=30,sigmaY=0.8)
gr2=cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),sigmaX=4,sigmaY=0.6)
gr3=cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),sigmaX=120,sigmaY=6); o=fc[None,None]*(tone*(1+0.2*gr+0.08*gr2+0.15*gr3/np.abs(gr3).max()))[...,None]
fr=((yy+13)/bw)%1; seam=np.exp(-(fr*bw/1.3)**2)+np.exp(-((1-fr)*bw/1.3)**2); o*=(1-0.5*np.clip(seam,0,1))[...,None]
ends=rng.uniform(0,W,(int(H/bw)+3,3))
for i in range(ends.shape[0]):
    for e in ends[i]:
        y0_=int(i*bw-13); o[max(0,y0_):max(0,y0_+int(bw)),int(e):int(e)+2]*=0.55
# plywood base 190..1340 x 272..465
bx0,bx1,by0,by1=190,1340,272,466
ply=mtile(m[362:404,340:1340],bx1-bx0,by1-by0)
o[by0:by1,bx0:bx1]=ply
# its edge: a thin lighter cut edge and a soft shadow round it on the floor
sh=np.zeros((H,W),np.float32); sh[by0:by1,bx0:bx1]=1; shb=cv2.GaussianBlur(sh,(0,0),9)
o*=(1-0.45*np.clip(shb-sh,0,1))[...,None]
o[by1-3:by1,bx0:bx1]*=1.15; o[by0:by0+2,bx0:bx1]*=0.8
# pencil grid
for k in range(9):
    x=258+k*128.75
    for y in range(by0+2,by1-2):
        xx=int(round(x+0.6*math.sin(y/37+k)))
        o[y,xx-1:xx+1]=o[y,xx-1:xx+1]*0.78
# track: one sleeper+rail unit from m2 (top run) scaled to 0.62 vertically, laid along each run
unit=m[240:306,300:1300]                         # m2 track strip, rails at ~255/290
sx=20.33/24.7; sy=37/60.0
strip=fit(unit,unit.shape[1]*sx,unit.shape[0]*sy)            # sleepers ~20 px apart, 41 px tall
mask_strip=np.ones(strip.shape[:2],np.float32)
# keep only sleepers and rails (the plywood between stays the base's): dark or metallic pixels
Ls=strip.mean(2); pl=np.median(ply.mean(2))
keep=np.clip((np.abs(Ls-pl)-12)/18,0,1)
cy=393.5; ty0=int(round(cy-strip.shape[0]/2))
def X(xw): return 258+(xw-8.5)*338.8
for s0,s1 in [[8.95,9.6],[9.95,10.55],[10.9,11.65]]:
    x0,x1=int(round(X(s0))),int(round(X(s1)))
    n=x1-x0; seg=strip[:, :n]; kp=keep[:, :n].copy()
    kp[:, :2]*=0.5; kp[:, -2:]*=0.5
    reg=o[ty0:ty0+seg.shape[0],x0:x1]
    # sleeper shadows
    shd=cv2.GaussianBlur(np.roll(np.roll(kp,3,0),2,1),(0,0),2.0)
    reg=reg*(1-0.35*shd[...,None]); reg=reg*(1-kp[...,None])+seg*kp[...,None]
    o[ty0:ty0+seg.shape[0],x0:x1]=reg
    # rail ends: a bright cut face, so the gap's shape reads (the spec: gaps by the ends of the rails)
    for ry in (381.6,405.4):
        for xe in (x0,x1-1):
            o[int(ry)-1:int(ry)+2,xe]=np.array([200,205,210],np.float32)
# engine shed: m2 x 5..322, y 332..535 -> 122..378 x 326..470
shed=fit(m[332:535,5:322],378-122,470-326)
ms=np.zeros((H,W),np.float32); ms[326:470,122:378]=1; ms=cv2.GaussianBlur(ms,(0,0),1.0)
shs=cv2.GaussianBlur(np.roll(np.roll(ms,10,0),8,1),(0,0),10)*(1-ms); o*=(1-0.5*shs)[...,None]
big=np.zeros_like(o); big[326:470,122:378]=shed; o=o*(1-ms[...,None])+big*ms[...,None]
# felt hill and tin portal on the blockout's shapes: green = felt (m2's felt texture), pale = the portal's tin
hm=((b[...,1]>b[...,0]+30)&(b[...,1]>b[...,2]-12)).astype(np.float32); hm[:, :1340]=0
hm=cv2.GaussianBlur(cv2.morphologyEx(hm,cv2.MORPH_CLOSE,np.ones((7,7),np.uint8)),(0,0),1.2)
felt=mtile(m[385:470,1470:1570],W,H)
Lb_=cv2.GaussianBlur(b.mean(2),(0,0),3); shade=np.clip(Lb_/np.median(Lb_[hm>0.5]),0.5,1.4)
shh=cv2.GaussianBlur(np.roll(np.roll(hm,10,0),8,1),(0,0),10)*(1-hm); o*=(1-0.45*shh)[...,None]
o=o*(1-hm[...,None])+(felt*shade[...,None])*hm[...,None]
# tin portal (blockout: plate 1303..1379 x 357..471, opening 1309..1349 x 379..446), seen from above
tin=np.array([118,132,142],np.float32)*(1+0.05*gr2)[...,None]
spt=cv2.GaussianBlur(np.zeros((H,W),np.float32),(0,0),1)
o[366:480,1312:1388]*=0.6                                          # its shadow
o[357:471,1303:1379]=tin[357:471,1303:1379]
o[357:360,1303:1379]*=1.25; o[468:471,1303:1379]*=0.7; o[357:471,1376:1379]*=0.75
for (ry,rx) in ((364,1310),(364,1372),(463,1310),(463,1372)): cv2.circle(o,(rx,ry),2,(80,88,94),-1,cv2.LINE_AA)
op=np.zeros((H,W),np.float32); cv2.rectangle(op,(1309,379),(1349,446),1,-1); op=cv2.GaussianBlur(op,(0,0),1.2)
inner=np.array([10,10,12],np.float32)+np.clip((1349-xx)/40,0,1)[...,None]*14
o=o*(1-op[...,None])+inner*op[...,None]
# the box of spare rails: m2 x 650..865, y 45..165 -> 772..898 x 137..213; its rails painted out, the blockout's three put in
bxm=m[45:166,650:866].copy()
ip=np.zeros(bxm.shape[:2],np.uint8); ip[22:112,25:190]=255
inner=cv2.inpaint(np.clip(bxm,0,255).astype(np.uint8),ip,7,cv2.INPAINT_TELEA).astype(np.float32)
inner[22:112,25:190]=mtile(bxm[28:44,30:60],165,90)*0.95        # the box floor: plain boards
box=fit(inner,126,76)
o[137:213,772:898]=box
bcx,bcy=835,175
for k,ang in enumerate((0,15,30)):
    cx=bcx+(-0.08+k*0.08)*338.8; a=math.radians(ang)
    dx,dy=math.sin(a)*25.4,math.cos(a)*25.4
    for off in (-1.2,1.2):
        p0=(cx-dx+off,bcy-dy); p1=(cx+dx+off,bcy+dy)
        cv2.line(o,(int(p0[0]*8),int(p0[1]*8)),(int(p1[0]*8),int(p1[1]*8)),(150,154,158),2,cv2.LINE_AA,shift=3)
    cv2.line(o,(int((cx-dx+3)*8),int((bcy-dy+2)*8)),(int((cx+dx+3)*8),int((bcy+dy+2)*8)),(30,30,34),1,cv2.LINE_AA,shift=3)
# the pale object at the far left of the frame (blockout): keep its shape, as painted wood
lm=(b.mean(2)>150).astype(np.float32); lm[:, 40:]=0; lm=cv2.GaussianBlur(lm,(0,0),1)
o=o*(1-lm[...,None])+(np.array([120,150,170],np.float32)*(1+0.05*rng.normal(0,1,(H,W)))[...,None])*lm[...,None]
# lantern pool from the blockout
Lb=cv2.GaussianBlur(b.mean(2),(0,0),45); f=np.clip(Lb/np.percentile(Lb,70),0.55,1.25)**0.7
o=o*f[...,None]*0.95
o=o*(1+0.05*cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),25))[...,None]
o=o+rng.normal(0,2.0,(H,W))[...,None]
cv2.imwrite('final/cu_nurs_train.png',np.clip(o,0,255).astype(np.uint8))
