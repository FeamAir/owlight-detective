import numpy as np, sys
from PIL import Image
from scipy import ndimage
A=np.roll(np.asarray(Image.open(sys.argv[1]).convert('RGB'),np.float32),-2048,axis=1)
OX,OY=1750,150
R=A[OY:OY+950,OX:OX+450].copy()
h,w=R.shape[:2]
yy,xx=np.mgrid[0:h,0:w]
lum=R.mean(-1)
sky=(R[...,2]>R[...,0]*0.95)&(lum>110)
shaft=(yy>=228)&(yy<=880)&(xx>=100)&~sky
shaft&=~((yy>=568)&(xx>352))
shaft&=~((xx>=310)&(yy<200+(xx-310)*1.05))
left=shaft&(xx<310); right=shaft&(xx>=310)
T=np.array([213.,157.,83.])
LF=ndimage.gaussian_filter(R,(5,5,0)); HF=(R-LF).mean(-1)
# lower shaft (ivy, deep shadow): borrow the block texture from 260 rows above
src=np.roll(HF,260,axis=0)
low=ndimage.gaussian_filter((yy>=575).astype(np.float32),6)
HF=HF*(1-low)+src*low
sd=np.sqrt(ndimage.gaussian_filter(HF**2,18))
HFn=HF/np.maximum(sd,2)*16
col=(R-LF)/np.maximum(np.abs(HF)[...,None],1)*0  # chroma of HF ignored
newL=T+HFn[...,None]*np.array([1.0,0.85,0.6])
newR=T*0.74+HFn[...,None]*np.array([0.8,0.68,0.5])
g=np.clip((yy-760)/120,0,1)[...,None]
vg=(1-0.12*(yy-228)/650)[...,None]
newL=newL*vg; newR=newR*vg
newL=newL*(1-0.15*g); newR=newR*(1-0.15*g)
wL=ndimage.gaussian_filter(left.astype(np.float32),1.2)
wR=ndimage.gaussian_filter(right.astype(np.float32),1.2)
out=R*(1-wL[...,None]-wR[...,None])+newL*wL[...,None]+newR*wR[...,None]
A[OY:OY+950,OX:OX+450]=out
res=np.roll(A,2048,axis=1)
Image.fromarray(np.clip(res,0,255).astype(np.uint8)).save(sys.argv[2])
Image.fromarray(np.clip(out,0,255).astype(np.uint8)).save('tw2.png')
