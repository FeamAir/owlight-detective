# cyl.py: a wax cylinder on the phonograph's mandrel under the reproducer arm (cu_mus_phono), end face with a blank label
import numpy as np, cv2
from PIL import Image
rng=np.random.default_rng(61)
def cylinder(a,x0,x1,yc,r,wax,label=(196,184,150),keep=None):
    o=a.copy(); H,W=a.shape[:2]; yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
    t=(yy-yc)/r                                           # -1 top .. 1 bottom
    body=((xx>=x0)&(xx<=x1)&(np.abs(t)<=1)).astype(np.float32)
    shade=np.clip(0.55+0.55*np.sqrt(np.clip(1-t*t,0,1))-0.25*t,0,1.3)
    spec=np.exp(-((t+0.45)/0.12)**2)*0.5
    grooves=1-0.06*(np.sin(xx*2.8)>0.6)
    col=np.array(wax,np.float32)*(shade*grooves)[...,None]+spec[...,None]*np.array([120,100,70])
    body=cv2.GaussianBlur(body,(0,0),0.6)
    o=o*(1-body[...,None])+col*body[...,None]
    # left end face: an ellipse with a plain label (the engine writes the year on the panorama only)
    ef=np.zeros((H,W),np.float32); cv2.ellipse(ef,(x0,yc),(max(2,int(r*0.35)),r),0,0,360,1,-1,cv2.LINE_AA)
    lb=np.zeros((H,W),np.float32); cv2.ellipse(lb,(x0,yc),(max(1,int(r*0.22)),int(r*0.62)),0,0,360,1,-1,cv2.LINE_AA)
    o=o*(1-ef[...,None])+np.array(wax,np.float32)*0.8*ef[...,None]
    o=o*(1-lb[...,None])+np.array(label,np.float32)*lb[...,None]
    # shadow under it on the case's lid
    sh=np.zeros((H,W),np.float32); cv2.rectangle(sh,(x0,yc+r),(x1+2,yc+r+3),1,-1); sh=cv2.GaussianBlur(sh,(0,0),1.2)*0.5
    o=o*(1-sh[...,None])
    m=np.maximum(np.maximum(body,ef),sh)
    if keep is not None:                                  # the arm stays in front
        o=o*(1-keep[...,None])+a*keep[...,None]; m=m*(1-keep)
    return np.clip(o,0,255),m
def arm_mask(a,box):
    x0,y0,x1,y1=box; L=a.mean(2); hsv=cv2.cvtColor(a.astype(np.uint8),cv2.COLOR_RGB2HSV)
    k=np.zeros(L.shape,np.float32)
    sub=((L>70)&(hsv[...,0]>=12)&(hsv[...,0]<=35))[y0:y1,x0:x1]
    k[y0:y1,x0:x1]=sub
    return cv2.GaussianBlur(cv2.dilate(k,np.ones((2,2),np.uint8)),(0,0),0.5)
if __name__=='__main__':
    a=np.asarray(Image.open('../wt8/game/assets/cu/cu_mus_phono.jpg').convert('RGB')).astype(np.float32)
    keep=arm_mask(a,(836,183,920,196))
    o,m=cylinder(a,856,904,190,9,(92,58,34),keep=keep)
    Image.fromarray(o.astype(np.uint8)).save('w/phono_base_cyl.png')
    Image.fromarray(o.astype(np.uint8)).crop((760,120,980,260)).resize((660,420),Image.LANCZOS).save('w/phono_cylz.png')
