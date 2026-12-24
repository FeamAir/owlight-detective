#!/usr/bin/env python3
"""Zone 9 (first artist): the nursery ceiling (pan_nurs_1_lantern) softened from orange toward warm cream. ceil9.py IN OUT MASKOUT"""
import sys, numpy as np, cv2
from scipy import ndimage as nd
I=cv2.imread(sys.argv[1]).astype(np.float32); H,W=I.shape[:2]
pitch=(0.5-(np.arange(H)+0.5)/H)*180
lum=I.mean(-1); s=I.sum(-1)+1
cb,cg,cr=I[...,0]/s,I[...,1]/s,I[...,2]/s
# the ceiling's chroma: red share high, blue share low (orange); walls are grey-green
band=slice(int(H*(0.5-70/180)),int(H*(0.5-60/180)))
ref_r,ref_b=np.median(cr[band]),np.median(cb[band])
print('ceiling ref r,b',ref_r,ref_b)
cand=(np.abs(cr-ref_r)<0.07)&(np.abs(cb-ref_b)<0.07)&(pitch[:,None]>12)
cand=nd.binary_opening(cand,iterations=2)
# smooth plaster: low local variance (wood slats have strong stripes)
g=cv2.GaussianBlur(lum,(0,0),3); v=cv2.GaussianBlur((lum-g)**2,(0,0),6)
cand&=v<60
lab,k=nd.label(cand); top=np.unique(lab[band]); top=top[top>0]
cnt=np.bincount(lab[band].ravel()); top=[t for t in top if cnt[t]>2000]; print('parts',len(top))
m=np.isin(lab,top)|(pitch[:,None]>78)
m=np.pad(m,((0,0),(32,32)),mode='wrap'); m=np.pad(m,((32,32),(0,0)),mode='edge'); m=nd.binary_closing(m,iterations=6); m=nd.binary_fill_holes(m)[32:-32,32:-32]
mw=cv2.GaussianBlur(np.pad(m.astype(np.float32),((0,0),(32,32)),mode='wrap'),(0,0),5)[:,32:-32]
cv2.imwrite(sys.argv[3],(mw*255).astype(np.uint8))
# toward warm cream: keep luminance, cut chroma to ~45%, a touch less near the lantern (its glow stays warmer)
near=np.clip((pitch[:,None]-78)/8,0,1)*np.ones((1,W))
k_=0.6+0.2*near
Y=(0.114*I[...,0]+0.587*I[...,1]+0.299*I[...,2])[...,None]
cream=np.array([0.93,1.0,1.06])  # BGR tint of warm cream at equal luminance
O=Y*cream+(I-Y*cream)*k_[...,None]
O=O*0.97
R=I*(1-mw[...,None])+O*mw[...,None]
cv2.imwrite(sys.argv[2],np.clip(R,0,255).astype(np.uint8),[cv2.IMWRITE_JPEG_QUALITY,95])
