# drum.py: cyl_1893_on on cu_mus_phono: a black wax cylinder on the mandrel instead of the brown one, and the drum behind
# the glass turned (the box ends stand in other places)
import numpy as np, cv2
from PIL import Image
from cyl import cylinder, arm_mask
rng=np.random.default_rng(71)
a=np.asarray(Image.open('../wt8/game/assets/cu/cu_mus_phono.jpg').convert('RGB')).astype(np.float32)
H,W=a.shape[:2]
win=(707,336,947,490)
discs=[(770,430,33),(850,418,35),(922,432,27),(835,478,30)]
dm=np.zeros((H,W),np.uint8)
for x,y,r in discs: cv2.circle(dm,(x,y),r+4,255,-1)
clip=np.zeros((H,W),np.uint8); cv2.rectangle(clip,win[:2],win[2:],1,-1); dm=dm*clip
bg=cv2.inpaint(a.astype(np.uint8),dm,9,cv2.INPAINT_TELEA).astype(np.float32)
yy0,xx0=np.mgrid[0:H,0:W].astype(np.float32)
med=np.median(bg[win[1]+8:win[3]-8,win[0]+8:win[2]-8].reshape(-1,3),0)
bg=np.ones_like(bg)*med*(0.85+0.3*np.clip((yy0-win[1])/(win[3]-win[1]),0,1))[...,None]
inner=np.zeros((H,W),np.float32); cv2.rectangle(inner,win[:2],win[2:],1,-1)
o=a*(1-inner[...,None])+bg*inner[...,None]
o=o+rng.normal(0,1.4,o.shape)*inner[...,None]
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
# the drum's axis band, faint, and the box ends turned one step (moved up, a new one from below)
o=o+inner[...,None]*np.exp(-((yy-404)/2.0)**2)[...,None]*6
for (nx,ny,nr,lv) in [(772,392,33,1.0),(852,462,35,1.0),(921,398,27,0.95),(752,496,30,0.8)]:
    d=np.sqrt((xx-nx)**2+(yy-ny)**2)
    fill=np.clip(nr-d,0,1); rim=np.exp(-((d-(nr-2))/1.6)**2)
    col=np.array([64,50,40])*(0.85+0.25*np.clip((ny-yy)/nr,-1,1))[...,None]*lv
    k=fill*inner
    o=o*(1-k[...,None])+col*k[...,None]+(rim*inner)[...,None]*np.array([46,36,26])*lv
# the glass reflection stays: its band put back from the original's brightening
band=np.zeros((H,W),np.float32); cv2.fillPoly(band,[np.array([[752,336],[772,336],[815,490],[790,490]])],1); band=cv2.GaussianBlur(band,(0,0),5)
o=o+band[...,None]*11
# black wax cylinder on the mandrel
keep=arm_mask(a,(836,183,920,196))
o2,cm=cylinder(o,856,904,190,9,(34,30,28),label=(188,176,146),keep=keep)
ch=np.maximum(inner,cm)
ch=np.maximum(ch,band*clip)
ch=cv2.GaussianBlur(np.clip(ch,0,1),(0,0),0.8)
r=(0.4363,0.0944,0.09,0.1042)
x0,y0,x1,y1=690,170,960,500
L=np.dstack([o2,ch*255])[y0:y1,x0:x1]
Image.fromarray(np.clip(L,0,255).astype(np.uint8),'RGBA').save('lay/cyl_1893_on_at_cu_mus_phono.png',optimize=True)
print('rect',[round(x0/1600,4),round(y0/720,4),round((x1-x0)/1600,4),round((y1-y0)/720,4)],'px',[x1-x0,y1-y0])
c=a*(1-ch[...,None])+o2*ch[...,None]
Image.fromarray(np.clip(c,0,255).astype(np.uint8)).crop((680,160,970,510)).resize((580,700)).save('w/drum_chk.png')
