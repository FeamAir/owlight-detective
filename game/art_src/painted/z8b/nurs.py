# nurs.py: the nursery door unlocked: the leaf stands a little ajar at its latch edge (a dark gap into the unlit room),
# and the iron key with a ring bow is left in the lock
import numpy as np, cv2
from PIL import Image
rng=np.random.default_rng(51)
def paint(a,gap,top,bot,hole,s):
    """gap=(x0,x1) the gap at the latch edge; hole=(x,y) the keyhole; s=scale of the key"""
    o=a.copy(); H,W=a.shape[:2]; ch=np.zeros((H,W),np.float32)
    x0,x1=gap; yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
    g=((xx>=x0)&(xx<x1)&(yy>=top)&(yy<bot)).astype(np.float32)
    g=cv2.GaussianBlur(g,(0,0),0.6+0.5*s)
    dark=np.array([17,11,8],np.float32)+rng.normal(0,1.0,(H,W,1))
    o=o*(1-g[...,None])+dark*g[...,None]; ch=np.maximum(ch,g)
    # the leaf's edge, a lit strip, as it turns in
    e=((xx>=x0-3*s)&(xx<x0)&(yy>=top)&(yy<bot)).astype(np.float32)
    o=o*(1-e[...,None])+(o*1.35+8)*e[...,None]; ch=np.maximum(ch,e)
    # a shadow wedge on the floor in front of the gap
    fw=np.zeros((H,W),np.float32)
    cv2.fillPoly(fw,[np.array([[x0,bot],[x1,bot],[x1+14*s,bot+10*s],[x0-4*s,bot+10*s]],np.int32)],1,cv2.LINE_AA)
    fw=cv2.GaussianBlur(fw,(0,0),2*s)*0.6
    o=o*(1-fw[...,None]); ch=np.maximum(ch,fw)
    # the key: a short shank out of the keyhole, a ring bow hanging below it
    hx,hy=hole; k=np.zeros((H,W,3),np.float32); km=np.zeros((H,W),np.float32)
    cv2.line(km,(hx,hy),(hx,int(hy+9*s)),1,max(2,int(3*s)),cv2.LINE_AA)
    cv2.circle(km,(hx,int(hy+9*s+7*s)),int(7*s),1,max(2,int(2.6*s)),cv2.LINE_AA)
    k[:]=np.array([46,42,38])
    hl=np.zeros((H,W),np.float32); cv2.ellipse(hl,(hx,int(hy+16*s)),(int(7*s),int(7*s)),0,200,290,1,max(1,int(1.2*s)),cv2.LINE_AA)
    k=k+hl[...,None]*np.array([80,66,46])
    sh=cv2.GaussianBlur(np.roll(np.roll(km,int(2*s),0),int(2*s),1),(0,0),1.2*s)*0.5
    o=o*(1-sh[...,None]); ch=np.maximum(ch,sh)
    o=o*(1-km[...,None])+k*km[...,None]; ch=np.maximum(ch,km)
    return np.clip(o,0,255),ch
def save(o,ch,box,out,chk,base):
    x0,y0,x1,y1=box
    al=np.clip(ch,0,1)
    L=np.dstack([o,al*255])[y0:y1,x0:x1]
    Image.fromarray(L.astype(np.uint8),'RGBA').save(out,optimize=True)
    c=base.copy(); c[y0:y1,x0:x1]=o[y0:y1,x0:x1]*al[y0:y1,x0:x1,None]+base[y0:y1,x0:x1]*(1-al[y0:y1,x0:x1,None])
    Image.fromarray(c.astype(np.uint8)).save(chk)
if __name__=='__main__':
    a=np.asarray(Image.open('../wt8/game/assets/cu/cu_gal_nursdoor.jpg').convert('RGB')).astype(np.float32)
    o,ch=paint(a,(934,952),100,640,(922,380),1.6)
    x=int(round(0.3419*1600)); save(o,ch,(x,0,x+506,720),'lay/nursdoor_unlocked_at_cu_gal_nursdoor.png','w/nurs_chk_cu.jpg',a)
    Image.open('w/nurs_chk_cu.jpg').crop((550,0,1050,720)).save('w/nurs_chk_cuz.jpg')
