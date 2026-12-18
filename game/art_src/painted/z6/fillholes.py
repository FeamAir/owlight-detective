# Fill the old places (doctor's window, bed, night table, side table) on the shell by cloning in texture space.
import sys, numpy as np, cv2
from pathlib import Path
from PIL import Image
from scipy import ndimage as nd
W=4096; H=2048; R=200.0
X0,X1,Y0,Y1,Z0,Z1=4.62,14.62,4.075,7.49,-83.62,-78.12
EYE=np.array([9.8,5.6,-81.0]); HEAD=45.0
base=np.asarray(Image.open('w/ida_base2.png').convert('RGB'),np.float32)
nz=np.load('w/ida_need3.npz'); holes=nz['holes']
mk=np.load('w/masks.npz')
ida=cv2.resize(mk['ida'].astype(np.uint8),(W,H),interpolation=cv2.INTER_NEAREST)>0
doc=cv2.resize(mk['doc'].astype(np.uint8),(W,H),interpolation=cv2.INTER_NEAREST)>0
hitbed=np.asarray(Image.open('w/ida_need2.png').convert('L'))>127
dirty=nd.binary_dilation(ida|doc|holes|np.load("w/hit.npy"),iterations=5)
PL={'N':(np.array([X0,Y1,Z0]),np.array([1,0,0.]),np.array([0,-1,0.]),X1-X0,Y1-Y0),
    'S':(np.array([X1,Y1,Z1]),np.array([-1,0,0.]),np.array([0,-1,0.]),X1-X0,Y1-Y0),
    'W':(np.array([X0,Y1,Z1]),np.array([0,0,-1.]),np.array([0,-1,0.]),Z1-Z0,Y1-Y0),
    'F':(np.array([X0,Y0,Z0]),np.array([1,0,0.]),np.array([0,0,1.]),X1-X0,Z1-Z0)}
def to_pix(Pw):
    v=Pw-EYE; yaw=np.degrees(np.arctan2(v[...,0],-v[...,2]))-HEAD; pit=np.degrees(np.arctan2(v[...,1],np.hypot(v[...,0],v[...,2])))
    return np.mod(yaw/360+0.5,1)*W-0.5,(0.5-pit/180)*H-0.5
def samp(img,x,y,order=1):
    pad=np.concatenate([img[:,-1:],img,img[:,:1]],1).astype(np.float32)
    if pad.ndim==2: return nd.map_coordinates(pad,[np.clip(y,0,H-1),x+1],order=order)
    return np.stack([nd.map_coordinates(pad[...,c],[np.clip(y,0,H-1),x+1],order=order) for c in range(3)],-1)
def grid(k):
    o,u,v,su,sv=PL[k]; nu,nv=int(su*R),int(sv*R)
    U,V=np.meshgrid((np.arange(nu)+0.5)/R,(np.arange(nv)+0.5)/R); return o+U[...,None]*u+V[...,None]*v
def clone(T,tgt,bad,p,axis):
    T=T.copy(); filled=np.zeros_like(tgt)
    if axis==0: T=T.transpose(1,0,2); tgt=tgt.T; bad=bad.T; filled=filled.T
    n=T.shape[1]
    for r in range(T.shape[0]):
        for c in np.nonzero(tgt[r])[0]:
            for k in range(1,60):
                done_=False
                for s in (k*p,-k*p):
                    cc=c+s
                    if 0<=cc<n and not bad[r,cc]: T[r,c]=T[r,cc]; filled[r,c]=True; done_=True; break
                if done_: break
    if axis==0: T=T.transpose(1,0,2); filled=filled.T
    return T,filled
TEX={}
for k,(p,axis) in {'N':(200,1)}.items():
    Pw=grid(k); x,y=to_pix(Pw)
    T=samp(base,x,y); tgt=samp(holes.astype(np.float32),x,y,0)>0.5; bad=samp(dirty.astype(np.float32),x,y,0)>0.5
    bad[:,int((7.0-X0)*R):int((9.25-X0)*R)]=True          # Ida's window band (moved) is never a source
    tgt=((Pw[...,0]>11.15)&(Pw[...,0]<13.12))|(tgt&((Pw[...,1]>Y0+0.95)|((Pw[...,0]>8.95)&(Pw[...,0]<10.9))|((Pw[...,0]>11.15)&(Pw[...,0]<13.3))))|((Pw[...,0]>9.04)&(Pw[...,0]<9.8)&(Pw[...,1]>Y0+1.6))   # on N: the old window band, all heights; the rest above the bed
    # texels the eye does not see (behind Ida's or the moved things) stay bad, never sources
    T2,f=clone(T,tgt,bad|tgt,p,axis)
    left=tgt&~f
    if left.any():
        T2=cv2.inpaint(T2.clip(0,255).astype(np.uint8),left.astype(np.uint8)*255,5,cv2.INPAINT_TELEA).astype(np.float32)
    TEX[k]=T2; print(k,'targets',tgt.sum(),'cloned',f.sum(),'telea',left.sum())
x=(np.arange(W)+0.5)/W*360-180+HEAD; y=90-(np.arange(H)+0.5)/H*180
Xr,Yr=np.meshgrid(np.radians(x),np.radians(y)); D=np.stack([np.sin(Xr)*np.cos(Yr),np.sin(Yr),-np.cos(Xr)*np.cos(Yr)],-1)
with np.errstate(divide='ignore',invalid='ignore'):
    T3=np.stack([np.where(D[...,a]>0,(hi-EYE[a])/D[...,a],(lo-EYE[a])/D[...,a]) for a,lo,hi in ((0,X0,X1),(1,Y0,Y1),(2,Z0,Z1))],-1)
tmin=T3.min(-1); ax=T3.argmin(-1); Pw=EYE+D*tmin[...,None]
sel={'N':(ax==2)&(D[...,2]<0)}
out=base.copy()
filled=np.zeros((H,W),bool)
front=np.load('w/hit.npy')|nd.binary_dilation(ida,iterations=1)
for k,s in sel.items():
    s=s&((((Pw[...,0]>11.15)&(Pw[...,0]<13.12)))|(holes&((Pw[...,1]>Y0+0.95)|((Pw[...,0]>8.95)&(Pw[...,0]<10.9))|((Pw[...,0]>11.15)&(Pw[...,0]<13.3))))|((Pw[...,0]>9.04)&(Pw[...,0]<9.8)&(Pw[...,1]>Y0+1.6))); s&=~nd.binary_dilation(ida&~((Pw[...,0]>9.04)&(Pw[...,0]<9.8)),iterations=2) if False else s; s&=~front; filled|=s; o,u,v,su,sv=PL[k]; q=Pw[s]-o; uu=(q@u)*R-0.5; vv=(q@v)*R-0.5
    out[s]=np.stack([nd.map_coordinates(TEX[k][...,c],[vv,uu],order=1,mode='nearest') for c in range(3)],-1)
m=nd.gaussian_filter(filled.astype(np.float32),3.0)[...,None]*filled[...,None]+0*filled[...,None]; m=np.maximum(m,0)
np.save('w/filled_N.npy',filled)
out=base*(1-m)+out*m
Image.fromarray(out.clip(0,255).astype(np.uint8)).save('w/ida_base3.png')
Image.fromarray(out.clip(0,255).astype(np.uint8)).resize((2048,1024)).save('w/ida_base3_v.jpg')
