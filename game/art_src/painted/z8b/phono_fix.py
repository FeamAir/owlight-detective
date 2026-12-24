import numpy as np, cv2
from PIL import Image
rng=np.random.default_rng(9)
a8=np.asarray(Image.open('out/cu_mus_phono_i1/00.png').convert('RGB')).copy()
# 1. the labels over the dials, the print on the box, the loose brass stand: off
m=np.zeros(a8.shape[:2],np.uint8)
cv2.rectangle(m,(668,532),(995,563),255,-1)
for cx,cy in [(688,578),(772,584),(863,590),(958,597)]: cv2.circle(m,(cx,cy),31,0,-1)
cv2.rectangle(m,(1090,425),(1175,712),255,-1)
o=cv2.inpaint(a8,m,7,cv2.INPAINT_TELEA).astype(np.float32)
lab=np.zeros_like(m); cv2.rectangle(lab,(668,532),(995,563),255,-1)
for cx,cy in [(688,578),(772,584),(863,590),(958,597)]: cv2.circle(lab,(cx,cy),31,0,-1)
ref=a8[512:528,668:995].reshape(-1,3).astype(np.float32); med=np.median(ref,0)
hp=a8.astype(np.float32)-cv2.GaussianBlur(a8.astype(np.float32),(0,0),3)
sh=med+cv2.GaussianBlur(rng.normal(0,1,a8.shape[:2]).astype(np.float32),(0,0),sigmaX=4,sigmaY=0.6)[...,None]*6
w=cv2.GaussianBlur(lab.astype(np.float32)/255,(0,0),1.5)[...,None]
o=o*(1-w)+sh*w
mm=(m>0)[...,None]
o=o+mm*rng.normal(0,1.3,o.shape[:2])[...,None]
# box print: smooth the box face
x0,y0,x1,y1=658,203,716,250
o[y0:y1,x0:x1]=cv2.GaussianBlur(cv2.medianBlur(np.clip(o[y0:y1,x0:x1],0,255).astype(np.uint8),9),(0,0),2).astype(np.float32)+rng.normal(0,1.0,(y1-y0,x1-x0))[...,None]
# 2. the drum behind the glass: three round cylinder-box ends on a dark drum, soft
win=(707,333,947,492)
yy,xx=np.mgrid[0:720,0:1600].astype(np.float32)
for cx,cy,r in [(770,430,34),(850,418,36),(925,432,30)]:
    d=np.sqrt((xx-cx)**2+(yy-cy)**2)
    disc=np.clip((r-d)/2.0,0,1)
    rim=np.clip(1-abs(d-r*0.92)/2.2,0,1)*disc
    shade=np.clip(1-(yy-cy+r)/(2*r),0,1)        # lit from above
    col=np.array([62,48,34])*(0.55+0.5*shade[...,None])
    col=col+rim[...,None]*np.array([14,11,7])
    tex=cv2.GaussianBlur(rng.normal(0,1,disc.shape).astype(np.float32),(0,0),1.2)*5
    col=col+tex[...,None]
    inwin=((xx>=win[0])&(xx<win[2])&(yy>=win[1])&(yy<win[3])).astype(np.float32)
    k=(cv2.GaussianBlur(disc,(0,0),1.2)*inwin*0.6)[...,None]
    o=o*(1-k)+col*k
# drum axle line
o[400:404,712:942]=o[400:404,712:942]*0.75
# glass glint over the window
g=np.exp(-((xx-yy*0.6-560)/14)**2)*((xx>=win[0])&(xx<win[2])&(yy>=win[1])&(yy<win[3]))
o=o+g[...,None]*18
# 3. the lever «feed» on the right side: a brass arm up from the fitting, black knob
lever=np.zeros(a8.shape[:2],np.float32)
cv2.line(lever,(1000,425),(1013,368),1,3,cv2.LINE_AA)
knob=np.zeros_like(lever); cv2.circle(knob,(1014,364),6,1,-1,cv2.LINE_AA)
brass=np.array([105,78,38]); o=o*(1-lever[...,None])+brass*lever[...,None]
hl=np.zeros_like(lever); cv2.line(hl,(999,423),(1012,369),1,1,cv2.LINE_AA); o=o+hl[...,None]*np.array([35,28,14])
o=o*(1-knob[...,None])+np.array([18,16,15])*knob[...,None]
kh=np.zeros_like(lever); cv2.circle(kh,(1012,362),1,1,-1,cv2.LINE_AA); o=o+kh[...,None]*40
Image.fromarray(np.clip(o,0,255).astype(np.uint8)).save('w/phono_fix.png')
Image.fromarray(np.clip(o,0,255).astype(np.uint8)).crop((560,0,1200,720)).save('w/phoz.png')
