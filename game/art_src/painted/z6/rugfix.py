# The red rug scrap by Ida's night table (QA z6 r1 М-4, a leftover of the doctor's bedside rug): floorboards cloned along x.
import sys, numpy as np
from PIL import Image
from scipy import ndimage as nd
W=4096; H=2048; R=200.0
X0,X1,Y0,Z0,Z1=4.62,14.62,4.075,-83.62,-78.12
EYE=np.array([9.8,5.6,-81.0]); HEAD=45.0
work=np.asarray(Image.open(sys.argv[1]).convert('RGB'),np.float32)
def to_pix(Pw):
    v=Pw-EYE; yaw=np.degrees(np.arctan2(v[...,0],-v[...,2]))-HEAD; pit=np.degrees(np.arctan2(v[...,1],np.hypot(v[...,0],v[...,2])))
    return np.mod(yaw/360+0.5,1)*W-0.5,(0.5-pit/180)*H-0.5
def samp(img,x,y):
    pad=np.concatenate([img[:,-1:],img,img[:,:1]],1)
    return np.stack([nd.map_coordinates(pad[...,c],[np.clip(y,0,H-1),x+1],order=1) for c in range(3)],-1)
nu,nv=int((X1-X0)*R),int((Z1-Z0)*R)
U,V=np.meshgrid((np.arange(nu)+0.5)/R,(np.arange(nv)+0.5)/R)
Pw=np.stack([X0+U,np.full_like(U,Y0),Z0+V],-1); x,y=to_pix(Pw)
T=samp(work,x,y); Image.fromarray(T.clip(0,255).astype(np.uint8)).save('w/Ftex.png')
if len(sys.argv)>2:
    bx0,bx1,bz0,bz1=[float(a) for a in sys.argv[3].split(',')]   # target box on the floor, metres
    sx=float(sys.argv[4])                                         # clone shift along x, metres
    tgt=(Pw[...,0]>bx0)&(Pw[...,0]<bx1)&(Pw[...,2]>bz0)&(Pw[...,2]<bz1)
    r,c=np.nonzero(tgt); S=T.copy(); S[r,c]=T[r,np.clip(c+int(sx*R),0,nu-1)]
    # light level of the surroundings (normalized blur without the box) over the cloned boards
    ok=(~nd.binary_dilation(tgt,iterations=6)).astype(np.float32)
    lt=np.stack([nd.gaussian_filter(T[...,k]*ok,30)/np.maximum(nd.gaussian_filter(ok,30),1e-3) for k in range(3)],-1)
    ls=np.stack([nd.gaussian_filter(S[...,k],30) for k in range(3)],-1)
    g=np.clip(lt/np.maximum(ls,1),0.5,2.0); S=np.where(tgt[...,None],S*g,S)
    xx=(np.arange(W)+0.5)/W*360-180+HEAD; yy=90-(np.arange(H)+0.5)/H*180
    Xr,Yr=np.meshgrid(np.radians(xx),np.radians(yy)); D=np.stack([np.sin(Xr)*np.cos(Yr),np.sin(Yr),-np.cos(Xr)*np.cos(Yr)],-1)
    with np.errstate(divide='ignore',invalid='ignore'): t=(Y0-EYE[1])/D[...,1]
    Pf=EYE+D*t[...,None]
    sel=(D[...,1]<0)&(Pf[...,0]>bx0)&(Pf[...,0]<bx1)&(Pf[...,2]>bz0)&(Pf[...,2]<bz1)
    excl=np.zeros((H,W),bool)
    if len(sys.argv)>5: excl=np.asarray(Image.open(sys.argv[5]).convert('L'))>127   # things standing on the floor
    sel&=~excl
    uu=(Pf[sel][:,0]-X0)*R-0.5; vv=(Pf[sel][:,2]-Z0)*R-0.5
    out=work.copy(); out[sel]=np.stack([nd.map_coordinates(S[...,c],[vv,uu],order=1,mode='nearest') for c in range(3)],-1)
    m=(nd.gaussian_filter(sel.astype(np.float32),4.0)*sel)[...,None]
    Image.fromarray((work*(1-m)+out*m).clip(0,255).astype(np.uint8)).save(sys.argv[2],quality=95)
    print('floor px',sel.sum())
