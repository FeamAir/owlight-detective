# place.py NAME DYAW DPITCH SCALE OUT — composite the sprite (people_sprites.yaml box, shifted/scaled about its feet) on its panorama, with a degree grid
import sys, yaml, numpy as np, cv2
from pathlib import Path
from PIL import Image, ImageDraw
G=Path('/tmp/claude-0/s/765200107827/scratchpad/wt12/game')
n,dy,dp,sc,out=sys.argv[1],float(sys.argv[2]),float(sys.argv[3]),float(sys.argv[4]),sys.argv[5]
src=sys.argv[6] if len(sys.argv)>6 else str(G/'assets/people'/f'{n}.png')
s={x['image']:x for x in yaml.safe_load((G/'data/world/people_sprites.yaml').read_text())['sprites']}[n]
vp={v['id']:v['panorama'] for v in yaml.safe_load((G/'data/world/viewpoints.yaml').read_text())['viewpoints']}[s['vp']]
P=cv2.cvtColor(cv2.imread(str(G/'assets/pano'/(vp+'.jpg'))),cv2.COLOR_BGR2RGB).astype(np.float32); P=np.roll(P,P.shape[1]//2,axis=1); ppd=P.shape[1]/360   # yaw 0 is the equirect's centre (pano_geom)
y0,y1,p0,p1=s['yaw']-16,s['yaw']+20,s['pitch']-16,s['pitch']+16
C=P[int((90-p1)*ppd):int((90-p0)*ppd), int(y0*ppd):int(y1*ppd)].copy()
w,h=s['width_deg']*sc,s['height_deg']*sc; fy=s['pitch']-s['height_deg']/2+dp           # feet line
cy,cx=fy+h/2,s['yaw']+dy
A=np.asarray(Image.open(src).convert('RGBA')).astype(np.float32); sw,sh=int(w*ppd),int(h*ppd)
A=cv2.resize(A,(sw,sh),interpolation=cv2.INTER_AREA); X=int((cx-w/2-y0)*ppd); Y=int((p1-(cy+h/2))*ppd)
a=A[...,3:]/255; C[Y:Y+sh,X:X+sw]=C[Y:Y+sh,X:X+sw]*(1-a)+A[...,:3]*a
I=Image.fromarray(np.clip(C,0,255).astype(np.uint8)); d=ImageDraw.Draw(I)
for g in range(int(y0)+1,int(y1)):
    if g%2==0: x=(g-y0)*ppd; d.line([(x,0),(x,8)],fill=(0,255,0)); d.text((x+1,9),str(g),fill=(0,255,0))
for g in range(int(p0)+1,int(p1)):
    if g%2==0: y=(p1-g)*ppd; d.line([(0,y),(8,y)],fill=(0,255,0)); d.text((9,y-5),str(g),fill=(0,255,0))
I.save(out,quality=90); print('center',round(cx,2),round(cy,2),'size',round(w,2),round(h,2),'feet',round(fy,2))
