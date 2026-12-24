# safe_pano.py: sec_safe_open on VP-SEC-1 (pan_sec_1_eve): the door swung open to the left on its hinge, the inside dark,
# one shelf with a grey folder (as on cu_sec_safe)
import numpy as np, cv2
from PIL import Image
rng=np.random.default_rng(5)
a=np.asarray(Image.open('w/pv_sec_safe_open_at_VP-SEC-1.png').convert('RGB')).astype(np.float32); H,W=a.shape[:2]
o=a.copy(); m=np.zeros((H,W),np.float32)
FX0,FX1,FY0,FY1=266,399,62,358
front=a[FY0:FY1,FX0:FX1].copy()
# the opening: a green rim of the body, then the dark inside
rim=7
op=np.zeros((H,W),np.float32); cv2.rectangle(op,(FX0+rim,FY0+rim),(FX1-rim,FY1-rim-4),1,-1)
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
inside=np.array([14,15,13],np.float32)*(0.8+0.5*np.clip((xx-FX0)/(FX1-FX0),0,1))[...,None]     # the far wall catches a little light
o=o*(1-op[...,None])+inside*op[...,None]; m=np.maximum(m,op)
# the inner left wall in shadow, the shelf with its lit front edge, the folder on it
lw=np.zeros((H,W),np.float32); cv2.fillPoly(lw,[np.array([[FX0+rim,FY0+rim],[FX0+rim+16,FY0+rim+10],[FX0+rim+16,FY1-rim-14],[FX0+rim,FY1-rim-4]])],1)
o=o*(1-lw[...,None])+np.array([24,28,24])*lw[...,None]
sy=205; o[sy:sy+4,FX0+rim:FX1-rim]=np.array([70,74,64]); o[sy+4:sy+7,FX0+rim:FX1-rim]*=0.6
fo=np.zeros((H,W),np.float32); cv2.fillPoly(fo,[np.array([[FX0+30,sy-9],[FX1-24,sy-12],[FX1-20,sy],[FX0+26,sy]])],1,cv2.LINE_AA)
o=o*(1-fo[...,None])+np.array([118,112,96])*fo[...,None]
o[sy-2:sy,FX0+28:FX1-22]=np.array([90,86,74])
# the door: hinged on the left edge of the front, swung toward us; we see its inner face (plain steel, the bolt bar)
src=np.float32([[0,0],[FX1-FX0,0],[FX1-FX0,FY1-FY0],[0,FY1-FY0]])
dst=np.float32([[128,88],[FX0,FY0],[FX0,FY1],[128,334]])
inner=np.ones_like(front)*np.array([46,56,48],np.float32)
inner=inner*(1+0.05*cv2.GaussianBlur(rng.normal(0,1,inner.shape[:2]).astype(np.float32),(0,0),3))[...,None]
ih,iw=inner.shape[:2]
cv2.rectangle(inner,(12,12),(iw-12,ih-12),(34,42,36),3)                      # the inner panel
cv2.rectangle(inner,(iw//2-6,30),(iw//2+6,ih-30),(84,68,40),-1)             # the brass bolt bar
for y in (40,ih//2,ih-40): cv2.rectangle(inner,(4,y-5),(22,y+5),(92,76,44),-1)   # bolts at the free edge… seen at the far side
M=cv2.getPerspectiveTransform(src,dst)
dw=cv2.warpPerspective(inner,M,(W,H),flags=cv2.INTER_LINEAR)
dm=cv2.warpPerspective(np.ones(front.shape[:2],np.float32),M,(W,H))
shade=np.clip(0.75+0.35*(xx-128)/(FX0-128),0.6,1.1)
o=o*(1-dm[...,None])+dw*0.82*shade[...,None]*dm[...,None]; m=np.maximum(m,dm)
# the door's thickness at its free edge, lit
ed=np.zeros((H,W),np.float32); cv2.line(ed,(127,88),(127,334),1,4,cv2.LINE_AA); o=o*(1-ed[...,None])+np.array([70,84,70])*ed[...,None]; m=np.maximum(m,ed)
# the door's shadow on the cabinet top and the wall behind
sh=np.zeros((H,W),np.float32); cv2.fillPoly(sh,[np.array([[128,334],[FX0,FY1],[FX0-10,FY1+12],[118,346]])],1); sh=cv2.GaussianBlur(sh,(0,0),4)*0.5
o=o*(1-sh[...,None]); m=np.maximum(m,sh)
o=o+rng.normal(0,1.5,(H,W))[...,None]*(m>0)[...,None]
al=cv2.GaussianBlur(np.clip(m,0,1),(0,0),0.7)
Image.fromarray(np.dstack([np.clip(o,0,255),al*255]).astype(np.uint8),'RGBA').save('lay/sec_safe_open_at_VP-SEC-1.png',optimize=True)
c=a*(1-al[...,None])+o*al[...,None]; Image.fromarray(np.clip(c,0,255).astype(np.uint8)).save('w/chk_safe_pano.png')
