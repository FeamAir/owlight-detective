# zoomview from an ESRGAN x4 crop of the pano: PANO_W PANO_H CROP_X4 x0 y0 px py tx ty r_src r_dst OUT
import sys, numpy as np
from PIL import Image
from scipy import ndimage
from zoomview import dirs, proj
a=sys.argv[1:]; Ww,Hh=int(a[0]),int(a[1]); cr=np.asarray(Image.open(a[2]).convert('RGB')).astype(np.float32)
x0,y0,px,py,tx,ty,rs,rd=map(float,a[3:11]); out=a[11]
yaw=(px+0.5)/Ww*360-180; pit=(0.5-(py+0.5)/Hh)*180
d0=np.array([np.sin(np.radians(yaw))*np.cos(np.radians(pit)),np.sin(np.radians(pit)),-np.cos(np.radians(yaw))*np.cos(np.radians(pit))])
ang=rs*360/Ww; f_px=rd/np.tan(np.radians(ang)); vfov=2*np.degrees(np.arctan(360/f_px)); ly,lp=yaw,pit
for _ in range(40):
    _,fr=dirs(ly,lp,vfov,4,4); x,y=proj(d0,fr)
    ly+=np.degrees(np.arctan((x-tx)/f_px))*0.9; lp-=np.degrees(np.arctan((y-ty)/f_px))*0.9
_,fr=dirs(ly,lp,vfov,4,4); print('lands at',proj(d0,fr),'vfov %.2f yaw %.3f pitch %.3f'%(vfov,ly,lp))
d,_=dirs(ly,lp,vfov)
yw=np.degrees(np.arctan2(d[...,0],-d[...,2])); pt=np.degrees(np.arctan2(d[...,1],np.hypot(d[...,0],d[...,2])))
X=np.mod(yw/360+0.5,1)*Ww-0.5; Y=(0.5-pt/180)*Hh-0.5
cx=(X-x0)*4+1.5; cy=(Y-y0)*4+1.5
print('crop use x %.0f..%.0f y %.0f..%.0f of %s'%(cx.min(),cx.max(),cy.min(),cy.max(),cr.shape[:2]))
o=np.stack([ndimage.map_coordinates(cr[...,c],[cy,cx],order=3,mode='nearest') for c in range(3)],-1)
from dirproj import eqsample
eq=np.asarray(Image.open(a[12]).convert('RGB')) if len(a)>12 else None
if eq is not None:
    lo=eqsample(eq,d,0.0); m=np.clip(np.minimum.reduce([cx-8,cy-8,cr.shape[1]-9-cx,cr.shape[0]-9-cy])/24,0,1)[...,None]
    o=o*m+lo*(1-m)
Image.fromarray(np.clip(o,0,255).astype(np.uint8)).save(out)
