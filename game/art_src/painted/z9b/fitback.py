# fitback.py BLOCKOUT ANSWER OUT [SMOOTH] — put a Kontext answer back on the blockout's geometry:
# 1) global homography by ECC on edge maps (800x360), 2) dense DIS optical flow between the edge maps, smoothed
# (SMOOTH px, default 18) so only the drift of whole parts is undone, not the answer's detail. Writes OUT and
# OUT-check.jpg (blockout edges in green over the result).
import sys, numpy as np, cv2
b=cv2.imread(sys.argv[1]); a=cv2.imread(sys.argv[2]); out=sys.argv[3]; SM=float(sys.argv[4]) if len(sys.argv)>4 else 18
H,W=b.shape[:2]; a=cv2.resize(a,(W,H),interpolation=cv2.INTER_AREA)
def edg(im,s=0.5):
    g=cv2.cvtColor(cv2.resize(im,None,fx=s,fy=s,interpolation=cv2.INTER_AREA),cv2.COLOR_BGR2GRAY).astype(np.float32)
    g=cv2.GaussianBlur(g,(0,0),2); e=np.hypot(cv2.Sobel(g,cv2.CV_32F,1,0),cv2.Sobel(g,cv2.CV_32F,0,1))
    e=np.sqrt(e); return cv2.GaussianBlur(e/(e.max()+1e-6),(0,0),2)
eb,ea=edg(b),edg(a)
M=np.eye(3,dtype=np.float32)
try:
    _,M=cv2.findTransformECC(eb,ea,M,cv2.MOTION_HOMOGRAPHY,(cv2.TERM_CRITERIA_EPS|cv2.TERM_CRITERIA_COUNT,300,1e-6),None,5)
except cv2.error as ex: print('ECC failed',ex)
S=np.diag([2,2,1]).astype(np.float32); Mf=S@M@np.linalg.inv(S)
print('homography',np.round(Mf,3).tolist())
a1=cv2.warpPerspective(a,Mf,(W,H),flags=cv2.INTER_CUBIC|cv2.WARP_INVERSE_MAP,borderMode=cv2.BORDER_REFLECT)
# dense flow blockout -> answer on edge images (full res)
e1=(edg(b,1.0)*255).astype(np.uint8); e2=(edg(a1,1.0)*255).astype(np.uint8)
dis=cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM)
f=dis.calc(e1,e2,None)
w=(e1.astype(np.float32)/255)**2*(e2.astype(np.float32)/255+0.05)        # trust the flow only on edges both have
for k in range(2):
    f[...,k]=cv2.GaussianBlur(f[...,k]*w,(0,0),SM)/np.maximum(cv2.GaussianBlur(w,(0,0),SM),1e-4)
f=np.clip(f,-60,60)
print('flow mean |dx| %.1f |dy| %.1f max %.1f'%(np.abs(f[...,0]).mean(),np.abs(f[...,1]).mean(),np.abs(f).max()))
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
a2=cv2.remap(a1,xx+f[...,0],yy+f[...,1],cv2.INTER_CUBIC,borderMode=cv2.BORDER_REFLECT)
cv2.imwrite(out,a2)
c=a2.copy(); ed=cv2.Canny(cv2.GaussianBlur(b,(5,5),0),20,50); c[ed>0]=(0,255,0)
cv2.imwrite(out.rsplit('.',1)[0]+'-check.jpg',cv2.resize(c,(1200,540)))
