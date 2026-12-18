# North wall above the wainscot: the cloned patches over the old window/bed showed as blotchy rectangles (QA z6 r1 М-3).
# Texture space of the N wall (200 texels = 1 m = one stripe repeat); stage 1 writes the texture to look at.
import sys, numpy as np, cv2
from PIL import Image
from scipy import ndimage as nd
W=4096; H=2048; R=200.0
X0,X1,Y0,Y1,Z0,Z1=4.62,14.62,4.075,7.49,-83.62,-78.12
EYE=np.array([9.8,5.6,-81.0]); HEAD=45.0
src=sys.argv[1]
base=np.asarray(Image.open(src).convert('RGB'),np.float32)
def to_pix(Pw):
    v=Pw-EYE; yaw=np.degrees(np.arctan2(v[...,0],-v[...,2]))-HEAD; pit=np.degrees(np.arctan2(v[...,1],np.hypot(v[...,0],v[...,2])))
    return np.mod(yaw/360+0.5,1)*W-0.5,(0.5-pit/180)*H-0.5
def samp(img,x,y,order=1):
    pad=np.concatenate([img[:,-1:],img,img[:,:1]],1).astype(np.float32)
    return np.stack([nd.map_coordinates(pad[...,c],[np.clip(y,0,H-1),x+1],order=order) for c in range(3)],-1)
o=np.array([X0,Y1,Z0]); u=np.array([1,0,0.]); v=np.array([0,-1,0.])
nu,nv=int((X1-X0)*R),int((Y1-Y0)*R)
U,V=np.meshgrid((np.arange(nu)+0.5)/R,(np.arange(nv)+0.5)/R); Pw=o+U[...,None]*u+V[...,None]*v
x,y=to_pix(Pw); T=samp(base,x,y)
np.save('w/Ntex.npy',T)
Image.fromarray(T.clip(0,255).astype(np.uint8)).save('w/Ntex.png')
print(T.shape)
if len(sys.argv) > 2:
    # stage 2: the clean stripe repeat (texels 1500–1900) carried over the patched band 885–1500, rows 30–492
    c0,c1,r0,r1,P=885,1500,30,492,200
    ref=np.stack([T[:,1500+k*P:1500+(k+1)*P] for k in range(2)],0); prof=np.median(ref,0)       # (rows, 200, 3)
    S=T.copy(); cols=np.arange(c0,c1); ph=(cols-1500)%P
    syn=prof[:,ph]
    # keep the light of the wall: low-frequency level of the clean side, eased into the old level near the curtain
    lv=lambda a: nd.gaussian_filter(a.mean(-1),(25,0))
    gain=(lv(T[:,1500:1700]).mean(1,keepdims=True)/np.maximum(lv(prof).mean(1,keepdims=True),1))
    syn=syn*gain[...,None]
    w=np.ones((nv,len(cols)),np.float32); w[:r0]=0; w[r1:]=0
    w=nd.gaussian_filter(w,(2,0)); e=np.clip((cols-c0)/12,0,1)[None,:]; w*=e
    S[:,c0:c1]=T[:,c0:c1]*(1-w[...,None])+syn*w[...,None]
    Image.fromarray(S.clip(0,255).astype(np.uint8)).save('w/Ntex_fix.png')
    # back into the panorama: pixels whose ray meets the N wall inside the band
    xs=(np.arange(W)+0.5)/W*360-180+HEAD; ys=90-(np.arange(H)+0.5)/H*180
    Xr,Yr=np.meshgrid(np.radians(xs),np.radians(ys)); D=np.stack([np.sin(Xr)*np.cos(Yr),np.sin(Yr),-np.cos(Xr)*np.cos(Yr)],-1)
    with np.errstate(divide='ignore',invalid='ignore'):
        T3=np.stack([np.where(D[...,a]>0,(hi-EYE[a])/D[...,a],(lo-EYE[a])/D[...,a]) for a,lo,hi in ((0,X0,X1),(1,Y0,Y1),(2,Z0,Z1))],-1)
    tm=T3.min(-1); ax=T3.argmin(-1); Q=EYE+D*tm[...,None]
    uu=(Q[...,0]-X0)*R-0.5; vv=(Y1-Q[...,1])*R-0.5
    s=(ax==2)&(D[...,2]<0)&(uu>=c0-1)&(uu<c1)&(vv>=r0-3)&(vv<r1+3)
    out=base.copy()
    out[s]=np.stack([nd.map_coordinates(S[...,c],[vv[s],uu[s]],order=1,mode='nearest') for c in range(3)],-1)
    Image.fromarray(out.clip(0,255).astype(np.uint8)).save(sys.argv[2],quality=95)
    print('pixels',s.sum())
