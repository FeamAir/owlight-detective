# A view of a pano from its eye, aimed so that a pano point lands on a given picture point at a given size.
import sys, numpy as np
from PIL import Image
from dirproj import eqsample
def dirs(yaw,pitch,vfov,W=1600,H=720):
    y,p=np.radians(yaw),np.radians(pitch)
    f=np.array([np.sin(y)*np.cos(p),np.sin(p),-np.cos(y)*np.cos(p)])
    r=np.cross(f,[0,1.,0]); r/=np.linalg.norm(r); u=np.cross(r,f)
    t=np.tan(np.radians(vfov/2)); xs=(np.arange(W)+0.5-W/2)/(H/2)*t; ys=-(np.arange(H)+0.5-H/2)/(H/2)*t
    X,Y=np.meshgrid(xs,ys); return f[None,None]+X[...,None]*r+Y[...,None]*u, (f,r,u,t)
def proj(d,fr,W=1600,H=720):
    f,r,u,t=fr; z=d@f; return (d@r)/z/t*(H/2)+W/2, -(d@u)/z/t*(H/2)+H/2
def view(pano,px,py,tx,ty,r_src,r_dst,out):
    eq=np.asarray(Image.open(pano).convert('RGB')); Hh,Ww=eq.shape[:2]
    yaw=(px+0.5)/Ww*360-180; pit=(0.5-(py+0.5)/Hh)*180
    d0=np.array([np.sin(np.radians(yaw))*np.cos(np.radians(pit)),np.sin(np.radians(pit)),-np.cos(np.radians(yaw))*np.cos(np.radians(pit))])
    ang=r_src*360/Ww; f_px=r_dst/np.tan(np.radians(ang)); vfov=2*np.degrees(np.arctan(360/f_px))
    ly,lp=yaw,pit
    for _ in range(30):
        _,fr=dirs(ly,lp,vfov,4,4)
        x,y=proj(d0,fr)
        ly+=np.degrees(np.arctan((x-tx)/f_px))*0.9; lp-=np.degrees(np.arctan((y-ty)/f_px))*0.9
    _,fr=dirs(ly,lp,vfov,4,4); print('lands at',proj(d0,fr),'vfov %.2f'%vfov)
    d,_=dirs(ly,lp,vfov)
    Image.fromarray(np.clip(eqsample(eq,d,0.0),0,255).astype(np.uint8)).save(out)
if __name__=='__main__':
    a=sys.argv[1:]; view(a[0],*map(float,a[1:7]),a[7])
