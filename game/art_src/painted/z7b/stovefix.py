# input: the picture as of commit 5c759d2 (zone 7 r2); run once over it, output in r3/ (QA r1 fixes, 18.12)
import numpy as np
from PIL import Image
from scipy import ndimage as nd
a=np.asarray(Image.open('../wt6/game/assets/cu/cu_arch_stove.jpg').convert('RGB'),np.float32); H,W=a.shape[:2]
r,g,b=a[...,0],a[...,1],a[...,2]
red=np.clip((r-g*1.3-6)/28,0,1); red=nd.gaussian_filter(red,1.5)
lum=(0.3*r+0.59*g+0.11*b)[...,None]
warm=lum*np.array([1.18,0.95,0.82])            # dull, sooty brick: brown-red
des=warm*0.55+a*0.45; des*=0.78
a=a*(1-red[...,None])+des*red[...,None]
Image.fromarray(np.clip(a,0,255).astype(np.uint8)).save('r3/stove_new.png')
