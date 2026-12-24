# pv2.py PANO YAW PITCH TX TY W H OUT : perspective view (tangent half-extents TX, TY) of a painted equirect — same maths as pview
import sys, math, numpy as np, cv2
def view(eq,yaw,pitch,tx,ty,w,h,rect=(0,0,1,1)):
    H,W=eq.shape[:2]; yaw,pitch=math.radians(yaw),math.radians(pitch)
    f=np.array([math.sin(yaw)*math.cos(pitch),math.sin(pitch),-math.cos(yaw)*math.cos(pitch)])
    r=np.cross(f,[0,1.,0]); r/=np.linalg.norm(r); up=np.cross(r,f)
    u0,v0,u1,v1=rect
    U,V=np.meshgrid((np.arange(w)+0.5)/w,(np.arange(h)+0.5)/h)
    X=(2*(u0+U*(u1-u0))-1)*tx; Y=(1-2*(v0+V*(v1-v0)))*ty
    d=f[None,None]+X[...,None]*r+Y[...,None]*up
    yy=np.degrees(np.arctan2(d[...,0],-d[...,2])); pp=np.degrees(np.arctan2(d[...,1],np.hypot(d[...,0],d[...,2])))
    mx=(((0.5+yy/360)%1)*W-0.5).astype(np.float32); my=((0.5-pp/180)*H-0.5).astype(np.float32)
    return cv2.remap(eq,mx,my,cv2.INTER_CUBIC,borderMode=cv2.BORDER_WRAP)
if __name__=='__main__':
    p,yaw,pitch,tx,ty,w,h,out=sys.argv[1:9]
    eq=cv2.imread(f'../wt8/game/assets/pano/{p}.jpg')
    cv2.imwrite(out,view(eq,float(yaw),float(pitch),float(tx),float(ty),int(w),int(h)))
