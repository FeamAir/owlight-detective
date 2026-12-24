# tex.py: procedural surfaces for the nursery close-ups (zone 9): faded wallpaper, paper, painted plaster, grain
import numpy as np, cv2
def noise(H,W,s,rng,oct=4):
    o=np.zeros((H,W),np.float32); a=1.0
    for i in range(oct):
        o+=a*cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),max(0.5,s/2**i)); a*=0.5
    return o/np.abs(o).max()
def wallpaper(H,W,rng,base=(150,170,172),motif=(196,170,120),step=38):
    """faded pale blue paper with a tiny staggered four-petal motif, stains, seams every ~530 px"""
    o=np.ones((H,W,3),np.float32)*np.array(base,np.float32)
    o*= (1+0.06*noise(H,W,60,rng))[...,None]
    mot=np.zeros((H,W),np.float32)
    for y in range(-step,H+step,step):
        off=(step//2) if (y//step)%2 else 0
        for x in range(-step+off,W+step,step):
            for dx,dy in ((0,-3),(3,0),(0,3),(-3,0)): cv2.circle(mot,(x+dx,y+dy),2,1,-1,cv2.LINE_AA)
            cv2.circle(mot,(x,y),1,0.6,-1,cv2.LINE_AA)
    mot=cv2.GaussianBlur(mot,(0,0),0.6)*(0.55+0.45*np.clip(noise(H,W,30,rng)+0.6,0,1))
    o=o*(1-mot[...,None]*0.5)+np.array(motif,np.float32)*mot[...,None]*0.5
    st=np.clip(noise(H,W,90,rng)-0.35,0,1)*0.25; o=o*(1-st[...,None])+np.array([150,128,92])*st[...,None]   # yellowed stains
    for x in range(int(rng.uniform(80,300)),W,530): o[:,x:x+2]*=0.9
    return o
def grain(o,rng,a=3.0): return o+rng.normal(0,a,o.shape[:2])[...,None]
def light(o,cx,cy,r,warm=(1.08,1.0,0.86),floor=0.62):
    H,W=o.shape[:2]; yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
    f=floor+(1-floor)*np.exp(-(((xx-cx)/r)**2+((yy-cy)/(r*0.8))**2))
    return o*f[...,None]*np.array(warm,np.float32)
