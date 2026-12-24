# grade.py IN OUT LIFT WARM : lift the deep shadows (LIFT 0..1), warm them a little, add fine grain
import sys, numpy as np, cv2
from PIL import Image
src,dst,lift,warm=sys.argv[1],sys.argv[2],float(sys.argv[3]),float(sys.argv[4])
a=np.asarray(Image.open(src).convert('RGB')).astype(np.float32)/255
L=a.mean(2,keepdims=True)
k=np.exp(-L/0.12)*lift
o=a+k*(0.10*np.array([1.0,0.82,0.6]))
o=o*(1+warm*np.array([0.05,0.0,-0.06]))
o=o*255+np.random.default_rng(1).normal(0,1.6,a.shape[:2])[...,None]
Image.fromarray(np.clip(o,0,255).astype(np.uint8)).save(dst)
