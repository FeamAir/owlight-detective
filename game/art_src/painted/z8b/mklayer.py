# mklayer.py NEW MASK OUT W H [FEATHER]: RGBA layer = NEW where MASK (feathered inward), cropped to W×H
import sys, numpy as np, cv2
from PIL import Image
new,mask,out,W,H=sys.argv[1],sys.argv[2],sys.argv[3],int(sys.argv[4]),int(sys.argv[5]); fe=float(sys.argv[6]) if len(sys.argv)>6 else 2.0
n=np.asarray(Image.open(new).convert('RGB').resize(Image.open(mask).size,Image.LANCZOS))[:H,:W]
m=np.asarray(Image.open(mask).convert('L')).astype(np.float32)[:H,:W]/255
m=cv2.erode(m,np.ones((3,3),np.uint8)); m=cv2.GaussianBlur(m,(0,0),fe)
a=np.dstack([n,(np.clip(m,0,1)*255).astype(np.uint8)])
Image.fromarray(a,'RGBA').save(out,optimize=True)
