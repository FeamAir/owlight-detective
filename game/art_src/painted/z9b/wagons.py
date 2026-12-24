# value sprites for cu_nurs_drawing: a wagon coloured in with wax crayon, one per sign colour (signs.yaml).
# Sprite = the wagon box of the base (78 x 72 px at 1600 x 720) + 4 px margin; transparent outside the scribble.
import numpy as np, cv2, math
cols={'owl':'#F4F1E8','key':'#D9B740','gear':'#8C8C8C','moon':'#3F5FA8','feather':'#4E8A4A','pendulum':'#A83A32','star':'#7A4C9E','wave':'#6FB2D6'}
Wd,Hd=86,80
for i,(n,hx) in enumerate(cols.items()):
    rng=np.random.default_rng(100+i)
    c=np.array([int(hx[j:j+2],16) for j in (1,3,5)],np.float32)
    ink=np.zeros((Hd*4,Wd*4),np.float32)
    # zig-zag scribble, a child's: diagonal back-and-forth strokes, slightly over the outline in places
    x=8.0; up=True
    while x<Wd-8:
        x2=x+rng.uniform(5,8)
        y0=rng.uniform(5,10); y1=Hd-rng.uniform(5,10)
        p0=(x,y1 if up else y0); p1=(x2,y0 if up else y1)
        n_=60
        for k in range(n_+1):
            t=k/n_; px=p0[0]+(p1[0]-p0[0])*t+rng.normal(0,0.4); py=p0[1]+(p1[1]-p0[1])*t
            cv2.circle(ink,(int(px*4*4),int(py*4*4)),int(2.6*4*4),rng.uniform(0.75,1.0),-1,cv2.LINE_AA,shift=2)
        x=x2; up=not up
    ink=cv2.resize(ink,(Wd,Hd),interpolation=cv2.INTER_AREA)
    tooth=np.clip(0.5+0.8*cv2.GaussianBlur(rng.normal(0,1,(Hd,Wd)).astype(np.float32),(0,0),0.8),0,1)
    a=np.clip(ink,0,1)*tooth*0.9
    rgb=c[None,None]*(1+0.05*rng.normal(0,1,(Hd,Wd)))[...,None]*0.93      # the same light as the base
    if n=='owl': rgb=rgb*0.97
    out=np.dstack([np.clip(rgb,0,255),a*255]).astype(np.uint8)
    cv2.imwrite(f'sprites/drawing_wagon_{n}.png',cv2.cvtColor(out,cv2.COLOR_RGBA2BGRA))
# preview on the base
b=cv2.imread('final/cu_nurs_drawing.png').astype(np.float32)
for k,n in enumerate(['wave','moon','feather','key','pendulum','star']):
    s=cv2.imread(f'sprites/drawing_wagon_{n}.png',cv2.IMREAD_UNCHANGED).astype(np.float32)
    cx=627.6+94.9*k; cy=(372.6+444.6)/2; x0=int(round(cx-Wd/2)); y0=int(round(cy-Hd/2))
    al=s[...,3:]/255; b[y0:y0+Hd,x0:x0+Wd]=b[y0:y0+Hd,x0:x0+Wd]*(1-al)+s[...,:3]*al
cv2.imwrite('w/wagons_prev.jpg',b[200:560,380:1220])
