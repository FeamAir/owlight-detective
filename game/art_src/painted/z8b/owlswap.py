# owlswap.py: the owl on cu_mus_box_bottom made the same figure as in the showcase (from a Kontext pass, scaled into place)
import numpy as np, cv2
from PIL import Image
b=cv2.imread('../wt8/game/assets/cu/cu_mus_box_bottom.jpg'); k=cv2.imread('out/owlbot_k1/fit.png')
def cut(img,rect):
    m=np.zeros(img.shape[:2],np.uint8); bg=np.zeros((1,65)); fg=np.zeros((1,65))
    cv2.grabCut(img,m,rect,bg,fg,6,cv2.GC_INIT_WITH_RECT); return ((m==1)|(m==3)).astype(np.uint8)
mk=cut(k,(600,115,240,385))      # the new owl, with its stump, down to the lid
mk[492:,:]=0
mb=cut(b,(740,130,160,252)); mb[379:,:]=0
cv2.imwrite('w/ow_mk.png',mk*255); cv2.imwrite('w/ow_mb.png',mb*255)
ys,xs=np.where(mk); y0,y1,x0,x1=ys.min(),ys.max(),xs.min(),xs.max()
ysb,xsb=np.where(mb); print('old',ysb.min(),ysb.max(),xsb.min(),xsb.max(),'new',y0,y1,x0,x1)
H_old=ysb.max()-ysb.min(); s=H_old/(y1-y0)
spr=cv2.resize(k[y0:y1+1,x0:x1+1],None,fx=s,fy=s,interpolation=cv2.INTER_AREA); sm=cv2.resize(mk[y0:y1+1,x0:x1+1].astype(np.float32),None,fx=s,fy=s)
# tone: match the old owl's mean brightness
old_mean=b[mb>0].mean(0); new_mean=spr[sm>0.5].mean(0); spr=np.clip(spr*(old_mean/new_mean),0,255)
# remove the old owl: inpaint the curtain, then paste
rm=cv2.dilate(mb*255,np.ones((7,7),np.uint8)); cv2.rectangle(rm,(780,368),(868,414),255,-1)
rng=np.random.default_rng(3)
clean=cv2.inpaint(b,rm,7,cv2.INPAINT_TELEA)
for y in range(366,416):                      # the lid under the old claws: per row, between its two sides
    l=b[y,770:776].astype(np.float32).mean(0); r=b[y,872:878].astype(np.float32).mean(0)
    t=np.linspace(0,1,872-776)[:,None]; clean[y,776:872]=np.clip(l*(1-t)+r*t,0,255)
cx=(xsb.min()+xsb.max())//2; by=ysb.max()+6
h,w=sm.shape; px0=cx-w//2; py0=by-h+1
sm=cv2.GaussianBlur(sm,(0,0),0.8)[...,None]
o=clean.astype(np.float32)+rng.normal(0,2.2,b.shape)*(rm>0)[...,None]; o[py0:py0+h,px0:px0+w]=o[py0:py0+h,px0:px0+w]*(1-sm)+spr*sm
# keep the grain of the curtain where it was inpainted
sh=np.zeros(b.shape[:2],np.float32); cv2.ellipse(sh,(cx,by-2),(w//2+6,6),0,0,360,1,-1); sh=cv2.GaussianBlur(sh,(0,0),3)*0.45
full=np.zeros(b.shape[:2],np.float32); full[py0:py0+h,px0:px0+w]=sm[...,0]
sh=sh*(1-full); o=o*(1-sh[...,None])
cv2.imwrite('w/box_bottom_new.png',np.clip(o,0,255).astype(np.uint8))
cv2.imwrite('w/box_bottom_newz.png',np.clip(o,0,255).astype(np.uint8)[60:420,640:1010])
