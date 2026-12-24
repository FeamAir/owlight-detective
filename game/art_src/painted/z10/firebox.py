# firebox.py: cu_boil_firebox on the blockout itself (both Kontext answers, rows 28 and 41, moved the camera): every
# part keeps its blockout outline and light, and gets its material — red brick wall, a brick plinth with a worn
# plastered top, the black cast iron drum with riveted bands, the iron firebox door lit by the fire, a brass latch,
# the fire's line under the door, the ash pan in front.
import numpy as np, cv2, sys
sys.path.insert(0,'../wt8/game/art_src/painted/z10'); from brick import brickwall
B=cv2.imread('blk/cu_boil_firebox.jpg').astype(np.float32); H,W=720,1600; rng=np.random.default_rng(12)
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
L=B.mean(2); hsv=cv2.cvtColor(B.astype(np.uint8),cv2.COLOR_BGR2HSV).astype(np.float32)
def nz(s): n=cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),s); return n/(np.abs(n).max()+1e-6)
def poly(p): m=np.zeros((H,W),np.float32); cv2.fillPoly(m,[np.int32(p)],1,cv2.LINE_AA); return m
door=poly([(605,195),(1013,198),(1000,531),(618,500)])
latch=poly([(899,257),(985,259),(983,294),(899,291)])
glow=poly([(640,497),(975,526),(975,532),(640,503)])
drum=poly([(540,0),(1240,0),(1243,60),(1205,350),(1190,480),(1150,540),(985,556),(770,548),(615,520),(570,470),(560,350),(535,60)])
plinth=(yy>np.interp(xx,[0,178,560,1205,1600],[470,495,350,385,560])).astype(np.float32); plinth=cv2.GaussianBlur(plinth,(0,0),1)*(1-drum)
pan=poly([(600,640),(1020,690),(1018,720),(600,720)])
wall=np.clip(1-drum-plinth-pan,0,1)
lit=lambda m: (L/np.maximum(np.median(L[m>0.5]),1))[...,None]
o=np.zeros((H,W,3),np.float32)
bw=brickwall(H,W,(52,66,128),bw=210,bh=70,m=9,seed=7)
o+=bw*np.clip(lit(wall),0.25,2.5)*0.9*wall[...,None]
pb=brickwall(H,W,(58,74,140),bw=150,bh=50,m=7,seed=8,y0=20)
top=(yy<np.interp(xx,[178,560,1205,1600],[495,350,385,570])+60).astype(np.float32)         # the plinth's top face: plastered
plaster=np.full((H,W,3),[38,48,88],np.float32)*(1+0.14*nz(1.2)[...,None]+0.18*nz(12)[...,None])*(1-0.35*np.clip(nz(30),0,1))[...,None]   # sooty brick-red
pl=plaster*(1+0.06*nz(40)[...,None])   # the plinth's worn top, lit by the fire (blockout light)
o+=pl*np.clip(lit(plinth),0.3,2.5)*plinth[...,None]
iron=np.full((H,W,3),[30,30,32],np.float32)*(1+0.25*nz(1.0)[...,None]+0.2*nz(14)[...,None])
band=((L>np.percentile(L[drum>0.5],80))&(drum>0.5)&(door<0.5)).astype(np.float32)
dr=iron*np.clip(lit(drum),0.3,3.0)
dr+=band[...,None]*np.array([30,30,30],np.float32)
for by,x0,x1 in ((45,545,1240),(380,560,1205)):
    for x in np.arange(x0+20,x1-10,38):
        cv2.circle(dr,(int(x),int(by+8*np.sin((x-x0)/(x1-x0)*np.pi))),4,(70,70,72),-1,cv2.LINE_AA)
o+=dr*(drum*(1-door))[...,None]
dd=np.full((H,W,3),[34,34,36],np.float32)*(1+0.2*nz(1.0)[...,None])
dd=dd*np.clip(lit(door)*1.4,0.5,3)+np.array([10,40,110],np.float32)*np.clip((yy-300)/230,0,1)[...,None]   # the fire's warmth low on the door
fr=cv2.morphologyEx(door,cv2.MORPH_GRADIENT,np.ones((7,7),np.uint8)); dd+=fr[...,None]*25
o=o*(1-door[...,None])+dd*door[...,None]
o=o*(1-latch[...,None])+(np.array([40,110,170],np.float32)*(1+0.2*nz(0.8)[...,None]))*latch[...,None]
o=o*(1-glow[...,None])+np.array([120,220,255],np.float32)*glow[...,None]
gl=cv2.GaussianBlur(glow,(0,0),26); o=o+gl[...,None]*np.array([20,90,230],np.float32)
o=o*(1-pan[...,None])+iron*np.clip(lit(pan),0.3,2)*pan[...,None]
o=o+rng.normal(0,2.2,(H,W))[...,None]
cv2.imwrite('kc/boil_firebox_b.png',np.clip(o,0,255).astype(np.uint8))
