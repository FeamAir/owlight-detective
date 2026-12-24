# ballerina_open @ cu_boud_ballerina (rect x 524, y 592, 552 x 128): the false bottom pulled out in front of the box
# (a tray in the box's pink lacquer) with the folded letter lying on it; places from the blockout layer.
import numpy as np, cv2
base=cv2.imread('final/cu_boud_ballerina.png').astype(np.float32)
X0,Y0,W,H=524,592,552,128; S=4; rng=np.random.default_rng(2)
lac=np.concatenate([base[560:620,620:720],base[560:620,880:980]],1); print('lacquer',np.median(lac.reshape(-1,3),0))
o=np.zeros((H,W,3),np.float32); a=np.zeros((H,W),np.float32)
def Q(pts): return np.int32([[(x-X0)*S,(y-Y0)*S] for x,y in pts])
tm=np.zeros((H*S,W*S),np.float32); cv2.fillPoly(tm,[Q([(624,622),(992,622),(1008,720),(592,720)])],1,cv2.LINE_AA)
tm=cv2.resize(tm,(W,H),interpolation=cv2.INTER_AREA)
tex=cv2.resize(lac,(W,H),interpolation=cv2.INTER_CUBIC)
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
o=tex*(1.08+0.1*(yy/H))[...,None]                   # the near edge catches a bit more light
# its top edge: a thin lighter lip
lip=np.zeros((H*S,W*S),np.float32); cv2.line(lip,((624-X0)*S,(622-Y0)*S),((992-X0)*S,(622-Y0)*S),1,2*S); lip=cv2.resize(lip,(W,H),interpolation=cv2.INTER_AREA)
o=o*(1+0.25*lip[...,None])
# letter: cream, folded, a soft shadow on the tray
pm=np.zeros((H*S,W*S),np.float32); cv2.fillPoly(pm,[Q([(669,614),(931,614),(936,691),(664,691)])],1,cv2.LINE_AA); pm=cv2.resize(pm,(W,H),interpolation=cv2.INTER_AREA)
psh=cv2.GaussianBlur(np.roll(np.roll(pm,4,0),3,1),(0,0),3)*(1-pm)
o=o*(1-0.35*psh[...,None])
pc=np.array([170,200,214],np.float32)*(1+0.025*cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),1))[...,None]
fold=np.exp(-((yy-(652-Y0))/1.2)**2)
pc=pc*(1-0.12*fold[...,None])*(1-0.05*(yy>(652-Y0))[...,None])
o=o*(1-pm[...,None])+pc*pm[...,None]
a=np.clip(np.maximum(tm,pm),0,1)
o=o+rng.normal(0,1.8,(H,W))[...,None]
cv2.imwrite('final/ballerina_open_at_cu_boud_ballerina.png',np.dstack([np.clip(o,0,255),a*255]).astype(np.uint8))
c=base.copy(); c[Y0:Y0+H,X0:X0+W]=c[Y0:Y0+H,X0:X0+W]*(1-a[...,None])+o*a[...,None]
cv2.imwrite('w/bo2.jpg',c[400:720,400:1200])
