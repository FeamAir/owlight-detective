# input: the picture as of commit 5c759d2 (zone 7 r2); run once over it, output in r3/ (QA r1 fixes, 18.12)
import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
a=np.asarray(Image.open('../wt6/game/assets/cu/cu_arch_skylight.jpg').convert('RGB'),np.float32); H,W=a.shape[:2]
def poly_mask(p,w):
    m=Image.new('L',(W,H)); ImageDraw.Draw(m).line(p,fill=255,width=w); return np.asarray(m,np.float32)/255
brace=poly_mask([(1312,160),(1575,-6)],46)
out=a.copy()
for (p,w,dx) in [([(1100,-5),(1003,440)],62,-84),([(1374,5),(1205,440)],62,-86),([(1606,146),(1412,440)],64,-92)]:
    m=poly_mask(p,w); m=np.clip(m-brace,0,1)
    m=np.asarray(Image.fromarray((m*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(2.5)),np.float32)/255
    src=np.roll(a,-dx,axis=1)          # take pixels from dx to the left
    out=out*(1-m[...,None])+src*m[...,None]
    a=out.copy()
out+=np.random.default_rng(1).normal(0,1.2,(H,W,1))
Image.fromarray(np.clip(out,0,255).astype(np.uint8)).save('r3/sky_new.png')
Image.fromarray(np.clip(out,0,255).astype(np.uint8)).crop((800,0,1600,460)).save('r3/sky_new_z.jpg')
