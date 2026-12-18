# Floorboards where the doctor's bed stood: cloned along x from the clean floor of the same rows, on top of ida_work.png
import numpy as np, cv2
from PIL import Image
from scipy import ndimage as nd
import sys
sys.path.insert(0,'.')
W=4096; H=2048; R=200.0
X0,X1,Y0,Z0,Z1=4.62,14.62,4.075,-83.62,-78.12
EYE=np.array([9.8,5.6,-81.0]); HEAD=45.0
work=np.asarray(Image.open('w/ida_base3.png').convert('RGB'),np.float32)
mk=np.load('w/masks.npz')
ida=cv2.resize(mk['ida'].astype(np.uint8),(W,H),interpolation=cv2.INTER_NEAREST)>0
doc=cv2.resize(mk['doc'].astype(np.uint8),(W,H),interpolation=cv2.INTER_NEAREST)>0
dirty=nd.binary_dilation(ida|doc,iterations=6)
def to_pix(Pw):
    v=Pw-EYE; yaw=np.degrees(np.arctan2(v[...,0],-v[...,2]))-HEAD; pit=np.degrees(np.arctan2(v[...,1],np.hypot(v[...,0],v[...,2])))
    return np.mod(yaw/360+0.5,1)*W-0.5,(0.5-pit/180)*H-0.5
def samp(img,x,y,order=1):
    pad=np.concatenate([img[:,-1:],img,img[:,:1]],1).astype(np.float32)
    if pad.ndim==2: return nd.map_coordinates(pad,[np.clip(y,0,H-1),x+1],order=order)
    return np.stack([nd.map_coordinates(pad[...,c],[np.clip(y,0,H-1),x+1],order=order) for c in range(3)],-1)
nu,nv=int((X1-X0)*R),int((-81.0-Z0)*R)
U,V=np.meshgrid((np.arange(nu)+0.5)/R,(np.arange(nv)+0.5)/R)
Pw=np.stack([X0+U,np.full_like(U,Y0),Z0+V],-1); x,y=to_pix(Pw)
T=samp(work,x,y); bad=samp(dirty.astype(np.float32),x,y,0)>0.5
tx=(Pw[...,0]>11.12)&(Pw[...,0]<14.55)&((Pw[...,2]<-81.86)|((Pw[...,0]>12.68)&(Pw[...,2]<-81.2)))
bad|=tx; bad|=(Pw[...,0]>7.55)&(Pw[...,0]<12.65)&(Pw[...,2]>-81.85)   # the rug is never a source
p=int(2.05*R)
for r in range(nv):
    for c in np.nonzero(tx[r])[0]:
        for k in range(1,6):
            ok=False
            for s in (-k*p,k*p):
                cc=c+s
                if 0<=cc<nu and not bad[r,cc]: T[r,c]=T[r,cc]; ok=True; break
            if ok: break
# back to the pano: floor pixels whose floor point is in the target box and not covered by Ida's things
xx=(np.arange(W)+0.5)/W*360-180+HEAD; yy=90-(np.arange(H)+0.5)/H*180
Xr,Yr=np.meshgrid(np.radians(xx),np.radians(yy)); D=np.stack([np.sin(Xr)*np.cos(Yr),np.sin(Yr),-np.cos(Xr)*np.cos(Yr)],-1)
with np.errstate(divide='ignore',invalid='ignore'): t=(Y0-EYE[1])/D[...,1]
Pf=EYE+D*t[...,None]
sel=(D[...,1]<0)&(Pf[...,0]>11.12)&(Pf[...,0]<14.55)&((Pf[...,2]<-81.86)|((Pf[...,0]>12.68)&(Pf[...,2]<-81.2)))&(Pf[...,2]>Z0)&~nd.binary_dilation(ida,iterations=1)
uu=(Pf[sel][:,0]-X0)*R-0.5; vv=(Pf[sel][:,2]-Z0)*R-0.5
out=work.copy(); out[sel]=np.stack([nd.map_coordinates(T[...,c],[vv,uu],order=1,mode='nearest') for c in range(3)],-1)
m=nd.gaussian_filter(sel.astype(np.float32),1.5)[...,None]
Image.fromarray((work*(1-m)+out*m).clip(0,255).astype(np.uint8)).save('w/ida_base4.png'); np.save('w/floor_sel.npy',sel)
print('floor px',sel.sum())
