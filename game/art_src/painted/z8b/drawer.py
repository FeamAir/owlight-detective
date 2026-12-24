# drawer.py: pianola_drawer_open on cu_mus_pianola: the little drawer pulled out toward us, its dark red velvet empty
import numpy as np, cv2
from PIL import Image
rng=np.random.default_rng(81)
a=np.asarray(Image.open('../wt8/game/assets/cu/cu_mus_pianola.jpg').convert('RGB')).astype(np.float32); H,W=a.shape[:2]
fx0,fy0,fx1,fy1=560,559,917,650
front=a[fy0:fy1,fx0:fx1].copy()
o=a.copy(); m=np.zeros((H,W),np.float32)
# the opening left in the case: deep dark
slot=np.zeros((H,W),np.float32); cv2.rectangle(slot,(fx0+4,fy0),(fx1-4,fy1),1,-1); slot=cv2.GaussianBlur(slot,(0,0),1)
o=o*(1-slot[...,None])+np.array([9,6,5])*slot[...,None]; m=np.maximum(m,slot)
# the drawer, pulled out: its front lower and a little larger; between the opening and the front the velvet floor
s=1.07; nw,nh=int((fx1-fx0)*s),int((fy1-fy0)*s); cx=(fx0+fx1)//2; ny0=fy0+38
nx0=cx-nw//2
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
# sides of the drawer box (wood), then the velvet
side=np.zeros((H,W),np.float32); cv2.fillPoly(side,[np.array([[fx0+6,fy0+4],[fx1-6,fy0+4],[nx0+nw-2,ny0+2],[nx0+2,ny0+2]],np.int32)],1,cv2.LINE_AA)
wood=np.array([58,30,20],np.float32)
o=o*(1-side[...,None])+wood*(0.7+0.3*np.clip((yy-fy0)/40,0,1))[...,None]*side[...,None]; m=np.maximum(m,side)
vel=np.zeros((H,W),np.float32); cv2.fillPoly(vel,[np.array([[fx0+14,fy0+8],[fx1-14,fy0+8],[nx0+nw-12,ny0],[nx0+12,ny0]],np.int32)],1,cv2.LINE_AA)
nap=cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),1.2)
vcol=np.array([96,18,22],np.float32)*(0.55+0.55*np.clip((yy-fy0)/(ny0-fy0),0,1))[...,None]*(1+0.08*nap)[...,None]
# an empty hollow pressed in the velvet where something long lay (no key: it is in the bag)
hol=np.zeros((H,W),np.float32); cv2.ellipse(hol,(cx+10,(fy0+ny0)//2+4),(46,5),0,0,360,1,-1,cv2.LINE_AA); hol=cv2.GaussianBlur(hol,(0,0),1.5)
vcol=vcol*(1-0.18*hol)[...,None]
o=o*(1-vel[...,None])+vcol*vel[...,None]; m=np.maximum(m,vel)
# the front
fr=cv2.resize(front,(nw,nh),interpolation=cv2.INTER_CUBIC)
o[ny0:ny0+nh,nx0:nx0+nw]=fr*1.05; m[ny0:ny0+nh,nx0:nx0+nw]=1
# its top edge catches the light
o[ny0:ny0+3,nx0:nx0+nw]=o[ny0:ny0+3,nx0:nx0+nw]*1.6+10
# shadow under the front
sh=np.zeros((H,W),np.float32); cv2.rectangle(sh,(nx0+4,ny0+nh),(nx0+nw-4,ny0+nh+8),1,-1); sh=cv2.GaussianBlur(sh,(0,0),3)*0.6
o=o*(1-sh[...,None]); m=np.maximum(m,sh)
x0,y0=int(0.2881*1600),int(round(0.7056*720)); w,h=626,212
al=cv2.GaussianBlur(np.clip(m,0,1),(0,0),0.6)
Image.fromarray(np.clip(np.dstack([o,al*255])[y0:y0+h,x0:x0+w],0,255).astype(np.uint8),'RGBA').save('lay/pianola_drawer_open_at_cu_mus_pianola.png',optimize=True)
c=a*(1-al[...,None])+o*al[...,None]
Image.fromarray(np.clip(c,0,255).astype(np.uint8)).crop((440,480,1100,720)).save('w/drawer_chk.png')
print(x0,y0,ny0+nh)
