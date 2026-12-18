# input: the picture as of commit 5c759d2 (zone 7 r2); run once over it, output in r3/ (QA r1 fixes, 18.12)
import numpy as np, cv2, math
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
a=np.asarray(Image.open('../wt6/game/assets/cu/cu_arch_chest.jpg').convert('RGB'),np.float32); H,W=a.shape[:2]
rng=np.random.default_rng(4)
# 1. scribbles on the middle band: copy clean band along its direction
cl=lambda x:225+0.308*(x-680)
orig=a.copy()
ov=np.zeros((H,W),bool); yy,xx=np.mgrid[0:H,0:W]
ov=((xx-801)/34.0)**2+((yy-257)/22.0)**2<1            # the brass oval stays
def copy_band(x0,x1,dx,half=15):
    for x in range(x0,x1):
        ys=int(round(cl(x))); ysrc=int(round(cl(x+dx)))
        for k in range(-half,half+1):
            if not ov[ys+k,x]: a[ys+k,x]=orig[ysrc+k,x+dx]
copy_band(718,778,-75); copy_band(826,890,96)
# 2. top band: iron like the front band (keep texture, darker and warmer-grey)
tl=lambda x:92+0.232*(x-760)
m=np.zeros((H,W),np.float32)
for x in range(752,1082):
    yc=tl(x); m[int(yc)-9:int(yc)+10,x]=1
m=nd.gaussian_filter(m,1.2)
tgt=np.array([52,44,40]); cur=np.array([52,51,47])
a=a*(1-m[...,None])+(a*(tgt/cur)*0.92)*m[...,None]
# 3. five-wheel lock on the front face (no digits), warped onto the face
CW,CH=1000,340
cv=np.zeros((CH,CW,4),np.float32)
def rr(d,box,r,fill): d.rounded_rectangle(box,r,fill=fill)
img=Image.new('RGBA',(CW,CH),(0,0,0,0)); d=ImageDraw.Draw(img)
rr(d,(392,16,608,176),12,(110,82,42,255))
rr(d,(400,24,600,168),9,(132,100,52,255))
d.rounded_rectangle((400,24,600,168),9,outline=(170,134,74,255),width=3)
for sx,sy in ((414,38),(586,38),(414,154),(586,154)):
    d.ellipse((sx-8,sy-8,sx+8,sy+8),fill=(92,68,34,255)); d.line((sx-5,sy,sx+5,sy),fill=(60,44,22,255),width=2)
d.rectangle((478,0,522,40),fill=(112,84,42,255)); d.rectangle((483,0,517,36),fill=(134,102,52,255))
d.ellipse((490,22,510,42),fill=(70,52,26,255)); d.ellipse((495,27,505,37),fill=(40,30,16,255))
arr=np.asarray(img,np.float32).copy()
for i in range(5):
    x0=418+i*34; y0,y1=66,140
    arr[y0-4:y1+4,x0-4:x0+26,:3]=[34,25,14]
    for y in range(y0,y1):
        t=(y-y0)/(y1-y0); shade=0.35+0.9*math.sin(math.pi*t)           # cylinder
        ridge=0.72 if (y-y0)%7<2 else 1.0
        arr[y,x0:x0+22,:3]=np.array([150,118,62])*shade*ridge
    arr[y0-4:y1+4,x0-4:x0+26,3]=255
    arr[y0:y0+6,x0:x0+22,:3]*=0.45; arr[y1-6:y1,x0:x0+22,:3]*=0.45     # slot shadow
arr[:,:,:3]*=(0.9+0.2*np.linspace(1,0,CW))[None,:,None]
src=np.float32([[0,0],[CW,0],[CW,CH],[0,CH]]); dst=np.float32([[395,432],[885,528],[870,722],[432,682]])
Mt=cv2.getPerspectiveTransform(src,dst)
war=cv2.warpPerspective(arr,Mt,(W,H),flags=cv2.INTER_AREA)
al=war[...,3:]/255; rgb=war[...,:3]
rgb=cv2.GaussianBlur(rgb,(0,0),0.6)
shadow=nd.gaussian_filter(np.roll(al[...,0],(5,3),(0,1)),4)
a=a*(1-0.45*shadow*(1-al[...,0]))[...,None]
a=a*(1-al)+rgb*0.5*al
# 4. chimney brick: dull sooty brown-red (as on cu_arch_stove)
r,g,b=a[...,0],a[...,1],a[...,2]
red=np.clip((r-g*1.3-6)/28,0,1); red=nd.gaussian_filter(red,1.5)
lum=(0.3*r+0.59*g+0.11*b)[...,None]
des=(lum*np.array([1.18,0.95,0.82]))*0.55+a*0.45; des*=0.78
a=a*(1-red[...,None])+des*red[...,None]
a+=rng.normal(0,1.6,(H,W,1))
Image.fromarray(np.clip(a,0,255).astype(np.uint8)).save('r3/chest_new.png')
o=Image.fromarray(np.clip(a,0,255).astype(np.uint8)).crop((300,60,1100,720)); o.save('r3/chest_new_z.jpg')
