# grade9.py IN OUT [GAIN] — the house's evening grade for the boudoir close-ups: a little darker and warmer, a soft
# vignette, fine grain (the same light as the accepted rooms: dark, warm, lived-in).
import sys, numpy as np, cv2
a=cv2.imread(sys.argv[1]).astype(np.float32); g=float(sys.argv[3]) if len(sys.argv)>3 else 0.9
H,W=a.shape[:2]; yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
v=0.78+0.22*np.exp(-(((xx-W/2)/(W*0.62))**2+((yy-H*0.45)/(H*0.85))**2))
a=a*v[...,None]*g*np.array([0.93,0.98,1.03])
a=a+np.random.default_rng(5).normal(0,2.0,(H,W))[...,None]
cv2.imwrite(sys.argv[2],np.clip(a,0,255).astype(np.uint8))
