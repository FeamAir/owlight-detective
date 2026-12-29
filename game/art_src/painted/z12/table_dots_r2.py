import numpy as np, cv2
from PIL import Image
I=np.asarray(Image.open('tl_orig.png').convert('RGBA')).astype(np.float32)
L=I[...,:3].mean(-1)
hp=L-cv2.GaussianBlur(L,(0,0),22)
dots=[(491,463),(540,482),(438,506),(515,532),(556,556),(596,571)]   # (x, y) of the dots already painted — positions kept
H,W=L.shape; yy,xx=np.mgrid[0:H,0:W]
spot=np.zeros((H,W),np.float32); ring=np.zeros((H,W),np.float32)
for x,y in dots:
    win=(np.hypot(xx-x,yy-y)<22)
    pk=hp[win].max(); m=(win&(hp>0.45*pk)).astype(np.uint8)
    n,lab,st,_=cv2.connectedComponentsWithStats(m)
    if n>1:
        k=1+np.argmax(st[1:,4]); m=(lab==k).astype(np.uint8)
    cs,_=cv2.findContours(m,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); m=np.zeros_like(m)
    cv2.fillPoly(m,[cv2.convexHull(np.vstack(cs))],1)              # the whole dot, not its bright rim
    while m.sum()<30: m=cv2.dilate(m,np.ones((3,3)))
    s=cv2.GaussianBlur(m.astype(np.float32),(0,0),1.0)
    spot=np.maximum(spot,s)
    r=cv2.GaussianBlur(cv2.dilate(m,np.ones((9,9))).astype(np.float32),(0,0),2.0)-s
    ring=np.maximum(ring,np.clip(r,0,1))
    print((x,y),int(m.sum()),round(float(pk),1))
out=I.copy()
out[...,:3]=out[...,:3]*(1-0.30*ring[...,None])
light=np.array([255,248,226],np.float32)
out[...,:3]=out[...,:3]*(1-spot[...,None])+light*spot[...,None]
Image.fromarray(np.clip(out,0,255).astype(np.uint8),'RGBA').save('tl_new.png')
S=Image.new('RGB',(600,200))
for j,f in enumerate(('tl_orig.png','tl_new.png')):
    im=Image.open(f).convert('RGBA'); g=Image.new('RGB',im.size); g.paste(im,(0,0),im); S.paste(g.crop((380,420,680,620)),(j*300,0))
S.save('before_after_z13_table_dots.jpg')
