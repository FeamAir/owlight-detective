import numpy as np, cv2
from PIL import Image
rng=np.random.default_rng(7)
a8=np.asarray(Image.open('out/cu_sec_carbon_m1/fit.png').convert('RGB')).copy()
m=np.zeros(a8.shape[:2],np.uint8)
cv2.fillPoly(m,[np.array([[125,330],[400,255],[425,262],[480,490],[465,560],[270,640],[225,640],[195,580]])],255)
sh=np.zeros_like(m); cv2.fillPoly(sh,[np.array([[20,360],[130,330],[230,640],[60,660],[0,600]])],255)
m=cv2.bitwise_or(m,sh)
m=cv2.dilate(m,np.ones((15,15),np.uint8))
o=cv2.inpaint(a8,m,25,cv2.INPAINT_TELEA).astype(np.float32)
o=cv2.GaussianBlur(o,(0,0),2)*(m[...,None]/255)+o*(1-m[...,None]/255)
# baize grain like the untouched cloth
ref=a8[150:300,560:860].astype(np.float32); hp=ref-cv2.GaussianBlur(ref,(0,0),3); sd=hp.std()
g=cv2.GaussianBlur(rng.normal(0,1,a8.shape[:2]).astype(np.float32),(0,0),0.8); g=g/g.std()*sd
mm=cv2.GaussianBlur(m.astype(np.float32)/255,(0,0),6)[...,None]
o=o+mm*g[...,None]
# the diary's far page: horizontal rules only (the model's grid and columns off)
for x0,x1,y0,y1 in [(630,900,346,443),(898,1030,394,443)]:
    reg=o[y0:y1,x0:x1]
    low=cv2.GaussianBlur(reg,(0,0),12)
    o[y0:y1,x0:x1]=low+rng.normal(0,1.0,reg.shape[:2])[...,None]
lines=np.zeros(o.shape[:2],np.float32)
for y in range(358,440,13): lines[y,640:1028]=1
lines=cv2.GaussianBlur(lines,(0,0),0.6)*(o.mean(2)>150)
o=o*(1-0.25*lines[...,None])+np.array([120,128,140])*0.25*lines[...,None]
Image.fromarray(np.clip(o,0,255).astype(np.uint8)).save('w/carbon_fix.png')
