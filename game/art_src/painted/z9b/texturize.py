# texturize.py BLOCKOUT OUT — keep every shape of the blockout and give its flat surfaces material: classes by colour
# (cream plaster, wood, dark wood, slate grey, green baize), each with its own procedural detail; contact shadows from
# the blockout's edges; the nursery's palette and grain.
import sys, numpy as np, cv2
b=cv2.imread(sys.argv[1]).astype(np.float32); H,W=b.shape[:2]; rng=np.random.default_rng(13)
hsv=cv2.cvtColor(b.astype(np.uint8),cv2.COLOR_BGR2HSV).astype(np.float32); h,s,v=hsv[...,0],hsv[...,1],hsv[...,2]
def nz(sig,sx=None,sy=None):
    n=rng.normal(0,1,(H,W)).astype(np.float32)
    n=cv2.GaussianBlur(n,(0,0),sigmaX=sx or sig,sigmaY=sy or sig); return n/(np.abs(n).max()+1e-6)
cream=((s<90)&(v>150)).astype(np.float32)
grey=((s<45)&(v>60)&(v<=150)).astype(np.float32)
green=((h>30)&(h<90)&(s>60)).astype(np.float32)
wood=((1-cream)*(1-grey)*(1-green)).astype(np.float32)
# plank direction: along the blockout's own long edges is costly; use grain both ways faintly + strong horizontal
detail=(cream*(0.05*nz(1.0)+0.04*nz(6)+0.05*np.clip(nz(40)-0.3,0,1)*-1)
        +wood*(0.10*nz(0,sx=14,sy=0.8)+0.05*nz(1.2)+0.05*nz(30))
        +grey*(0.08*nz(0.8)+0.05*nz(10))
        +green*(0.10*nz(0.7)))
o=b*(1+detail[...,None])
# edges of the shapes: a thin dark crease (contact / ambient occlusion) and a faint highlight on the upper lip
g=cv2.GaussianBlur(b.mean(2),(0,0),1.0); gx=cv2.Sobel(g,cv2.CV_32F,1,0); gy=cv2.Sobel(g,cv2.CV_32F,0,1)
e=np.hypot(gx,gy); e=np.clip(e/80,0,1)
ao=cv2.GaussianBlur(e,(0,0),3); o=o*(1-0.18*ao[...,None])
o=o+np.clip(-gy/160,0,1)[...,None]*14
# palette: warm lantern grade, a little less saturation, darker
gray=o.mean(2,keepdims=True); o=gray+(o-gray)*0.85
o=o*np.array([0.88,0.97,1.04])*0.9
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
o=o*(0.8+0.2*np.exp(-(((xx-W/2)/(W*0.6))**2+((yy-H*0.5)/(H*0.8))**2)))[...,None]
o=o+rng.normal(0,2.4,(H,W))[...,None]
o=cv2.GaussianBlur(o,(0,0),0.5)
cv2.imwrite(sys.argv[2],np.clip(o,0,255).astype(np.uint8))
