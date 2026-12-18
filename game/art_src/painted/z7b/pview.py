# painted view of a patch frame from the current pano (patch_layers.yaml cam → PanoMath.cam_frame), bilinear
import sys, math, yaml, numpy as np, cv2
from PIL import Image
G='../wt6/game/'
VP=yaml.safe_load(open(G+'data/world/viewpoints.yaml'))
L=yaml.safe_load(open(G+'data/world/patch_layers.yaml'))['patches']
def pano_of(vp):
    s=open(G+'data/world/viewpoints.yaml').read()
    import re
    i=s.index(vp+':') if (vp+':') in s else s.index('id: '+vp)
    m=re.search(r'pan_[a-z0-9_]+', s[i:i+3000]); return m.group(0)
for name in sys.argv[1:]:
    lay,tgt=name.split('_at_')
    e=[x for x in L[lay]['shown_in'] if x.get('vp')==tgt][0]
    w,h=e['px']; c=e['cam']
    pano=pano_of(tgt); eq=cv2.imread(G+f'assets/pano/{pano}.jpg'); H,W=eq.shape[:2]
    yaw,pitch=math.radians(c['yaw']),math.radians(c['pitch'])
    f=np.array([math.sin(yaw)*math.cos(pitch),math.sin(pitch),-math.cos(yaw)*math.cos(pitch)])
    r=np.cross(f,[0,1.,0]); r/=np.linalg.norm(r); up=np.cross(r,f)
    u0,v0,u1,v1=c['rect']
    U,V=np.meshgrid((np.arange(w)+0.5)/w,(np.arange(h)+0.5)/h)
    X=(2*(u0+U*(u1-u0))-1)*c['tx']; Y=(1-2*(v0+V*(v1-v0)))*c['ty']
    d=f[None,None]+X[...,None]*r+Y[...,None]*up
    yy=np.degrees(np.arctan2(d[...,0],-d[...,2])); pp=np.degrees(np.arctan2(d[...,1],np.hypot(d[...,0],d[...,2])))
    mx=(((0.5+yy/360)%1)*W-0.5).astype(np.float32); my=((0.5-pp/180)*H-0.5).astype(np.float32)
    o=cv2.remap(eq,mx,my,cv2.INTER_CUBIC,borderMode=cv2.BORDER_WRAP)
    cv2.imwrite(f'w/pv_{name}.png',o)
    k=cv2.imread(f'/tmp/claude-0/z7/kit/{name}/painted.png')
    print(name,pano,(w,h),'diff vs kit',round(float(np.abs(o.astype(int)-k.astype(int)).mean()),1) if k is not None and k.shape==o.shape else '-')
