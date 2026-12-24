import numpy as np, cv2
from PIL import Image
rng=np.random.default_rng(4)
a=np.asarray(Image.open('out/cu_sec_desk_i4/00.png').convert('RGB')).astype(np.float32)
def inp(a,mask,r=9):
    o=cv2.inpaint(np.clip(a,0,255).astype(np.uint8),mask,r,cv2.INPAINT_TELEA).astype(np.float32)
    return o
# 1. clutter off the baize: grey block, rock, glass tube
m=np.zeros(a.shape[:2],np.uint8)
cv2.rectangle(m,(200,440),(360,568),255,-1)
cv2.ellipse(m,(600,480),(80,50),0,0,360,255,-1)
cv2.rectangle(m,(638,292),(688,442),255,-1)
m=cv2.dilate(m,np.ones((9,9),np.uint8))
o=inp(a,m,15)
# grain back on the inpainted baize
g=rng.normal(0,1,a.shape[:2]).astype(np.float32); g=cv2.GaussianBlur(g,(0,0),0.7)*2.2
o+= (m[...,None]/255.0)*g[...,None]
a=o
# 2. diary: the near page rebuilt smooth (the blockout ink bars off), faint ruled lines on both pages
from numpy.lib.stride_tricks import sliding_window_view as swv
y0,y1,x0,x1=498,558,700,1000
reg=a[y0:y1,x0-30:x1+30]
med=np.median(swv(reg,61,axis=1),axis=-1)          # horizontal median over 61 px: the 8 px bars vanish
med=med[:, :x1-x0]
w=np.zeros((y1-y0,x1-x0),np.float32)
L=a[y0:y1,x0:x1].mean(2); Lm=med.mean(2)
w[(Lm>120)]=1.0                                      # only where the page is (not the gap or the baize)
w=cv2.GaussianBlur(w,(0,0),1.2)[...,None]
a[y0:y1,x0:x1]=a[y0:y1,x0:x1]*(1-w)+(med+rng.normal(0,1.2,med.shape[:2])[...,None])*w
red=(a.mean(2)<108)
bx=np.zeros_like(red); bx[504:546,705:770]=True
rm=cv2.dilate(((red&bx)*255).astype(np.uint8),np.ones((5,5),np.uint8))
a=inp(a,rm,5)
lines=np.zeros(a.shape[:2],np.float32)
for y in list(range(463,490,5))+list(range(506,554,5)):
    lines[y,712:990]=1
lines=cv2.GaussianBlur(lines,(0,0),0.5)*(a.mean(2)>140)
a=a*(1-0.22*lines[...,None])+np.array([110,125,140])*0.22*lines[...,None]
# 3. calendar page: a printed empty month grid (header band + 6 x 7 cells), faint grey ink
H=cv2.getPerspectiveTransform(np.float32([[0,0],[1,0],[1,1],[0,1]]),np.float32([[410,290],[572,281],[581,404],[416,424]]))
grid=np.zeros((400,400),np.float32)
cv2.rectangle(grid,(24,16),(376,60),1,2)               # header band (the month name is the values layer)
for r in range(7): y=int(80+r*(380-80)/6); cv2.line(grid,(24,y),(376,y),1,2)
for c in range(8): x=int(24+c*(352)/7); cv2.line(grid,(x,80),(x,380),1,2)
grid=cv2.GaussianBlur(grid,(0,0),1.2)
S=np.float32([[400,0,0],[0,400,0],[0,0,1]])
gw=cv2.warpPerspective(grid,H@np.linalg.inv(S),(1600,720))
a=a*(1-0.35*gw[...,None])+np.array([70,66,58])*0.35*gw[...,None]
Image.fromarray(np.clip(a,0,255).astype(np.uint8)).save('w/desk_fix.png')
