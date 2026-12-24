import sys, numpy as np
from PIL import Image
f,g=sys.argv[1],float(sys.argv[2])
a=np.asarray(Image.open(f).convert('RGB')).astype(np.float32)/255
lin=a**2.2*g
o=1-np.exp(-lin*1.0) if False else lin/(1+lin*0.25)*1.25   # soft shoulder
o=np.clip(o,0,1)**(1/2.2)
Image.fromarray((o*255+0.5).astype(np.uint8)).save(f)
