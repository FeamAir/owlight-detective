# carbon.py: carbon_on_desk on cu_sec_desk: the crumpled carbon sheet from the basket lies on the paper stack under the lamp
import numpy as np, cv2
from PIL import Image
rng=np.random.default_rng(91)
def sheet(a,quad,keep=None,s=1.0):
    H,W=a.shape[:2]; o=a.copy()
    m=np.zeros((H,W),np.float32); cv2.fillPoly(m,[np.array(quad,np.int32)],1,cv2.LINE_AA)
    yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
    f=cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),9*s); f=f/np.abs(f).max()
    base=np.array([22,24,38],np.float32)
    col=base*(0.9+0.25*f+0.2*np.clip((xx-quad[0][0])/120,0,1))[...,None]
    # a few creases from being crumpled: thin lit lines with a dark side
    xs=[q[0] for q in quad]; ys=[q[1] for q in quad]
    cr=np.zeros((H,W),np.float32); dk=np.zeros((H,W),np.float32)
    for _ in range(5):
        p=(int(rng.uniform(min(xs),max(xs))),int(rng.uniform(min(ys),max(ys)))); ang=rng.uniform(-0.6,0.6)+np.pi*rng.integers(0,2)*0.5
        L=rng.uniform(20,50); q=(int(p[0]+L*np.cos(ang)),int(p[1]+L*np.sin(ang)*0.5))
        cv2.line(cr,p,q,1,1,cv2.LINE_AA); cv2.line(dk,(p[0],p[1]+1),(q[0],q[1]+1),1,1,cv2.LINE_AA)
    col=col*(1-0.35*dk)[...,None]+cr[...,None]*np.array([70,72,90])
    # a glossy sheen from the lamp on the right
    col=col+np.exp(-((xx-quad[2][0]+15)/22)**2)[...,None]*np.array([18,18,24])
    sh=cv2.GaussianBlur(np.roll(np.roll(m,int(2*s),0),int(3*s),1),(0,0),2*s)*0.35
    o=o*(1-sh[...,None])
    o=o*(1-m[...,None])+col*m[...,None]
    mm=np.maximum(m,sh)
    if keep is not None: o=o*(1-keep[...,None])+a*keep[...,None]; mm=mm*(1-keep)
    return np.clip(o,0,255),mm
if __name__=='__main__':
    a=np.asarray(Image.open('../wt8/game/assets/cu/cu_sec_desk.jpg').convert('RGB')).astype(np.float32)
    stone=np.zeros(a.shape[:2],np.float32); cv2.ellipse(stone,(1040,401),(41,24),0,0,360,1,-1,cv2.LINE_AA)
    o,m=sheet(a,[(1048,440),(1118,416),(1162,434),(1090,455),(1080,466),(1068,457)],keep=stone)
    x0,y0,w,h=int(round(0.5687*1600)),int(round(0.4792*720)),312,141
    al=cv2.GaussianBlur(np.clip(m,0,1),(0,0),0.5)
    Image.fromarray(np.clip(np.dstack([o,al*255])[y0:y0+h,x0:x0+w],0,255).astype(np.uint8),'RGBA').save('lay/carbon_on_desk_at_cu_sec_desk.png',optimize=True)
    c=a*(1-al[...,None])+o*al[...,None]
    Image.fromarray(c.astype(np.uint8)).crop((880,320,1260,520)).resize((760,400)).save('w/carbon_chk.png')
