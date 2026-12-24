# shutters.py: closed wooden louvre shutters outside the terrace glass door (evening), seen through the panes; the door's
# frame, rails and handles stay the painting; a faint warm reflection of the room on the glass
import numpy as np, cv2
from PIL import Image
rng=np.random.default_rng(21)
cfg={'S1':dict(img='w/ts_S1.png',polys=[[(68,80),(207,70),(207,360),(68,356)],[(70,393),(207,396),(205,636),(70,610)],
                                         [(263,62),(422,50),(420,374),(263,366)],[(263,411),(420,418),(418,684),(263,658)]],lamp=(470,250)),
     'S2':dict(img='w/ts_S2.png',polys=[[(136,62),(338,57),(338,336),(136,342)],[(136,381),(312,382),(312,601),(136,600)],[(38,70),(62,70),(62,642),(38,642)]],lamp=(420,260))}
def louvre(h,w,pitch=10):
    yy,xx=np.mgrid[0:h,0:w].astype(np.float32)
    ph=(yy%pitch)/pitch
    slat=np.where(ph<0.78, 0.55+0.45*np.clip(1-ph/0.78,0,1)**0.8, 0.18)
    row=(yy//pitch).astype(int); var=rng.normal(0,0.06,row.max()+1)[row]
    slat=slat*(1+var)        # lit top edge of each slat, dark gap below
    grain=cv2.GaussianBlur(rng.normal(0,1,(h,w)).astype(np.float32),(0,0),sigmaX=6,sigmaY=0.5)*0.06
    base=np.array([58,50,38],np.float32)
    return base*(slat+grain)[...,None]
for n,c in cfg.items():
    a=np.asarray(Image.open(c['img']).convert('RGB')).astype(np.float32); H,W=a.shape[:2]
    m=np.zeros((H,W),np.uint8)
    for p in c['polys']: cv2.fillPoly(m,[np.array(p,np.int32)],255)
    pane=cv2.dilate(m,np.ones((3,3),np.uint8))
    if n=='S1':
        L=cv2.GaussianBlur(a.mean(2),(0,0),0.7)
        hm=np.zeros_like(pane); cv2.rectangle(hm,(178,322),(224,432),1,-1); cv2.rectangle(hm,(230,328),(288,418),1,-1)
        keep=((L<88)&(hm>0)).astype(np.uint8)          # the iron handles and the wood: only the bright garden is covered
        pane[keep>0]=0
    pane=pane>0
    sh=louvre(H,W)
    # the shutters' own stiles: a vertical rail at the middle of each shutter leaf pair and at the pane edges
    for p in c['polys']:
        xs=[q[0] for q in p]; x0,x1=min(xs),max(xs)
        for x in ([x0+5,x1-5,(x0+x1)//2] if x1-x0>150 else []):
            sh[:,max(0,x-4):x+4]=np.array([48,41,31])*(0.9+0.1*rng.random((H,1,1)))
    # dim: only the room's light reaches them through the glass; brighter near the floor lamp
    yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
    lx,ly=c['lamp']; lit=0.55+0.6*np.exp(-(((xx-lx)/260)**2+((yy-ly)/300)**2))
    sh=sh*lit[...,None]
    # glass: a faint warm reflection and a soft diagonal sheen
    sheen=np.exp(-((xx-yy*0.35-W*0.35)/40)**2)*10
    sh=sh+sheen[...,None]*np.array([1.0,0.85,0.6])+np.array([6,4,2])
    sh=sh+rng.normal(0,1.3,(H,W))[...,None]
    al=cv2.GaussianBlur(pane.astype(np.float32),(0,0),0.8)
    if n=='S1':                                          # soft coverage round the handles: by brightness
        soft=np.clip((cv2.GaussianBlur(a.mean(2),(0,0),0.7)-45)/35,0,1)*(hm>0)*(m>0)
        al=np.maximum(al,soft)
    out=np.dstack([np.clip(sh,0,255).astype(np.uint8),(al*255).astype(np.uint8)])
    Image.fromarray(out,'RGBA').save(f'w/ts_layer_{n}.png',optimize=True)
    comp=Image.fromarray(a.astype(np.uint8)).convert('RGBA'); comp.alpha_composite(Image.fromarray(out,'RGBA')); comp.convert('RGB').save(f'w/ts_chk_{n}.jpg')
