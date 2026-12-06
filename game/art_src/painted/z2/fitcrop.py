import sys,numpy as np
from PIL import Image
from scipy import ndimage
def edges(a, W=500):
    im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).convert('L')
    g = np.asarray(im.resize((W, W * im.height // im.width), Image.LANCZOS), np.float32)
    e = ndimage.gaussian_filter(np.hypot(ndimage.sobel(g, 0), ndimage.sobel(g, 1)), 1.5)
    return (e - e.mean()) / (e.std() + 1e-6)
R=Image.open(sys.argv[1]).convert('RGB'); x0,y0,x1,y1=map(int,sys.argv[3].split(','))
T=np.asarray(R.crop((x0,y0,x1,y1)),np.float32); P=Image.open(sys.argv[2]).convert('RGB')
W=x1-x0;H=y1-y0;k=0.25
et=edges(T,int(W*k));best=None
for s in np.arange(0.85,1.25,0.01):
    w=round(W*s);h=round(P.height*w/P.width)
    ep=edges(np.asarray(P.resize((w,h),Image.LANCZOS),np.float32),round(w*k))
    H2,W2=et.shape[0]+ep.shape[0],et.shape[1]+ep.shape[1]
    c=np.fft.irfft2(np.fft.rfft2(et,(H2,W2))*np.conj(np.fft.rfft2(ep,(H2,W2))),(H2,W2))
    i=np.unravel_index(np.argmax(c),c.shape)
    dy=i[0] if i[0]<H2//2 else i[0]-H2;dx=i[1] if i[1]<W2//2 else i[1]-W2
    if best is None or c[i]>best[0]:best=(c[i],w,h,dx/k,dy/k)
_,w,h,dx,dy=best;print(w,h,dx,dy)
Ps=P.resize((w,h),Image.LANCZOS);C=Image.new('RGB',(W,H));C.paste(Ps,(int(round(dx)),int(round(dy))))
cov=np.zeros((H,W),np.float32);cov[max(0,int(dy)):int(dy)+h,max(0,int(dx)):int(dx)+w]=1
m=ndimage.gaussian_filter(np.pad(np.ones((H-60,W-60)),30)*cov,12)[...,None]
o=np.asarray(R,np.float32).copy();o[y0:y1,x0:x1]=np.asarray(C,np.float32)*m+T*(1-m)
Image.fromarray(o.clip(0,255).astype(np.uint8)).save(sys.argv[4],quality=93)
