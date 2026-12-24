# frieze.py: cu_nurs_frieze — the sign rose painted on the nursery wall (geometry of the blockout frame; the dots' colours
# from data/world/signs.yaml, N at the top, clockwise; the signs and numbers themselves are the engine's)
import numpy as np, cv2, math
from PIL import Image
from tex import noise, wallpaper, grain, light
rng=np.random.default_rng(9)
H,W=720,1600; cx,cy=800,359
o=wallpaper(H,W,rng)
yy,xx=np.mgrid[0:H,0:W].astype(np.float32); d=np.sqrt((xx-cx)**2+(yy-cy)**2); th=np.arctan2(yy-cy,xx-cx)
R_OUT,R_IN=303,284
# painted plaster disc: ochre, brushy, a few cracks; the rim a darker band
brush=cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),sigmaX=9,sigmaY=2)
disc=np.array([196,150,72],np.float32)*(1+0.07*brush+0.05*noise(H,W,40,rng))[...,None]
rim=np.array([128,82,40],np.float32)*(1+0.08*brush)[...,None]
a_disc=np.clip(R_IN-d+0.5,0,1); a_rim=np.clip(R_OUT-d+0.5,0,1)*(1-a_disc)
o=o*(1-a_rim[...,None])+rim*a_rim[...,None]
o=o*(1-a_disc[...,None])+disc*a_disc[...,None]
# a fine darker line inside the rim
ln=np.exp(-((d-(R_IN-10))/1.2)**2)*a_disc; o=o*(1-0.35*ln[...,None])
# cracks
cr=np.zeros((H,W),np.float32)
for _ in range(9):
    p=np.array([cx,cy])+rng.uniform(-260,260,2); pts=[p]
    for _ in range(int(rng.uniform(4,9))): p=p+rng.normal(0,9,2)+np.array([rng.uniform(-6,6),rng.uniform(-6,6)]); pts.append(p)
    cv2.polylines(cr,[np.array(pts,np.int32)],False,1,1,cv2.LINE_AA)
o=o*(1-0.25*cr*a_disc)[...,None]
# the compass star: four long arms, four short diagonals, a round boss
star=np.zeros((H,W),np.float32); C=(140,84,40)
for k in range(4):
    t=math.radians(90*k); cv2.line(star,(int(cx+70*math.cos(t)),int(cy+70*math.sin(t))),(int(cx+165*math.cos(t)),int(cy+165*math.sin(t))),1,5,cv2.LINE_AA)
    t2=t+math.radians(45); cv2.line(star,(int(cx+62*math.cos(t2)),int(cy+62*math.sin(t2))),(int(cx+118*math.cos(t2)),int(cy+118*math.sin(t2))),1,5,cv2.LINE_AA)
star=cv2.GaussianBlur(star,(0,0),0.7)
o=o*(1-star[...,None])+np.array(C,np.float32)*(1+0.1*brush)[...,None]*star[...,None]
bo=np.clip(56-d+0.5,0,1); o=o*(1-bo[...,None])+np.array([176,104,46],np.float32)*(1+0.06*brush)[...,None]*bo[...,None]
br=np.exp(-((d-56)/1.5)**2); o=o*(1-0.4*br[...,None])
# the eight coloured dots (signs.yaml: owl N … wave NW)
cols=['#F4F1E8','#D9B740','#8C8C8C','#3F5FA8','#4E8A4A','#A83A32','#7A4C9E','#6FB2D6']
for k,hx in enumerate(cols):
    c=np.array([int(hx[i:i+2],16) for i in (1,3,5)],np.float32)
    t=math.radians(-90+45*k); px,py=cx+252*math.cos(t),cy+252*math.sin(t)
    dd=np.sqrt((xx-px)**2+(yy-py)**2); a=np.clip(19-dd+0.5,0,1)
    sh=0.92+0.1*np.clip(-(yy-py)/19,-1,1)                     # painted, slightly lit from above
    o=o*(1-a[...,None])+(c*sh[...,None]*(1+0.04*brush)[...,None])*a[...,None]
    e=np.exp(-((dd-19)/1.1)**2); o=o*(1-0.3*e[...,None])
# relief: paint edges catch the light from the upper left; chipped rim; dust specks
Lm=np.clip(a_rim+a_disc,0,1); gy,gx=np.gradient(cv2.GaussianBlur(Lm+0.6*star+0.5*bo,(0,0),1.5))
o=o*(1+(-gx-gy)[...,None]*1.6)
chip=(np.clip(noise(H,W,3,rng)-0.55,0,1)*8).clip(0,1)*np.exp(-((d-R_OUT+6)/6)**2)
o=o*(1-chip[...,None])+wallpaper(H,W,np.random.default_rng(9))*chip[...,None]
sp=(rng.random((H,W))>0.9993).astype(np.float32); sp=cv2.GaussianBlur(cv2.dilate(sp,np.ones((2,2))),(0,0),0.7)
o=o*(1-0.35*sp[...,None])
# dust and the lantern standing close: an even warm light, a little brighter at the centre
o=light(o,cx-220,cy+40,760,floor=0.55)
o=o*0.86
o=grain(o,rng,2.6)
Image.fromarray(np.clip(o,0,255).astype(np.uint8)).save('final/cu_nurs_frieze.png')
