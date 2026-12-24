import numpy as np, cv2
from PIL import Image
from ring import brass_ring
rng=np.random.default_rng(41)
def card(o,poly,hole_rows,rng):
    H,W=o.shape[:2]; m=np.zeros((H,W),np.float32); cv2.fillPoly(m,[np.array(poly,np.int32)],1,cv2.LINE_AA)
    ys=[p[1] for p in poly]; y0,y1=min(ys),max(ys)
    yy=np.mgrid[0:H,0:W][0].astype(np.float32)
    cc=np.array([180,164,130],np.float32)*(0.8+0.2*np.clip((yy-y0)/(y1-y0+1),0,1))[...,None]
    cc=np.ascontiguousarray(cc)
    for (x,y) in hole_rows:
        cv2.circle(cc,(x,y),1,(45,38,30),-1,cv2.LINE_AA)
    return o*(1-m[...,None])+cc*m[...,None], m
def layer(src,owlm,out,ring,thick,base_ops):
    a=np.asarray(Image.open(src).convert('RGB')).astype(np.float32); H,W=a.shape[:2]
    owl=cv2.GaussianBlur(owlm.astype(np.float32),(0,0),1.0)
    o=a.copy(); ch=np.zeros((H,W),np.float32)
    cx,cy,rx,ry,band=ring; dx,dy=thick
    ce,re_=brass_ring(H,W,cx+dx,cy+dy,rx,ry,band); k=re_*(1-owl); o=o*(1-k[...,None])+ce*0.42*k[...,None]; ch=np.maximum(ch,k)
    col,rm=brass_ring(H,W,cx,cy,rx,ry,band); k=rm*(1-owl); o=o*(1-k[...,None])+col*k[...,None]; ch=np.maximum(ch,k)
    for op in base_ops:
        if op[0]=='rect':
            _,x0,y0,x1,y1,c=op; o[y0:y1,x0:x1]=o[y0:y1,x0:x1]*c[0]+np.array(c[1]); ch[y0:y1,x0:x1]=1
        if op[0]=='card':
            o,m=card(o,op[1],op[2],rng); ch=np.maximum(ch,m)
    o=o+rng.normal(0,1.2,(H,W))[...,None]*(ch>0)[...,None]
    al=cv2.GaussianBlur(np.clip(ch,0,1),(0,0),0.6)
    Image.fromarray(np.dstack([np.clip(o,0,255).astype(np.uint8),(al*255).astype(np.uint8)]),'RGBA').save(out,optimize=True)
    comp=Image.fromarray(a.astype(np.uint8)).convert('RGBA'); comp.alpha_composite(Image.open(out)); comp.convert('RGB').save(out.replace('lay/','w/chk_').replace('.png','.jpg'))
# STUDY-1: seen from the front: the ring stands behind the head and the wings
s1=cv2.imread('w/rs1.png'); g=cv2.imread('w/rs1_owl.png',0)>0
poly=np.array([(85,80),(150,120),(205,96),(238,96),(300,118),(355,85),(332,150),(326,192),(302,250),(322,265),(347,300),(352,400),(337,442),
               (305,452),(296,482),(302,526),(160,528),(163,482),(140,452),(95,447),(84,400),(89,290),(125,265),(137,250),(115,195),(110,140)],np.int32)
pm=np.zeros(g.shape,np.uint8); cv2.fillPoly(pm,[poly],1); owl1=(pm>0)|g
holes=[(x,y) for y in range(486,520,7) for x in range(204,240,6) if rng.random()<0.55]
layer('w/rs1.png',owl1,'lay/midnight_ring_up_at_VP-STUDY-1.png',(221,212,176,176,30),(4,3),
      [('rect',196,536,250,552,(0.25,(6,5,4))),('rect',194,552,252,558,(0.0,(118,88,40))),
       ('card',[(200,540),(244,540),(246,480),(202,478)],holes)])
# STUDY-2: from behind the owl's left side: the ring is seen nearly edge-on beyond its back
g2=cv2.imread('w/pv_midnight_ring_up_at_VP-STUDY-2_owl.png',0)>0
holes=[(x,y) for y in range(528,556,6) for x in range(172,200,5) if rng.random()<0.55]
layer('w/pv_midnight_ring_up_at_VP-STUDY-2.png',g2,'lay/midnight_ring_up_at_VP-STUDY-2.png',(262,290,36,205,18),(-7,2),
      [('rect',160,566,214,582,(0.25,(6,5,4))),('rect',158,582,216,588,(0.0,(130,100,46))),
       ('card',[(168,570),(206,570),(210,522),(172,520)],holes)])
