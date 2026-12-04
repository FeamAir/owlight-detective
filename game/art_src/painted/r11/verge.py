import numpy as np
from PIL import Image
from scipy import ndimage
from geo import pano_dirs
D=np.asarray(Image.open('d2.png').convert('RGB'),np.float32)
O=np.asarray(Image.open('../r13/f7.jpg').convert('RGB'),np.float32)
pil=np.load('d1.jpg.pil.npy')
X0,Y0,X1,Y1=380,1030,1420,1700
d=pano_dirs('A2',X0,Y0,X1,Y1)
t=np.where(d[...,1]<-1e-4,1.6/np.maximum(-d[...,1],1e-4),np.inf)
wx=-5+d[...,0]*t; wz=-47+d[...,2]*t
ax=np.abs(wx)
wv=np.clip((ax-2.35)/0.3,0,1)*np.isfinite(t)*np.clip((-wz-3)/2,0,1)*np.clip((44.0+wz)/1.5,0,1)
wv=wv*(1-ndimage.binary_dilation(pil[Y0:Y1,X0:X1]>0.05,iterations=4))
wv=ndimage.gaussian_filter(wv.astype(np.float32),1.2)
reg=D[Y0:Y1,X0:X1]; org=O[Y0:Y1,X0:X1]
D[Y0:Y1,X0:X1]=reg*(1-wv[...,None])+org*wv[...,None]
Image.fromarray(np.clip(D,0,255).astype(np.uint8)).save('d3.png')
