import sys; sys.path.insert(0,'/home/user/owlight-detective/game/art_src/painted/r5')
from fixlib import *
from PIL import Image
inp,outp,y1=sys.argv[1],sys.argv[2],int(sys.argv[3])
fd=float(sys.argv[4]) if len(sys.argv)>4 else 45
a=np.asarray(Image.open(inp).convert('RGB'),np.float32)
c0=sky_cand(a,bright=False)
run=int(sys.argv[6]) if len(sys.argv)>6 else 40
keep=skyline_keep(a,c0,run=run,frac=0.85 if run>40 else 0.7,margin=4)
if len(sys.argv)>7:   # extra ridge polyline 'x,y;x,y;…': everything below it kept
    pts=[tuple(map(int,p.split(','))) for p in sys.argv[7].split(';')]
    xs=np.array([p[0] for p in pts]); ys=np.array([p[1] for p in pts])
    cols=np.arange(a.shape[1]); inr=(cols>=xs[0])&(cols<=xs[-1])
    yr=np.interp(cols,xs,ys)
    keep|=(np.arange(a.shape[0])[:,None]>=yr[None,:]-3)&inr[None,:]
c=np.zeros(a.shape[:2],bool); c[:y1]=sky_cand(a[:y1],specks=600)
c&=~keep
dist=ndimage.distance_transform_edt(~keep)
wt=np.clip(dist/fd,0,1); wt=wt*wt*(3-2*wt)
sun=np.zeros(a.shape[:2],bool); sun[:y1]=a[:y1].min(-1)>246
lab,n=ndimage.label(sun); 
if n:
    sz=ndimage.sum(sun,lab,np.arange(1,n+1)); big=np.zeros(n+1,bool); big[1:]=sz>150; sun=big[lab]
sunw=np.clip(ndimage.distance_transform_edt(~sun)/90,0,1); wt*=sunw*sunw*(3-2*sunw)
side=int(sys.argv[5]) if len(sys.argv)>5 else 14
o=sky_global(a, 0, y1, fe=140, cand=c, weight=wt.astype(np.float32), side=side)
o=wrap_soften(o)
Image.fromarray(np.clip(o,0,255).astype(np.uint8)).save(outp,quality=93)
