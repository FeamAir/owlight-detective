# drawer.py: pianola_drawer_open on cu_mus_pianola: the little drawer pulled out toward us, its dark red velvet empty
import numpy as np, cv2
from PIL import Image
rng=np.random.default_rng(81)
a=np.asarray(Image.open('w/pv_pianola_drawer_open_at_VP-MUS-1.png').convert('RGB')).astype(np.float32); H,W=a.shape[:2]
fx0,fy0,fx1,fy1=292,80,946,288
front=a[150:268,300:938].copy()
o=a.copy(); m=np.zeros((H,W),np.float32)
# the opening left in the case: deep dark
slot=np.zeros((H,W),np.float32); cv2.rectangle(slot,(fx0+4,fy0),(fx1-4,fy1),1,-1); slot=cv2.GaussianBlur(slot,(0,0),1)
o=o*(1-slot[...,None])+np.array([9,6,5])*slot[...,None]; m=np.maximum(m,slot)
# the drawer, pulled out: its front lower and a little larger; between the opening and the front the velvet floor
s=1.06; nw,nh=int((fx1-fx0)*s),int((fy1-fy0)*s*0.8); cx=(fx0+fx1)//2; ny0=fy0+90
nx0=cx-nw//2
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
# sides of the drawer box (wood), then the velvet
side=np.zeros((H,W),np.float32); cv2.fillPoly(side,[np.array([[fx0+6,fy0+4],[fx1-6,fy0+4],[nx0+nw-2,ny0+2],[nx0+2,ny0+2]],np.int32)],1,cv2.LINE_AA)
wood=np.array([58,30,20],np.float32)
o=o*(1-side[...,None])+wood*(0.7+0.3*np.clip((yy-fy0)/40,0,1))[...,None]*side[...,None]; m=np.maximum(m,side)
vel=np.zeros((H,W),np.float32); cv2.fillPoly(vel,[np.array([[fx0+30,fy0+16],[fx1-30,fy0+16],[nx0+nw-26,ny0],[nx0+26,ny0]],np.int32)],1,cv2.LINE_AA)
nap=cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),1.2)
vcol=np.array([66,14,17],np.float32)*(0.55+0.55*np.clip((yy-fy0)/(ny0-fy0),0,1))[...,None]*(1+0.08*nap)[...,None]
# an empty hollow pressed in the velvet where something long lay (no key: it is in the bag)
hol=np.zeros((H,W),np.float32); cv2.ellipse(hol,(cx+20,(fy0+ny0)//2+8),(110,12),0,0,360,1,-1,cv2.LINE_AA); hol=cv2.GaussianBlur(hol,(0,0),1.5)
vcol=vcol*(1-0.12*hol)[...,None]
o=o*(1-vel[...,None])+vcol*vel[...,None]; m=np.maximum(m,vel)
# the front
fr=cv2.resize(front,(nw,nh),interpolation=cv2.INTER_CUBIC)
o[ny0:ny0+nh,nx0:nx0+nw]=fr*1.05; m[ny0:ny0+nh,nx0:nx0+nw]=1
# its top edge catches the light
o[ny0:ny0+6,nx0:nx0+nw]=o[ny0:ny0+6,nx0:nx0+nw]*1.6+10
# shadow under the front
sh=np.zeros((H,W),np.float32); cv2.rectangle(sh,(nx0+8,ny0+nh),(nx0+nw-8,ny0+nh+20),1,-1); sh=cv2.GaussianBlur(sh,(0,0),7)*0.6
o=o*(1-sh[...,None]); m=np.maximum(m,sh)
al=cv2.GaussianBlur(np.clip(m,0,1),(0,0),0.8)
Image.fromarray(np.clip(np.dstack([o,al*255]),0,255).astype(np.uint8),'RGBA').save('lay/pianola_drawer_open_at_VP-MUS-1.png',optimize=True)
c=a*(1-al[...,None])+o*al[...,None]; Image.fromarray(np.clip(c,0,255).astype(np.uint8)).save('w/chk_drawer_pano.png')
