# automaton arm: painted view with the painted arm filled away (wall) and the blockout arm (livery → painted sleeve
# blue, skin → pale wood, the key left out: spec 255 «ключа нет») pasted in → src for a low-strength inpaint.
# armprep.py PAINTED BLOCKOUT OUT_PREFIX x_torso y_min [keep_key_out=1]
import sys, numpy as np, cv2
from PIL import Image
pp,bp,out,xt,ymin=sys.argv[1],sys.argv[2],sys.argv[3],int(sys.argv[4]),int(sys.argv[5])
ap=sys.argv[6]; ydown=int(sys.argv[7])
A=np.asarray(Image.open(ap).convert('L'))>8
P=np.asarray(Image.open(pp).convert('RGB')).astype(np.float32); B=np.asarray(Image.open(bp).convert('RGB')).astype(np.float32)
H,W=P.shape[:2]
r,g,b=[P[...,i] for i in range(3)]
# painted arm: sleeve blue + pale hand, left of the torso, below ymin
X=np.arange(W)[None,:].repeat(H,0); Y=np.arange(H)[:,None].repeat(W,1)
sleeve=(b>r+18)&(X<xt)&(Y>ymin)
hand=(r>150)&(g>130)&(r-b>8)&(X<xt)&(Y>ymin)
old=(sleeve|hand).astype(np.uint8)*255
n,lab,st,_=cv2.connectedComponentsWithStats(old)
keep=np.zeros_like(old)
for i in range(1,n):
    if st[i,4]>0.002*W*H: keep[lab==i]=255
keep[(A)&(Y>ydown)&(X<xt)]=255
old=cv2.dilate(cv2.morphologyEx(keep,cv2.MORPH_CLOSE,np.ones((9,9),np.uint8)),np.ones((13,13),np.uint8))
old[:, xt:]=0
fill=cv2.inpaint(P.astype(np.uint8),old,9,cv2.INPAINT_TELEA).astype(np.float32)
# texture the smooth fill with wall grain borrowed from elsewhere (shifted copy, high-pass)
hp=P-cv2.GaussianBlur(P,(0,0),5); sh=np.roll(hp,(H//3,0),axis=(0,1))
o=fill+(old>0)[...,None]*sh*0.9
Image.fromarray(np.clip(o,0,255).astype(np.uint8)).save(out+"_wall.png"); cv2.imwrite(out+"_old.png",old)
# blockout arm pixels
R,G,Bb=[B[...,i] for i in range(3)]
liv=(Bb>R+12)&(R<110)&A&(Y<=ydown)
skin=(R>150)&(R>Bb+20)&(G>140)&A&(Y<=ydown)
L=B.mean(2)
sl=P[(b>r+18)&(X>=xt)]; sc=np.median(sl,0) if len(sl) else np.array([95,125,170.])
lm=np.median(L[liv]) if liv.any() else 60
col=np.clip(sc[None,None,:]*(L/lm)[...,None]*1.0,0,255)
hc=np.array([214,200,178.])*(L/np.median(L[skin]) if skin.any() else 1)[...,None]
arm=(liv|skin)
na,la,sa,_=cv2.connectedComponentsWithStats(arm.astype(np.uint8))
for i in range(1,na):
    if sa[i,4]<0.004*W*H: arm[la==i]=False
liv&=arm; skin&=arm
o[liv]=col[liv]; o[skin]=np.clip(hc,0,255)[skin]
Image.fromarray(np.clip(o,0,255).astype(np.uint8)).save(out+'_src.png')
m=cv2.dilate(np.maximum(old,arm.astype(np.uint8)*255),np.ones((15,15),np.uint8))
cv2.imwrite(out+'_mask.png',m)
print('old px',int((old>0).sum()),'arm px',int(arm.sum()), 'sleeve col',sc)
