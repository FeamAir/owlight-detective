#!/usr/bin/env python3
"""Zone 8 (first artist, QA r1): paste an edited layer frame (or a layer with ALPHA) back into a panorama — the inverse
of the layer frame cut. f2p8.py IMAGE_at_VP PANO_IN FRAME.png MASK.png|ALPHA PANO_OUT"""
# f2p.py LAYER_at_VP PANO_IN FRAME_EDIT.png MASK.png PANO_OUT: paste the masked part of an edited layer frame back into
#   the panorama (inverse of pv.py)
import sys, math, yaml, numpy as np, cv2
L=yaml.safe_load(open(str(__import__('pathlib').Path(__file__).resolve().parents[2]/'data'/'world'/'patch_layers.yaml')))['patches']
name,pin,fe,mk,pout=sys.argv[1:6]
lay,tgt=name.split('_at_'); lay=lay if lay in L else next(k for k,v in L.items() if any(x.get('image')==name for x in v['shown_in']))
e=[x for x in L[lay]['shown_in'] if x.get('image')==name or (x.get('vp')==tgt and 'image' not in x)][0]
w,h=e['px']; c=e['cam']
eq=cv2.imread(pin).astype(np.float32); H,W=eq.shape[:2]
F=cv2.imread(fe,cv2.IMREAD_UNCHANGED).astype(np.float32)
if mk=='ALPHA': M=F[...,3]/255; F=F[...,:3]
else: F=F[...,:3]; M=cv2.imread(mk,0).astype(np.float32)/255
yaw,pitch=math.radians(c['yaw']),math.radians(c['pitch'])
f=np.array([math.sin(yaw)*math.cos(pitch),math.sin(pitch),-math.cos(yaw)*math.cos(pitch)]); r=np.cross(f,[0,1.,0]); r/=np.linalg.norm(r); up=np.cross(r,f)
u0,v0,u1,v1=c['rect']
X,Y=np.meshgrid(np.arange(W)+0.5,np.arange(H)+0.5)
yy=np.radians((X/W-0.5)*360); pp=np.radians((0.5-Y/H)*180)
d=np.stack([np.sin(yy)*np.cos(pp),np.sin(pp),-np.cos(yy)*np.cos(pp)],-1)
df=d@f; ok=df>0.1
a=(d@r)/np.maximum(df,1e-6)/c['tx']; b=(d@up)/np.maximum(df,1e-6)/c['ty']
U=((a+1)/2-u0)/(u1-u0); V=((1-b)/2-v0)/(v1-v0)
fx=(U*w-0.5).astype(np.float32); fy=(V*h-0.5).astype(np.float32)
ok&=(U>=0)&(U<=1)&(V>=0)&(V<=1)
col=cv2.remap(F,fx,fy,cv2.INTER_LINEAR); mm=cv2.remap(M,fx,fy,cv2.INTER_LINEAR)*ok
out=eq*(1-mm[...,None])+col*mm[...,None]
cv2.imwrite(pout,np.clip(out,0,255).astype(np.uint8)); print('pasted px',int((mm>0.5).sum()))
