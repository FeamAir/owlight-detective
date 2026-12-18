# The sewing box on the armchair read as a device with two red lights (QA z6 r1 М-2): the glowing red blobs on the lid
# lining are painted out (lining colour), the red reel inside is dulled to a thread colour.
import numpy as np, cv2, sys; sys.path.insert(0,'.')
from viewedit import view, back
from PIL import Image
eq=np.asarray(Image.open(sys.argv[1]).convert('RGB')).astype(np.float32)
P=(99,-19,16,800,600)
v=view(eq,*P)
r,g,b=v[...,0],v[...,1],v[...,2]
red=(r>120)&(r>g*1.9)&(r>b*1.9)
halo=(r-g>36)
lid=np.zeros(red.shape,bool); lid[100:240,440:620]=True
blob=cv2.dilate((halo&lid).astype(np.uint8),np.ones((7,7),np.uint8))
out=cv2.inpaint(v.clip(0,255).astype(np.uint8),blob*255,9,cv2.INPAINT_TELEA).astype(np.float32)
reel=np.zeros(red.shape,bool); reel[260:330,300:480]=True
rm=cv2.GaussianBlur(cv2.dilate((red&reel).astype(np.uint8),np.ones((5,5),np.uint8)).astype(np.float32),(0,0),2)[...,None]
dull=out.mean(2,keepdims=True)*np.array([1.15,0.95,0.8])*0.9
out=out*(1-rm)+dull*rm
m=np.clip(cv2.GaussianBlur((blob>0).astype(np.float32),(0,0),2)+rm[...,0],0,1)
res=back(eq,out,m,P[0],P[1],P[2])
Image.fromarray(res.clip(0,255).astype(np.uint8)).save(sys.argv[2],quality=95)
Image.fromarray(view(res,*P).clip(0,255).astype(np.uint8)).save('w/sew_v2.png')
