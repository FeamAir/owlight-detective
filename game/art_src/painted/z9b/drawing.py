# cu_nurs_drawing: crayon drawing pinned to the nursery wallpaper. Geometry exactly the blockout's
# (blockout_zone9.gd _drawing: paper 0.46 x 0.32 m = 753 x 523 px at 1637 px/m, centre 799.5,359.5);
# wallpaper = the frieze close-up's wallpaper (same wall, from the Kontext answer), scaled x1.35 (1637 vs 1212 px/m).
# Wagons: six crayon outlines without colour (the colours are the values layer at nurs_drawing_car_1..6).
import numpy as np, cv2, math
from tex import noise
rng=np.random.default_rng(12); H,W=720,1600; PX=1637.0; C=(799.5,359.5)
def P(x,y): return (C[0]+x*PX, C[1]-y*PX)
fr=cv2.imread('final/cu_nurs_frieze2.png').astype(np.float32)
wp=fr[:, :470]; wp=cv2.resize(wp,None,fx=1.35,fy=1.35,interpolation=cv2.INTER_CUBIC)[:H]
tile=np.concatenate([wp,wp[:, ::-1]]*3,1)[:, :W]
o=tile.copy()
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
# paper
x0,y0=P(-0.23,0.16); x1,y1=P(0.23,-0.16)
pm=np.zeros((H,W),np.float32)
# slightly uneven: bottom corners lift a little, edges not perfectly straight
quad=np.float32([[x0,y0],[x1,y0],[x1+3,y1+2],[x0-2,y1+3]])
cv2.fillPoly(pm,[np.int32(quad)],1,cv2.LINE_AA)
pm=cv2.GaussianBlur(pm,(0,0),0.7)
sh=cv2.GaussianBlur(np.roll(np.roll(pm,7,0),5,1),(0,0),7)*(1-pm)
o*=(1-0.38*sh)[...,None]
paper=np.array([226,222,206],np.float32)[::-1]                        # BGR of a yellowed cartridge paper
fib=cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),0.7)
wav=noise(H,W,140,rng); cur=np.clip((yy-y0)/(y1-y0),0,1)
pt=paper[None,None]*(1+0.018*fib+0.035*wav)[...,None]
pt*= (1-0.05*cur**3)[...,None]                                        # lower edge falls away from the wall a little
st=np.clip(noise(H,W,60,rng)-0.45,0,1)*0.12; pt=pt*(1-st[...,None])+np.array([150,178,196],np.float32)*st[...,None]  # foxing
o=o*(1-pm[...,None])+pt*pm[...,None]
# crayon: strokes with a waxy broken edge where the paper tooth shows through
tooth=np.clip(0.55+0.7*cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),0.9),0,1)
ink=np.zeros((H,W),np.float32)
def stroke(p0,p1,w,wob=0.9,pres=0.9):
    n=max(2,int(math.hypot(p1[0]-p0[0],p1[1]-p0[1])/1.2)); ph=rng.uniform(0,6)
    for i in range(n+1):
        t=i/n; x=p0[0]+(p1[0]-p0[0])*t; y=p0[1]+(p1[1]-p0[1])*t
        nx,ny=-(p1[1]-p0[1]),(p1[0]-p0[0]); L=math.hypot(nx,ny)+1e-6
        off=wob*math.sin(t*3+ph)+rng.normal(0,0.3)
        cv2.circle(ink,(int(round((x+nx/L*off)*4)),int(round((y+ny/L*off)*4))),int(w*4*1.0),pres*rng.uniform(0.8,1.0),-1,cv2.LINE_AA,shift=2)
def rect(xa,ya,xb,yb,w=2.2):
    for (a,b) in (((xa,ya),(xb,ya)),((xb,ya),(xb,yb)),((xb,yb),(xa,yb)),((xa,yb),(xa,ya))):
        stroke((a[0]+rng.normal(0,1),a[1]+rng.normal(0,1)),(b[0]+rng.normal(0,1),b[1]+rng.normal(0,1)),w)
def hatch(xa,ya,xb,yb,step=7):
    for k in np.arange(-(yb-ya),(xb-xa),step):
        pa=(xa+k,yb); pb=(xa+k+(yb-ya),ya)
        # clip to the box
        t0=max(0,(xa-pa[0])/(pb[0]-pa[0])); t1=min(1,(xb-pa[0])/(pb[0]-pa[0]))
        if t1<=t0: continue
        q0=(pa[0]+(pb[0]-pa[0])*t0,pa[1]+(pb[1]-pa[1])*t0); q1=(pa[0]+(pb[0]-pa[0])*t1,pa[1]+(pb[1]-pa[1])*t1)
        stroke(q0,q1,1.6,0.6,0.75)
# engine 0.07 x 0.05 at (-0.17,-0.02); chimney 0.015 x 0.04 at (-0.19,0.03)
ea=P(-0.205,0.005); eb=P(-0.135,-0.045); rect(ea[0],ea[1],eb[0],eb[1],2.6); hatch(ea[0],ea[1],eb[0],eb[1],6)
ca=P(-0.1975,0.05); cb=P(-0.1825,0.01); rect(ca[0],ca[1],cb[0],cb[1],2.2); hatch(ca[0],ca[1],cb[0],cb[1],5)
for wx in (-0.19,-0.15):                                             # engine wheels (no colour, no values)
    c=P(wx,-0.05); cv2.circle(ink,(int(c[0]*4),int(c[1]*4)),int(9*4),0.85,2,cv2.LINE_AA,shift=2)
# the line under the train
la=P(-0.21,-0.075); lb=P(0.21,-0.075); stroke(la,lb,2.6,1.6)
# six wagon outlines (top/bottom of the blockout's outline as a closed crayon box), couplings, wheels
for k in range(6):
    cx=-0.105+k*0.058
    a=P(cx-0.024,-0.008); b=P(cx+0.024,-0.052); rect(a[0],a[1],b[0],b[1],2.0)
    for wx in (cx-0.013,cx+0.013):
        c=P(wx,-0.059); cv2.circle(ink,(int(c[0]*4),int(c[1]*4)),int(6*4),0.8,2,cv2.LINE_AA,shift=2)
    if k<6:
        q0=P(cx-0.034 if k else -0.135,-0.03); q1=P(cx-0.024,-0.03); stroke(q0,q1,1.6,0.3)
ink=np.clip(ink,0,1)*tooth*pm
crayon=np.array([38,36,40],np.float32)
o=o*(1-0.92*ink[...,None])+crayon*0.92*ink[...,None]
o=o+ (ink*(np.clip(fib,0,2))*6)[...,None]                            # waxy sheen
# pins (0.012 m heads) at (+-0.17, 0.13)
for px in (-0.17,0.17):
    c=P(px,0.13); r=11
    s=np.exp(-(((xx-c[0]-5)**2+(yy-c[1]-6)**2)/(2*7**2))); o*=(1-0.45*s)[...,None]
    d=np.sqrt((xx-c[0])**2+(yy-c[1])**2); a=np.clip(r-d+0.5,0,1)
    shade=np.clip(1.15-0.55*((xx-c[0]+4)**2+(yy-c[1]+4)**2)/r**2,0.45,1.2)
    o=o*(1-a[...,None])+(np.array([40,48,170],np.float32)*shade[...,None])*a[...,None]
    hl=np.exp(-(((xx-c[0]+4)**2+(yy-c[1]+4)**2)/(2*2.2**2))); o=o+(hl*120*a)[...,None]
# light: lantern close by, even and warm
f=0.93+0.1*np.exp(-(((xx-760)/900)**2+((yy-320)/600)**2)); o=o*f[...,None]*np.array([0.96,0.99,1.03])
o=o+rng.normal(0,2.2,(H,W))[...,None]
cv2.imwrite('final/cu_nurs_drawing.png',np.clip(o,0,255).astype(np.uint8))
