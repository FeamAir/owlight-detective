#!/usr/bin/env python3
"""Zone 8 (first artist, QA r1 С-1): the study ceiling of pan_sec_1_eve. ceil8.py IN OUT"""
# ceil8.py IN OUT: the study ceiling: a smooth untextured wedge (and the pink smear by the curtain rod) given the
#   plaster grain and the light of the ceiling round it
import sys, numpy as np, cv2
from scipy import ndimage as nd
I=cv2.imread(sys.argv[1]).astype(np.float32); H,W=I.shape[:2]
lum=I.mean(-1)
b,g,r=I[...,0],I[...,1],I[...,2]
ceil=(r>g*0.98)&(g>b)  # beige plaster; the wallpaper is green
# the wedge: under the arc of its sharp edge (a parabola through three points read off the panorama), down to the
#   wallpaper, between its two ends
xs=np.array([990.,1580.,2160.]); ys=np.array([728.,595.,730.])
A=np.polyfit(xs,ys,2); X=np.arange(W)[None,:]; Y=np.arange(H)[:,None]
arc=np.polyval(A,X)
bot=np.interp(np.arange(W),[980,1280,1860,2165],[728,858,852,738])[None,:]
Wd=(Y>arc-16)&(Y<bot-2)&(X>=975)&(X<=2175)
Wd=nd.binary_opening(Wd,iterations=2)
print('wedge px',Wd.sum())
cv2.imwrite('w/wedge_m.png',(Wd*255).astype(np.uint8))
# light: the ceiling's low frequency from outside the wedge, filled inward (normalised blur)
band=(Y<bot-6)&~nd.binary_dilation(Wd,iterations=4)&(Y>250)
wt=band.astype(np.float32)
def nc(x,s): return cv2.GaussianBlur(x*wt,(0,0),s)/np.maximum(cv2.GaussianBlur(wt,(0,0),s),1e-4)
lf=np.stack([nc(I[...,c],110) for c in range(3)],-1)
# grain: the high-pass of the ceiling 300 rows higher (same horizontal scale), relative
src=np.roll(I,300,axis=0); slf=np.stack([cv2.GaussianBlur(src[...,c],(0,0),6) for c in range(3)],-1)
grain=src/np.maximum(slf,1)
O=lf*grain
# match the light at the wedge's edge: the difference on a ring just outside it, spread inward
ring=(nd.binary_dilation(Wd,iterations=10)&~nd.binary_dilation(Wd,iterations=2)&(Y<bot-4)).astype(np.float32)
Ilf=np.stack([cv2.GaussianBlur(I[...,c],(0,0),4) for c in range(3)],-1)
Olf=np.stack([cv2.GaussianBlur(lf[...,c],(0,0),4) for c in range(3)],-1)
D=Ilf-Olf
for s_ in (30,):
    Dn=np.stack([cv2.GaussianBlur(D[...,c]*ring,(0,0),s_)/np.maximum(cv2.GaussianBlur(ring,(0,0),s_),1e-3) for c in range(3)],-1)
dist=nd.distance_transform_edt(Wd)
O=O+Dn*np.exp(-dist/60)[...,None]
w=cv2.GaussianBlur(Wd.astype(np.float32),(0,0),3)[...,None]
R=I*(1-w)+O*w
cv2.imwrite(sys.argv[2],np.clip(R,0,255).astype(np.uint8),[cv2.IMWRITE_JPEG_QUALITY,95])
