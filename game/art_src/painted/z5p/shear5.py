# fill box by interpolating along lines parallel to a sloped edge between the box's left and right borders
import sys,numpy as np;from PIL import Image;from scipy import ndimage as nd
A=np.asarray(Image.open(sys.argv[1]).convert('RGB'),np.float32);W,H=4096,2048
y0,y1,p0,p1=map(float,sys.argv[3].split(':'))
c0=int((0.5+y0/360)*W);c1=int((0.5+y1/360)*W);r0=int((0.5-p1/180)*H);r1=int((0.5-p0/180)*H)
L=A.mean(-1);g=np.abs(np.diff(nd.gaussian_filter(L,1.5),axis=0))
def edge(c):
  col=g[r0-20:r1+20,c-3:c+3].mean(1);return r0-20+np.argmax(col)
eL,eR=(int(sys.argv[4]),int(sys.argv[5])) if len(sys.argv)>5 else (edge(c0-4),edge(c1+4));print('edges',eL,eR)
O=A.copy();rng=np.random.default_rng(2)
for c in range(c0,c1):
  t=(c-c0+4)/(c1-c0+8);sh=(eR-eL)*t
  for r in range(r0,r1):
    rl=int(round(r-sh));rr=int(round(r-sh+(eR-eL)))
    O[r,c]=(1-t)*A[rl,c0-4]+t*A[rr,c1+4]
n=nd.gaussian_filter(rng.normal(0,1,(H,W)),0.8)*2.5
m=np.zeros((H,W),np.float32);m[r0:r1,c0:c1]=1;m=nd.gaussian_filter(m,1.2)[...,None]
R=A*(1-m)+(O+n[...,None])*m
Image.fromarray(np.clip(R,0,255).astype(np.uint8)).save(sys.argv[2])
