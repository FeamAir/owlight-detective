# blankdial.py IN OUT "cx,cy,r;…" — blank enamel faces on round dials (the engine draws needles and numbers, 13.2 п. 4):
# inside radius r the answer's marks are replaced by the face's own light colour with a soft radial shade, a faint
# glass highlight, grain; the bezel round it stays.
import sys, numpy as np, cv2
a=cv2.imread(sys.argv[1]).astype(np.float32); H,W=a.shape[:2]; rng=np.random.default_rng(3)
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
for d in sys.argv[3].split(';'):
    cx,cy,r=[float(v) for v in d.split(',')]
    rr=np.hypot(xx-cx,yy-cy); m=rr<r
    face=a[m]; L=face.mean(1); col=np.median(face[L>np.percentile(L,55)],0)
    shade=(1-0.18*(rr/r)**2)[...,None]
    hi=np.exp(-(((xx-(cx-r*0.35))/(r*0.35))**2+((yy-(cy-r*0.4))/(r*0.22))**2))[...,None]*18
    f=col*shade+hi+rng.normal(0,1.6,(H,W))[...,None]
    w=np.clip((r-rr)/1.5,0,1)[...,None]
    a=a*(1-w)+f*w
    ring=np.exp(-((rr-r*0.98)/1.2)**2)[...,None]; a=a*(1-0.25*ring)      # the face's inner edge
cv2.imwrite(sys.argv[2],np.clip(a,0,255).astype(np.uint8))
