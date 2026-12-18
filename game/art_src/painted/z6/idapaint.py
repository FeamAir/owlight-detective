# Ida's room: sequential eye views over the mirrored doctor's room -> w/ida_work.png (4096)
# idapaint.py prep NAME YAW PITCH FOV SIZE      -> idv/NAME_{init,mask,ctl_depth,ctl_edges}.png
# idapaint.py back NAME YAW PITCH FOV SIZE RES  -> paste RES into w/ida_work.png (+ w/ida_done.png)
import sys, numpy as np, cv2
sys.path.insert(0,'/home/user/owlight-detective/game/tools')
import pano_geom as pg
from pathlib import Path
from PIL import Image
from scipy import ndimage as nd
W=4096; H=2048
g=pg.load('VP-IDA-1',W,scene='house',pass_dir=Path('../wt6/builds/qa_pass/house')); HEAD=g.heading
WORK=Path('w/ida_work.png'); DONE=Path('w/ida_done.png')
if not WORK.exists():
    b2=cv2.imread('w/ida_base4.png'); hn=(np.load('w/ida_need3.npz')['holes']&~np.load('w/filled_N.npy')&~np.load('w/floor_sel.npy')).astype(np.uint8)*255
    sm=cv2.resize(b2,(1024,512),interpolation=cv2.INTER_AREA); hm=cv2.resize(hn,(1024,512))>0
    tel=cv2.resize(cv2.inpaint(sm,hm.astype(np.uint8)*255,9,cv2.INPAINT_TELEA),(W,H),interpolation=cv2.INTER_CUBIC)
    a_=cv2.GaussianBlur(hn.astype(np.float32)/255,(0,0),2)[...,None]
    cv2.imwrite(str(WORK),(b2*(1-a_)+tel*a_).astype(np.uint8))
work=np.asarray(Image.open(WORK).convert('RGB'),np.float32)
done=np.asarray(Image.open(DONE).convert('L'))>127 if DONE.exists() else np.zeros((H,W),bool)
P=np.nan_to_num(g.xyz); mesh=g.mesh
nz=np.load('w/ida_need3.npz')
bedI=np.all((P>=np.array([9.7,4.08,-84.0]))&(P<=np.array([11.2,4.075+1.3,-81.85])),-1)
ghost=np.zeros_like(bedI)
MODE=__import__('os').environ.get('MMODE','A1')
if MODE=='bed': M=nd.binary_dilation(bedI,iterations=4)
elif MODE=='C':
    bx=lambda lo,hi: np.all((P>=np.array(lo))&(P<=np.array(hi)),-1)
    M=nd.binary_dilation(nz['items'],iterations=2); done[:]=False
elif MODE=='C2':
    bx=lambda lo,hi: np.all((P>=np.array(lo))&(P<=np.array(hi)),-1)
    M=nd.binary_dilation(bx([8.7,4.075+0.6,-78.8],[9.75,4.075+1.95,-78.12]),iterations=8); done[:]=False
elif MODE=='D':
    M=nd.binary_dilation(nz['holes']&~np.load('w/filled_N.npy')&~np.load('w/floor_sel.npy')&(P[...,2]>-80.5),iterations=16); done[:]=False
elif MODE=='B':
    bx=lambda lo,hi: np.all((P>=np.array(lo))&(P<=np.array(hi)),-1)
    deskI=bx([13.1,4.0,-83.0],[14.5,5.2,-81.6])&(mesh>=6939)&(mesh<=6949)
    M=nz['items']|(bx([12.55,4.0,-83.7],[13.7,4.85,-81.2])&~deskI)
    M=nd.binary_dilation(M,iterations=3); done[:]=False
else: M=(nz['holes']&~np.load('w/filled_N.npy')&~np.load('w/floor_sel.npy'))|nz['items']|ghost
rng=np.nan_to_num(g.rng,nan=8.0)
def dirs(yaw,pitch,fov,S):
    y,p=np.radians(yaw),np.radians(pitch)
    f=np.array([np.sin(y)*np.cos(p),np.sin(p),-np.cos(y)*np.cos(p)]); r=np.cross(f,[0,1.,0]); r/=np.linalg.norm(r); u=np.cross(r,f)
    t=np.tan(np.radians(fov/2)); xs=(np.arange(S)+0.5-S/2)/(S/2)*t
    X,Y=np.meshgrid(xs,-xs); d=f+X[...,None]*r+Y[...,None]*u; return d/np.linalg.norm(d,axis=-1,keepdims=True),(f,r,u,t)
def pix(d):
    yaw=np.degrees(np.arctan2(d[...,0],-d[...,2]))-HEAD; pit=np.degrees(np.arcsin(np.clip(d[...,1],-1,1)))
    return np.mod(yaw/360+0.5,1)*W-0.5, (0.5-pit/180)*H-0.5
def samp(img,x,y,order=1):
    pad=np.concatenate([img[:,-1:],img,img[:,:1]],1).astype(np.float32)
    if pad.ndim==2: return nd.map_coordinates(pad,[np.clip(y,0,H-1),x+1],order=order)
    return np.stack([nd.map_coordinates(pad[...,c],[np.clip(y,0,H-1),x+1],order=order) for c in range(pad.shape[2])],-1)
def pano_dirs():
    x=(np.arange(W)+0.5)/W*360-180+HEAD; y=90-(np.arange(H)+0.5)/H*180
    X,Y=np.meshgrid(np.radians(x),np.radians(y)); return np.stack([np.sin(X)*np.cos(Y),np.sin(Y),-np.cos(X)*np.cos(Y)],-1)
a=sys.argv[1:]; mode,name=a[0],a[1]; yaw,pitch,fov,S=float(a[2]),float(a[3]),float(a[4]),int(a[5])
d,(f,r,u,t)=dirs(yaw,pitch,fov,S); x,y=pix(d); o=Path('idv')
if mode=='prep':
    init=samp(work,x,y); m=samp((M&~done).astype(np.float32),x,y,0)>0.5
    m=nd.binary_closing(m,iterations=3)
    dep=samp(rng,x,y,0)*(d@f); dn=np.clip(1-(dep-0.3)/(6.5-0.3),0,1)
    ms=samp(mesh.astype(np.float32),x,y,0)
    e=(np.abs(np.diff(ms,axis=0,prepend=ms[:1]))>0)|(np.abs(np.diff(ms,axis=1,prepend=ms[:,:1]))>0)
    e|=(np.abs(nd.sobel(dep,0))+np.abs(nd.sobel(dep,1)))>0.25
    ci=cv2.Canny(cv2.GaussianBlur(cv2.cvtColor(init.clip(0,255).astype(np.uint8),cv2.COLOR_RGB2GRAY),(5,5),0),50,120)>0
    e=np.where(nd.binary_dilation(m,iterations=8),e,ci)
    if MODE=='bed': e=ci
    Image.fromarray(init.clip(0,255).astype(np.uint8)).save(o/f'{name}_init.png')
    Image.fromarray((m*255).astype(np.uint8)).save(o/f'{name}_mask.png')
    Image.fromarray((dn*255).astype(np.uint8)).save(o/f'{name}_ctl_depth.png')
    Image.fromarray((e*255).astype(np.uint8)).save(o/f'{name}_ctl_edges.png')
    print('mask frac %.3f'%m.mean())
else:
    res=np.asarray(Image.open(a[6]).convert('RGB').resize((S,S),Image.LANCZOS),np.float32)
    vm=np.asarray(Image.open(o/f'{name}_mask.png').convert('L'),np.float32)/255
    D=pano_dirs(); z=D@f; ok=z>0.05
    px=np.where(ok,(D@r)/np.maximum(z,1e-3)/t*(S/2)+S/2-0.5,-10); py=np.where(ok,-(D@u)/np.maximum(z,1e-3)/t*(S/2)+S/2-0.5,-10)
    inside=ok&(px>2)&(px<S-3)&(py>2)&(py<S-3)
    ys,xs=np.nonzero(inside)
    col=np.stack([nd.map_coordinates(res[...,c],[py[ys,xs],px[ys,xs]],order=1) for c in range(3)],-1)
    mv=nd.map_coordinates(nd.gaussian_filter(vm,3),[py[ys,xs],px[ys,xs]],order=1)
    edge=np.minimum.reduce([px[ys,xs],py[ys,xs],S-1-px[ys,xs],S-1-py[ys,xs]])
    wgt=np.clip(mv,0,1)*np.clip(edge/40,0,1)
    work[ys,xs]=work[ys,xs]*(1-wgt[:,None])+col*wgt[:,None]
    core=(edge>S*0.25)&(mv>0.5)
    done[ys[core],xs[core]]=True
    Image.fromarray(work.clip(0,255).astype(np.uint8)).save(WORK); Image.fromarray((done*255).astype(np.uint8)).save(DONE)
    print('pasted',len(ys),'core',core.sum())
