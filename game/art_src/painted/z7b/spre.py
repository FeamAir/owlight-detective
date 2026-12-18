import numpy as np, math
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
W,H=1600,720; X=lambda f:int(f*W); Y=lambda f:int(f*H); rng=np.random.default_rng(5)
a=np.asarray(Image.open('out/cu_shed_search_r3k29/fit.png').convert('RGB'),np.float32)
a=255*np.power(np.clip(a*1.25/255,0,1),0.72)
M=Image.new('L',(W,H)); md=ImageDraw.Draw(M)
def soft(fn,b):
    m=Image.new('L',(W,H)); dd=ImageDraw.Draw(m); dd.ink=255; dd.fill=True; fn(dd); return np.asarray(m.filter(ImageFilter.GaussianBlur(b)),np.float32)/255
# floor cleanup under decoy hooks: copy floor band from x-300
y0,y1=Y(0.755),Y(0.84)
for fx in (0.50,0.64):
    cx=X(fx); a[y0:y1,cx-110:cx+110]=a[y0:y1,cx-110-330:cx+110-330] if fx==0.50 else a[y0:y1,cx-110-560:cx+110-560]
for fx in (0.50,0.64):
    cx=X(fx)
    def blob(d,cx=cx):
        pts=[]
        for q in np.linspace(0,2*math.pi,48,endpoint=False):
            r=1+0.18*math.sin(3*q+cx)+0.1*math.sin(5*q+1)
            pts.append((cx+78*r*math.cos(q),Y(0.80)+19*r*math.sin(q)))
        d.polygon(pts)
    pud=soft(blob,2.5)
    yc=Y(0.80); hh=34
    refl=a[Y(0.735)-2*hh:Y(0.735)][::-1]                       # wall base mirrored in the water
    refl=nd.gaussian_filter(refl,(1.2,1.2,0))[:2*hh]
    tile=a.copy(); tile[yc-hh:yc+hh]=refl*0.62+8
    a=a*(1-pud[...,None])+tile*pud[...,None]
    edge=soft(blob,1.0)-soft(blob,4.0); edge=np.clip(edge,0,1)
    a=a+edge[...,None]*np.array([40,40,42])
    spec=soft(lambda d:d.line((cx-34,Y(0.792),cx+26,Y(0.789)),width=2),1.6)*pud; a=a+spec[...,None]*70
    st=soft(lambda d:d.polygon([(cx-12,Y(0.42)),(cx+14,Y(0.42)),(cx+30,Y(0.74)),(cx-24,Y(0.74))]),9)
    st2=soft(lambda d:d.rectangle((cx-14,Y(0.35),cx+14,Y(0.465))),5)
    sm=np.maximum(st,st2); sm[Y(0.468):Y(0.545)]=0; sm[Y(0.61):Y(0.66)]*=0.4
    a=a*(1-0.62*sm[...,None])
    for k in range(3):
        xx=cx-9+k*9+int(rng.integers(-2,3)); g=soft(lambda d:d.line((xx,Y(0.43)+k*7,xx+int(k*4),Y(0.735)-k*18),width=2),0.8); g[Y(0.468):Y(0.545)]=0; a=a+g[...,None]*38
    md.polygon([(cx-110,Y(0.33)),(cx+110,Y(0.33)),(cx+120,Y(0.85)),(cx-120,Y(0.85))],fill=255)
# threshold: replace the board top with a clean band copied from its left edge, then flat boot prints
bx0,bx1,by0,by1=X(0.505),X(0.70),Y(0.862),Y(0.925)
strip=a[by0:by1,X(0.445):X(0.50)]
reps=int(math.ceil((bx1-bx0)/strip.shape[1]))+1
t=np.concatenate([strip if i%2==0 else strip[:,::-1] for i in range(reps)],1)[:,:bx1-bx0]
a[by0:by1,bx0:bx1]=t
for cx,cy,ang in [(X(0.535),Y(0.885),0.12),(X(0.60),Y(0.903),-0.08),(X(0.665),Y(0.882),0.18)]:
    def f(d,cx=cx,cy=cy,ang=ang):
        pts=[]
        for q in np.linspace(0,2*math.pi,40):
            x=30*math.cos(q); y=11*math.sin(q)
            pts.append((cx+x*math.cos(ang)-y*math.sin(ang), cy+(x*math.sin(ang)+y*math.cos(ang))*0.6))
        d.polygon(pts); hx,hy=cx-46*math.cos(ang),cy-46*math.sin(ang)*0.6; d.ellipse((hx-12,hy-6,hx+12,hy+6))
    p=soft(f,1.2); a=a*(1-0.28*p[...,None])
md.rectangle((X(0.42),Y(0.83),X(0.76),Y(0.95)),fill=255)
# fibres region
fx,fy=X(0.40),Y(0.27)
reg=a[fy-45:fy+45,fx-45:fx+45]; a[fy-45:fy+45,fx-45:fx+45]=nd.median_filter(reg,size=(31,1,1))
fib=np.zeros((H,W),np.float32)
for i in range(420):
    im_=Image.new('L',(W,H)); fd=ImageDraw.Draw(im_) if i==0 else fd
    break
fl=Image.new('L',(W,H)); fd=ImageDraw.Draw(fl)
for i in range(420):
    ang=rng.normal(1.9,1.1); r=rng.gamma(2.0,6.5); x0,y0=fx+rng.normal(1,4),fy+rng.normal(5,4)
    pts=[(x0,y0)]; xa,ya,aa=x0,y0,ang
    for k in range(4):
        aa+=rng.normal(0,0.5); xa+=r/4*math.cos(aa); ya+=r/4*math.sin(aa); pts.append((xa,ya))
    fd.line(pts,fill=int(rng.uniform(40,110)),width=1)
fm=np.asarray(fl.filter(ImageFilter.GaussianBlur(0.7)),np.float32)/255; fm=np.clip(fm*2.2,0,1)
core=soft(lambda d:d.ellipse((fx-12,fy-4,fx+14,fy+16)),5)*0.7
fm=np.maximum(fm,core)
a=a*(1-fm[...,None])+np.array([200,194,180])*fm[...,None]
nh=soft(lambda d:d.ellipse((fx-4,fy-4,fx+4,fy+4)),0.7); a=a*(1-nh[...,None])+30*nh[...,None]
md.ellipse((fx-60,fy-55,fx+60,fy+60),fill=255)
yy,xx=np.mgrid[0:H,0:W]/np.array([H,W])[:,None,None]
light=0.9+0.25*np.exp(-((xx-0.0)**2/0.3+(yy-0.45)**2/0.6)); a=a*light[...,None]*np.array([1.05,1.0,0.92])
a=a+rng.normal(0,2.6,(H,W,1))
Image.fromarray(np.clip(a,0,255).astype(np.uint8)).save('r3/spre.png')
M.filter(ImageFilter.GaussianBlur(6)).save('r3/smask.png')
