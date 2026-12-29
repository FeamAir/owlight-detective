import sys, yaml, numpy as np, cv2
from pathlib import Path
from PIL import Image
sys.argv=[sys.argv[0]]+sys.argv[1:]
G=Path('/tmp/claude-0/s/765200107827/scratchpad/wt12/game'); O=Path('/tmp/claude-0/s/765200107827/scratchpad/settle')
exec(open(O/'settle.py').read().split('def settle')[0].split('G = Path')[0])
SP={s['image']:s for s in yaml.safe_load((G/'data/world/people_sprites.yaml').read_text())['sprites']}
VP={v['id']:v.get('panorama') for v in yaml.safe_load((G/'data/world/viewpoints.yaml').read_text())['viewpoints']}
def crop(P,yaw,pitch,wd,hd,w,h):
    H,W=P.shape[:2]; ppd=W/360
    xs=((yaw-wd/2)+(np.arange(w)+.5)/w*wd)*ppd%W; ys=np.clip((90-(pitch+hd/2)+(np.arange(h)+.5)/h*hd)*ppd,0,H-1)
    mx,my=np.meshgrid(xs.astype(np.float32),ys.astype(np.float32)); return cv2.remap(P,mx,my,cv2.INTER_LINEAR)
rows=[]
for n in sys.argv[1:]:
    s=SP[n]; P=cv2.cvtColor(cv2.imread(str(G/'assets/pano'/(VP[s['vp']]+'.jpg'))),cv2.COLOR_BGR2RGB).astype(np.float32)
    k=3.0; W_=s['width_deg']*k; H_=s['height_deg']*1.5; ppd=4096/360
    w,h=int(W_*ppd),int(H_*ppd); bg=crop(P,s['yaw'],s['pitch'],W_,H_,w,h)
    pair=[]
    for src in (G/'assets/people'/f'{n}.png', O/'out'/f'{n}.png'):
        A=np.asarray(Image.open(src).convert('RGBA')).astype(np.float32)
        sw,sh=int(s['width_deg']*ppd),int(s['height_deg']*ppd); A=cv2.resize(A,(sw,sh),interpolation=cv2.INTER_AREA)
        x0,y0=(w-sw)//2,(h-sh)//2; C=bg.copy(); a=A[...,3:]/255
        C[y0:y0+sh,x0:x0+sw]=C[y0:y0+sh,x0:x0+sw]*(1-a)+A[...,:3]*a; pair.append(C)
    im=np.concatenate(pair,1); im=cv2.resize(im,(1200,int(1200*im.shape[0]/im.shape[1]))); rows.append(im)
Image.fromarray(np.clip(np.concatenate(rows,0),0,255).astype(np.uint8)).save(O/'wide.jpg',quality=88)
