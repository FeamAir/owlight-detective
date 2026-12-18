# The photo on Ida's night table in the panorama showed a woman's face; the close-up's photo (a man bent over a workbench)
# is put into the pano frame, at pano sharpness.
import numpy as np, cv2, sys; sys.path.insert(0,'.')
from viewedit import view, back
from PIL import Image
eq=np.asarray(Image.open(sys.argv[1]).convert('RGB')).astype(np.float32)
P=(306.2,-18.5,8,800,600)
v=view(eq,*P)
cu=np.asarray(Image.open('w/cu_ida_bedside_r2.png').convert('RGB')).astype(np.float32)
ph=cu[268:368,832:922]
x0,y0,x1,y1=290,130,560,450
ph=cv2.resize(ph,(x1-x0,y1-y0),interpolation=cv2.INTER_CUBIC)
ph=cv2.resize(cv2.resize(ph,(30,36),interpolation=cv2.INTER_AREA),(x1-x0,y1-y0),interpolation=cv2.INTER_CUBIC)   # pano detail
ph=ph*(v[y0:y1,x0:x1].mean((0,1))/np.maximum(ph.mean((0,1)),1))**0.5*0.95
out=v.copy(); out[y0:y1,x0:x1]=ph
m=np.zeros(v.shape[:2],np.float32); m[y0:y1,x0:x1]=1; m=cv2.GaussianBlur(m,(0,0),3)*m
res=back(eq,out,m,P[0],P[1],P[2])
Image.fromarray(res.clip(0,255).astype(np.uint8)).save(sys.argv[2],quality=95)
Image.fromarray(view(res,*P).clip(0,255).astype(np.uint8)).save('w/photo_v2.png')
