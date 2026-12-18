# Perspective view of an equirect panorama and the way back (edit a view, write only the masked pixels back).
import numpy as np, math, cv2
def _basis(yaw,pitch):
    y,pt=math.radians(yaw),math.radians(pitch)
    f=np.array([math.sin(y)*math.cos(pt),math.sin(pt),-math.cos(y)*math.cos(pt)]);r=np.cross(f,[0,1,0]);r/=np.linalg.norm(r);u=np.cross(r,f)
    return f,r,u
def view(eq,yaw,pitch,hf,W,H):
    EH,EW=eq.shape[:2]; f,r,u=_basis(yaw,pitch)
    tx=math.tan(math.radians(hf)/2);ty=tx*H/W
    X,Y=np.meshgrid((2*(np.arange(W)+.5)/W-1)*tx,(1-2*(np.arange(H)+.5)/H)*ty)
    d=f+X[...,None]*r+Y[...,None]*u
    yy=np.degrees(np.arctan2(d[...,0],-d[...,2]));pp=np.degrees(np.arctan2(d[...,1],np.hypot(d[...,0],d[...,2])))
    mx=((0.5+yy/360)%1)*EW-0.5; my=(0.5-pp/180)*EH-0.5
    return cv2.remap(eq.astype(np.float32),mx.astype(np.float32),my.astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_WRAP)
def back(eq,img,mask,yaw,pitch,hf):
    H,W=img.shape[:2]; EH,EW=eq.shape[:2]; f,r,u=_basis(yaw,pitch)
    tx=math.tan(math.radians(hf)/2);ty=tx*H/W
    xs=(np.arange(EW)+0.5)/EW*360-180; ys=90-(np.arange(EH)+0.5)/EH*180
    Xr,Yr=np.meshgrid(np.radians(xs),np.radians(ys)); D=np.stack([np.sin(Xr)*np.cos(Yr),np.sin(Yr),-np.cos(Xr)*np.cos(Yr)],-1)
    df=D@f; ok=df>0.2
    with np.errstate(divide='ignore',invalid='ignore'):
        U=((D@r)/df/tx+1)/2*W-0.5; V=(1-(D@u)/df/ty)/2*H-0.5
    U[~ok]=-10; V[~ok]=-10
    src=np.dstack([img.astype(np.float32),mask.astype(np.float32)])
    s=cv2.remap(src,U.astype(np.float32),V.astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT,borderValue=0)
    a=s[...,3:4]; return eq*(1-a)+s[...,:3]*a
