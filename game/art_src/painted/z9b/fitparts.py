# fitparts.py BLOCKOUT ANSWER OUT "x0,y0,x1,y1;..." — global homography (ECC on edges), then for each rectangle
# (an object of the blockout, with its margin) an affine ECC of the answer onto the blockout inside it, pasted with a
# feathered edge. Flat areas keep the global fit, so they do not wobble. OUT-check.jpg: blockout edges in green.
import sys, numpy as np, cv2
b=cv2.imread(sys.argv[1]); a=cv2.imread(sys.argv[2]); out=sys.argv[3]
rects=[tuple(int(v) for v in r.split(',')) for r in sys.argv[4].split(';')] if len(sys.argv)>4 and sys.argv[4] else []
H,W=b.shape[:2]; a=cv2.resize(a,(W,H),interpolation=cv2.INTER_AREA)
def edg(im,s=0.5,bl=2):
    g=cv2.cvtColor(cv2.resize(im,None,fx=s,fy=s,interpolation=cv2.INTER_AREA),cv2.COLOR_BGR2GRAY).astype(np.float32)
    g=cv2.GaussianBlur(g,(0,0),bl); e=np.sqrt(np.hypot(cv2.Sobel(g,cv2.CV_32F,1,0),cv2.Sobel(g,cv2.CV_32F,0,1)))
    return cv2.GaussianBlur(e/(e.max()+1e-6),(0,0),bl)
M=np.eye(3,dtype=np.float32)
try: _,M=cv2.findTransformECC(edg(b),edg(a),M,cv2.MOTION_HOMOGRAPHY,(cv2.TERM_CRITERIA_EPS|cv2.TERM_CRITERIA_COUNT,300,1e-6),None,5)
except cv2.error as ex: print('ECC failed')
S=np.diag([2,2,1]).astype(np.float32); Mf=S@M@np.linalg.inv(S)
o=cv2.warpPerspective(a,Mf,(W,H),flags=cv2.INTER_CUBIC|cv2.WARP_INVERSE_MAP,borderMode=cv2.BORDER_REFLECT).astype(np.float32)
base=o.copy(); eb=edg(b,1.0,1.5); eo=edg(base.astype(np.uint8),1.0,1.5)
for (x0,y0,x1,y1) in rects:
    A=np.eye(2,3,dtype=np.float32)
    m=np.zeros((H,W),np.uint8); m[y0:y1,x0:x1]=255
    try:
        _,A=cv2.findTransformECC(eb,eo,A,cv2.MOTION_AFFINE,(cv2.TERM_CRITERIA_EPS|cv2.TERM_CRITERIA_COUNT,300,1e-6),m,5)
    except cv2.error: print('rect',x0,y0,'ECC failed'); continue
    w=cv2.warpAffine(base,A,(W,H),flags=cv2.INTER_CUBIC|cv2.WARP_INVERSE_MAP,borderMode=cv2.BORDER_REFLECT)
    f=np.zeros((H,W),np.float32); f[y0+12:y1-12,x0+12:x1-12]=1; f=cv2.GaussianBlur(f,(0,0),8)
    o=o*(1-f[...,None])+w*f[...,None]
    print('rect',(x0,y0,x1,y1),'affine',np.round(A,3).tolist())
cv2.imwrite(out,np.clip(o,0,255).astype(np.uint8))
c=np.clip(o,0,255).astype(np.uint8); ed=cv2.Canny(cv2.GaussianBlur(b,(5,5),0),20,50); c[ed>0]=(0,255,0)
cv2.imwrite(out.rsplit('.',1)[0]+'-check.jpg',cv2.resize(c,(1200,540)))
