"""wrapfix.py IN OUT — make the panorama continuous across u=0/1: drop the 8-px resampling bands on both sides and
bridge them, after a short brightness ramp (per-row step, blurred)."""
import sys, numpy as np
from PIL import Image
from scipy import ndimage
p=np.asarray(Image.open(sys.argv[1]).convert('RGB'),np.float32)
H,W=p.shape[:2]; B=8; L=W//64
q=np.roll(p,B,axis=1)
d=q[:,2*B+1:2*B+3].mean(1)-q[:,:1].mean(1)
d=ndimage.gaussian_filter1d(d,4,axis=0)
r=np.zeros(W,np.float32); x=np.arange(L)
r[2*B+1:2*B+1+L]=-0.5*(1-x/L); r[:1]=0.5; r[W-L+1:]=0.5*(x[1:]/L)
q=q+d[:,None,:]*r[None,:,None]
A=q[:,0]; Z=q[:,2*B+1]
t=(np.arange(1,2*B+1)/(2*B+1))[None,:,None]
q[:,1:2*B+1]=A[:,None]*(1-t)+Z[:,None]*t
q=np.roll(q,-B,axis=1)
Image.fromarray(np.clip(q,0,255).astype(np.uint8)).save(sys.argv[2])
