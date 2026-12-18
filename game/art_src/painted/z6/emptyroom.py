# Ida step 1 (no generation): the mirrored doctor's room emptied of the doctor's things, the window moved to WIN_X 8.1.
# In wall/floor texture space (same eye for both rooms, so mir -> texture -> pano is the identity where nothing moves).
import sys, numpy as np, cv2
sys.path.insert(0,'/home/user/owlight-detective/game/tools')
import pano_geom as pg
from pathlib import Path
from PIL import Image
from scipy import ndimage as nd
W=4096; H=2048; R=200.0                       # texels per metre
X0,X1,Y0,Y1,Z0,Z1=4.62,14.62,4.075,7.49,-83.62,-78.12
EYE=np.array([9.8,5.6,-81.0]); HEAD=45.0
mir=np.asarray(Image.open('w/mir_base.png').convert('RGB'),np.float32)
mk=np.load('w/masks.npz'); doc=cv2.resize(mk['doc'].astype(np.uint8),(W,H),interpolation=cv2.INTER_NEAREST)>0
g=pg.load('VP-IDA-1',W,scene='house',pass_dir=Path('../wt6/builds/qa_pass/house'))
# the doc mask is the doctor's things seen in the mirror; keep the pendant lamp, the door and the window (moved below)
def to_pix(Pw):
    v=Pw-EYE; yaw=np.degrees(np.arctan2(v[...,0],-v[...,2]))-HEAD; pit=np.degrees(np.arctan2(v[...,1],np.hypot(v[...,0],v[...,2])))
    return np.mod(yaw/360+0.5,1)*W-0.5,(0.5-pit/180)*H-0.5
def samp(img,x,y,order=1):
    pad=np.concatenate([img[:,-1:],img,img[:,:1]],1).astype(np.float32)
    if pad.ndim==2: return nd.map_coordinates(pad,[np.clip(y,0,H-1),x+1],order=order)
    return np.stack([nd.map_coordinates(pad[...,c],[np.clip(y,0,H-1),x+1],order=order) for c in range(3)],-1)
occ=nd.binary_dilation(doc,iterations=4).astype(np.float32)
# planes: name -> (origin, u axis, v axis, size_u, size_v); texture rows = v (top=high y for walls)
PL={'N':(np.array([X0,Y1,Z0]),np.array([1,0,0.]),np.array([0,-1,0.]),X1-X0,Y1-Y0),
    'S':(np.array([X1,Y1,Z1]),np.array([-1,0,0.]),np.array([0,-1,0.]),X1-X0,Y1-Y0),
    'E':(np.array([X1,Y1,Z0]),np.array([0,0,1.]),np.array([0,-1,0.]),Z1-Z0,Y1-Y0),
    'W':(np.array([X0,Y1,Z1]),np.array([0,0,-1.]),np.array([0,-1,0.]),Z1-Z0,Y1-Y0),
    'F':(np.array([X0,Y0,Z0]),np.array([1,0,0.]),np.array([0,0,1.]),X1-X0,Z1-Z0)}
def grid(k):
    o,u,v,su,sv=PL[k]; nu,nv=int(su*R),int(sv*R)
    U,V=np.meshgrid((np.arange(nu)+0.5)/R,(np.arange(nv)+0.5)/R); return o+U[...,None]*u+V[...,None]*v
tex={}; tocc={}
for k in PL:
    Pw=grid(k); x,y=to_pix(Pw); tex[k]=samp(mir,x,y); tocc[k]=samp(occ,x,y,0)>0.5
def u_of(k,xw):  # wall N: texel column of world x
    return int(round((xw-X0)*R))
# ---- the window: doctor's at x 9.8 -> Ida's at 8.1 (north wall), with its curtains; the old place becomes wall
T=tex['N']; O=tocc['N']; band=0.98
a0,a1=u_of('N',9.8-band),u_of('N',9.8+band); b0=u_of('N',8.1-band)
newT=T.copy(); newO=O.copy()
newT[:,b0:b0+(a1-a0)]=T[:,a0:a1]; newO[:,b0:b0+(a1-a0)]=False
# in the moved band only the doctor's night table (source x 10.45..11.0, below 1.15 m) is not Ida's
nt_rows=np.arange(O.shape[0])[:,None]>=int(round((Y1-(4.075+1.15))*R))
src_nt=np.zeros_like(O); src_nt[:,u_of('N',10.45):u_of('N',11.0)]=True
newO[:,b0:b0+(a1-a0)]=(O&src_nt&nt_rows)[:,a0:a1]
fill=np.zeros_like(O); fill[:,b0+(a1-a0):a1]=True
win=np.zeros_like(O); win[:,b0:b0+(a1-a0)]=True
# curtains of the doctor (dark green) -> Ida's faded brown
cur=np.zeros_like(O)
for c in (8.1-0.75,8.1+0.75): cur[:,u_of('N',c-0.2):u_of('N',c+0.2)]=True
L=newT.mean(-1,keepdims=True); hsv=cv2.cvtColor(newT.clip(0,255).astype(np.uint8),cv2.COLOR_RGB2HSV)
green=cur&(hsv[...,0]>25)&(hsv[...,0]<95)
gm=nd.gaussian_filter(green.astype(np.float32),1.5)[...,None]
newT=newT*(1-gm)+(L*np.array([1.25,0.95,0.72])*1.05)*gm
tex['N']=newT; tocc['N']=newO|fill
np.savez_compressed('w/emptytex.npz',**{k:tex[k].astype(np.uint8) for k in tex})
# ---- back to the pano: every pixel whose ray hits the shell where it was occluded / moved
x=(np.arange(W)+0.5)/W*360-180+HEAD; y=90-(np.arange(H)+0.5)/H*180
Xr,Yr=np.meshgrid(np.radians(x),np.radians(y)); D=np.stack([np.sin(Xr)*np.cos(Yr),np.sin(Yr),-np.cos(Xr)*np.cos(Yr)],-1)
with np.errstate(divide='ignore',invalid='ignore'):
    ts=[]
    for ax,lo,hi in ((0,X0,X1),(1,Y0,Y1),(2,Z0,Z1)):
        t=np.where(D[...,ax]>0,(hi-EYE[ax])/D[...,ax],(lo-EYE[ax])/D[...,ax]); ts.append(t)
    T3=np.stack(ts,-1); tmin=T3.min(-1); ax=T3.argmin(-1)
Pw=EYE+D*tmin[...,None]
out=mir.copy(); changed=np.zeros((H,W),bool)
def put(k,sel):
    o,u,v,su,sv=PL[k]; q=Pw[sel]-o; uu=(q@u)*R-0.5; vv=(q@v)*R-0.5
    t=tex[k].astype(np.float32); return np.stack([nd.map_coordinates(t[...,c],[vv,uu],order=1,mode='nearest') for c in range(3)],-1)
wallsel={'N':(ax==2)&(D[...,2]<0),'S':(ax==2)&(D[...,2]>0),'E':(ax==0)&(D[...,0]>0),'W':(ax==0)&(D[...,0]<0),'F':(ax==1)&(D[...,1]<0)}
lampm=(g.mesh>=0)&False
P=np.nan_to_num(g.xyz); lamp=(P[...,1]>6.8)&(P[...,0]>5.2)&(P[...,0]<14.0)&(P[...,2]>-83.2)&(P[...,2]<-78.5)
# only the window move here: the north-wall band (old and new place) is re-sampled from the moved texture; what
# the doctor's things hid there, and the old window's place, are left to the painting (need mask)
NEED=np.zeros((H,W),bool)
sel=wallsel['N']&~lamp; xw=Pw[...,0]; s=sel&(xw>8.1-band-0.05)&(xw<9.8+band+0.05)
out[s]=put('N',s); changed|=s
o_,u_,v_,su,sv=PL['N']; q=Pw[s]-o_; uu=(q@u_)*R-0.5; vv=(q@v_)*R-0.5
NEED[s]=nd.map_coordinates(tocc['N'].astype(np.float32),[vv,uu],order=0,mode='nearest')>0.5
NEED|=doc&~lamp&~s
m=nd.gaussian_filter(changed.astype(np.float32),1.0)[...,None]
out=mir*(1-m)+out*m
Image.fromarray(out.clip(0,255).astype(np.uint8)).save('w/ida_base.png')
Image.fromarray((NEED*255).astype(np.uint8)).save('w/ida_need.png')
v=out.copy(); v[NEED]=v[NEED]*0.4+np.array([255,0,0])*0.6
Image.fromarray(v.clip(0,255).astype(np.uint8)).resize((2048,1024)).save('w/ida_base_v.jpg')
